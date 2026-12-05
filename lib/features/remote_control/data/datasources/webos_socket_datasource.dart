// lib/features/remote_control/data/datasources/webos_socket_datasource.dart
// WebOS WebSocket data source with pairing, requests, subscriptions, and reconnection.

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as ws_status;

import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/logger.dart';
import '../models/ssap_message_model.dart';
import '../models/webos_manifest.dart';

/// Interface for creating WebSocket connections (allows injection of fakes for testing).
abstract interface class WebSocketFactory {
  /// Creates a WebSocket connection to the given URL.
  /// [customClient] allows providing a custom HttpClient for certificate handling.
  Future<WebSocketChannel> connect(String url, {HttpClient? customClient});
}

/// Default implementation using `web_socket_channel`.
///
/// Waits for the handshake, so an unreachable TV fails here instead of
/// looking connected until the first message.
class DefaultWebSocketFactory implements WebSocketFactory {
  DefaultWebSocketFactory({this.handshakeTimeout = const Duration(seconds: 4)});

  final Duration handshakeTimeout;

  @override
  Future<WebSocketChannel> connect(
    String url, {
    HttpClient? customClient,
  }) async {
    final channel = customClient != null
        ? IOWebSocketChannel.connect(Uri.parse(url), customClient: customClient)
        : WebSocketChannel.connect(Uri.parse(url));
    try {
      await channel.ready.timeout(handshakeTimeout);
      return channel;
    } on TimeoutException {
      unawaited(channel.sink.close().catchError((_) {}));
      throw SocketException('Handshake timed out: $url');
    } on Exception {
      unawaited(channel.sink.close().catchError((_) {}));
      rethrow;
    }
  }
}

/// Connection status for the WebSocket.
enum WebOsConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

/// Events emitted by the data source.
sealed class WebOsSocketEvent {
  const WebOsSocketEvent();
}

class WebOsSocketConnected extends WebOsSocketEvent {
  final bool secure; // true = wss:3001, false = ws:3000
  const WebOsSocketConnected(this.secure);
}

class WebOsSocketDisconnected extends WebOsSocketEvent {
  final String? reason;
  const WebOsSocketDisconnected(this.reason);
}

class WebOsSocketError extends WebOsSocketEvent {
  final String message;
  const WebOsSocketError(this.message);
}

/// WebOS WebSocket data source.
class WebOsSocketDataSource {
  WebOsSocketDataSource({
    required this.tvIp,
    this.clientKey,
    WebSocketFactory? socketFactory,
  }) : _socketFactory = socketFactory ?? DefaultWebSocketFactory();

  final String tvIp;
  final String? clientKey;
  final WebSocketFactory _socketFactory;

  // Connection state
  WebSocketChannel? _channel;
  StreamSubscription? _streamSubscription;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  final _statusController = StreamController<WebOsConnectionStatus>.broadcast();
  final _eventController = StreamController<WebOsSocketEvent>.broadcast();
  final _responseCompleters = <String, Completer<Map<String, dynamic>>>{};
  final _subscriptionControllers =
      <String, StreamController<Map<String, dynamic>>>{};

  // Reconnection state
  int _reconnectAttempt = 0;
  static const _maxReconnectDelay = Duration(seconds: 30);
  static const _baseReconnectDelay = Duration(seconds: 1);
  static const _pingInterval = Duration(seconds: 20);
  static const _requestTimeout = Duration(milliseconds: 1500);
  static const _pairingTimeout = Duration(seconds: 60);

  bool _isDisposed = false;
  bool _secureConnection = false;
  String? _storedClientKey;
  WebOsConnectionStatus _status = WebOsConnectionStatus.disconnected;

  /// Stream of connection status changes.
  Stream<WebOsConnectionStatus> get statusStream => _statusController.stream;

  /// Stream of socket events (connected, disconnected, error).
  Stream<WebOsSocketEvent> get eventStream => _eventController.stream;

  /// Current connection status.
  WebOsConnectionStatus get currentStatus => _status;

  /// Whether the socket is currently connected.
  bool get isConnected =>
      _channel != null && _status == WebOsConnectionStatus.connected;

  /// The client key (either provided or stored after pairing).
  String? get effectiveClientKey => clientKey ?? _storedClientKey;

  /// Whether we're using secure (wss) connection.
  bool get isSecure => _secureConnection;

  /// Connects to the TV, trying wss:3001 first, then falling back to ws:3000.
  ///
  /// Concurrent calls share the same attempt.
  Future<Either<Exception, void>> connect() {
    if (isConnected) return Future.value(const Right(null));
    return _pendingConnect ??= _connect().whenComplete(
      () => _pendingConnect = null,
    );
  }

  Future<Either<Exception, void>>? _pendingConnect;

  Future<Either<Exception, void>> _connect() async {
    _updateStatus(WebOsConnectionStatus.connecting);

    // Try secure connection first (wss://IP:3001)
    final secureResult = await _tryConnect('wss://$tvIp:3001', secure: true);

    if (secureResult.isRight()) {
      _secureConnection = true;
      _eventController.add(const WebOsSocketConnected(true));
      return const Right(null);
    }

    // Fall back to insecure connection (ws://IP:3000)
    _updateStatus(WebOsConnectionStatus.connecting);
    final insecureResult = await _tryConnect('ws://$tvIp:3000', secure: false);

    if (insecureResult.isRight()) {
      _secureConnection = false;
      _eventController.add(const WebOsSocketConnected(false));
      return const Right(null);
    }

    _updateStatus(WebOsConnectionStatus.failed);
    _eventController.add(
      const WebOsSocketError('Both wss:3001 and ws:3000 failed'),
    );
    return Left(
      insecureResult.fold((l) => l, (r) => Exception('Unknown error')),
    );
  }

  /// Attempts to connect to a specific URL.
  Future<Either<Exception, void>> _tryConnect(
    String url, {
    required bool secure,
  }) async {
    try {
      HttpClient? customClient;
      if (secure) {
        customClient = HttpClient()
          ..badCertificateCallback = (cert, host, port) {
            // Only accept self-signed certs for the exact TV IP
            return host == tvIp;
          };
      }

      _channel = await _socketFactory.connect(url, customClient: customClient);
      _listenToChannel();
      _startPingTimer();
      _reconnectAttempt = 0;
      _updateStatus(WebOsConnectionStatus.connected);
      return const Right(null);
    } on Exception catch (e) {
      AppLogger.warning(
        'Connection to $url failed: $e',
        name: 'WebOsSocketDataSource',
      );
      return Left(e);
    }
  }

  /// Listens to incoming messages on the WebSocket channel.
  void _listenToChannel() {
    _streamSubscription?.cancel();
    _streamSubscription = _channel!.stream.listen(
      _handleMessage,
      onDone: _onDisconnected,
      onError: _onError,
      cancelOnError: true,
    );
  }

  /// Handles incoming messages.
  void _handleMessage(dynamic message) {
    if (message is! String) return;

    try {
      final data = jsonDecode(message) as Map<String, dynamic>;
      final type = data['type'] as String?;

      switch (type) {
        case 'response':
          _handleResponse(data);
        case 'registered':
          _handleRegistered(data);
        case 'error':
          _handleError(data);
        default:
          AppLogger.warning(
            'Unhandled message type: $type',
            name: 'WebOsSocketDataSource',
          );
      }
    } catch (e) {
      AppLogger.warning(
        'Failed to parse message: $e',
        name: 'WebOsSocketDataSource',
      );
    }
  }

  /// Handles response messages (request replies).
  void _handleResponse(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    final payload = data['payload'] as Map<String, dynamic>?;
    if (id != null && payload != null) {
      final completer = _responseCompleters.remove(id);
      if (completer != null) {
        completer.complete(payload);
      }
    }
  }

  /// Handles registered messages (pairing success).
  void _handleRegistered(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    final payload = data['payload'] as Map<String, dynamic>?;
    final clientKey = payload?['client-key'] as String?;
    if (clientKey != null) {
      _storedClientKey = clientKey;
    }
    if (id != null) {
      final completer = _responseCompleters.remove(id);
      if (completer != null) {
        completer.complete({'client-key': clientKey});
      }
    }
  }

  /// Handles error messages from the TV.
  void _handleError(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    final errorText = data['errorText'] as String? ?? 'Unknown error';
    final completer = _responseCompleters.remove(id);
    if (completer != null) {
      completer.completeError(TvRejectedException(errorText));
    }
  }

  /// Called when the WebSocket closes.
  void _onDisconnected() {
    _cleanupTimers();
    _updateStatus(WebOsConnectionStatus.disconnected);
    _eventController.add(const WebOsSocketDisconnected('Connection closed'));
    _scheduleReconnect();
  }

  /// Called when the WebSocket errors.
  void _onError(Object error) {
    AppLogger.error('WebSocket error: $error', name: 'WebOsSocketDataSource');
    _eventController.add(WebOsSocketError(error.toString()));
    if (_status != WebOsConnectionStatus.reconnecting) {
      _scheduleReconnect();
    }
  }

  /// Schedules a reconnection attempt with exponential backoff.
  void _scheduleReconnect() {
    if (_isDisposed || _reconnectTimer?.isActive == true) return;

    _updateStatus(WebOsConnectionStatus.reconnecting);
    final delay = _calculateBackoffDelay();
    _reconnectTimer = Timer(delay, () {
      if (!_isDisposed) {
        connect().then((result) {
          if (result.isLeft()) {
            _scheduleReconnect();
          }
        });
      }
    });
  }

  /// Calculates exponential backoff delay: 1s, 2s, 4s, 8s, 16s, 30s (capped).
  Duration _calculateBackoffDelay() {
    final delaySeconds = min(
      _baseReconnectDelay.inSeconds * pow(2, _reconnectAttempt),
      _maxReconnectDelay.inSeconds,
    ).toInt();
    _reconnectAttempt++;
    return Duration(seconds: delaySeconds);
  }

  /// Starts the ping timer to keep connection alive.
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(_pingInterval, (_) {
      if (isConnected) {
        // Send a lightweight request as ping
        request('ssap://system/getSystemInfo', {}).catchError((e) {
          AppLogger.warning('Ping failed: $e', name: 'WebOsSocketDataSource');
          return const Right<Exception, Map<String, dynamic>>({});
        });
      }
    });
  }

  /// Cleans up all timers.
  void _cleanupTimers() {
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _streamSubscription?.cancel();
  }

  /// Updates the connection status.
  void _updateStatus(WebOsConnectionStatus status) {
    _status = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  /// Registers with the TV (pairing).
  /// Returns a stream of pairing states.
  Stream<PairingResult> register({String? clientKey}) {
    final controller = StreamController<PairingResult>();
    Timer? pairingTimer;

    // Send register request
    final registerMsg = SsapMessage.register(
      clientKey: clientKey ?? effectiveClientKey,
      manifest: webOsManifest,
    );
    _send(registerMsg);

    controller.add(const PairingResult.connecting());

    // Wait for PROMPT response (handled via response completer)
    final completer = Completer<Map<String, dynamic>>();
    _responseCompleters[registerMsg.id] = completer;

    completer.future
        .then((payload) {
          if (!_isDisposed && !controller.isClosed) {
            final pairingType = payload['pairingType'] as String?;
            if (pairingType == 'PROMPT') {
              controller.add(const PairingResult.waitingUser());
              pairingTimer = Timer(_pairingTimeout, () {
                if (!controller.isClosed) {
                  controller.add(const PairingResult.timeout());
                  controller.close();
                }
              });
            } else if (payload.containsKey('client-key')) {
              // Immediate registration (already had client key)
              final key =
                  payload['client-key'] as String? ?? effectiveClientKey;
              if (key != null) {
                controller.add(PairingResult.registered(key));
              } else {
                controller.add(
                  const PairingResult.error('No client key received'),
                );
              }
              controller.close();
            }
          }
        })
        .catchError((e) {
          if (!controller.isClosed) {
            controller.add(PairingResult.error(e.toString()));
            controller.close();
          }
        });

    controller.onCancel = () {
      pairingTimer?.cancel();
      _responseCompleters.remove(registerMsg.id);
    };

    return controller.stream;
  }

  /// Sends a request and waits for the response.
  Future<Either<Exception, Map<String, dynamic>>> request(
    String uri,
    Map<String, dynamic> payload,
  ) async {
    if (!isConnected) {
      return const Left(TvNotReachableException());
    }

    final id = const Uuid().v4();
    final message = SsapMessage.request(id: id, uri: uri, payload: payload);
    final completer = Completer<Map<String, dynamic>>();
    _responseCompleters[id] = completer;

    _send(message);

    try {
      final result = await completer.future.timeout(_requestTimeout);
      final returnValue = result['returnValue'] as bool?;
      if (returnValue == false) {
        final errorText = result['errorText'] as String? ?? 'Unknown error';
        return Left(TvRejectedException(errorText));
      }
      return Right(result);
    } on TimeoutException {
      _responseCompleters.remove(id);
      return const Left(RequestTimeoutException());
    } catch (e) {
      _responseCompleters.remove(id);
      return Left(e is Exception ? e : Exception(e.toString()));
    }
  }

  /// Subscribes to a URI for real-time updates.
  Stream<Map<String, dynamic>> subscribe(String uri) {
    final id = const Uuid().v4();
    final controller = StreamController<Map<String, dynamic>>.broadcast();
    _subscriptionControllers[id] = controller;

    request(uri, {}).then((result) {
      result.fold((error) => controller.addError(error), (payload) {
        if (payload['subscribed'] == true) {
          // Subscription confirmed, events will come via _handleSubscriptionEvent
        }
      });
    });

    controller.onCancel = () {
      _subscriptionControllers.remove(id);
      // Send unsubscribe request
      if (isConnected) {
        request(
          uri,
          {},
        ).catchError((_) => const Right<Exception, Map<String, dynamic>>({}));
      }
    };

    return controller.stream;
  }

  /// Sends a raw message over the WebSocket.
  void _send(SsapMessage message) {
    if (_channel != null && isConnected) {
      _channel!.sink.add(jsonEncode(_messageToJson(message)));
    }
  }

  /// Converts an SSAP message to a JSON map.
  Map<String, dynamic> _messageToJson(SsapMessage message) {
    return switch (message) {
      SsapRequest(:final id, :final uri, :final payload) => {
        'type': 'request',
        'id': id,
        'uri': uri,
        'payload': payload,
      },
      SsapSubscribe(:final id, :final uri) => {
        'type': 'subscribe',
        'id': id,
        'uri': uri,
      },
      SsapRegister(
        :final id,
        :final forcePairing,
        :final pairingType,
        :final clientKey,
        :final manifest,
      ) =>
        {
          'type': 'register',
          'id': id,
          'payload': {
            'forcePairing': forcePairing,
            'pairingType': pairingType,
            'client-key': ?clientKey,
            'manifest': manifest,
          },
        },
      SsapResponse(:final id, :final payload) => {
        'type': 'response',
        'id': id,
        'payload': payload,
      },
      SsapRegistered(:final id, :final clientKey) => {
        'type': 'registered',
        'id': id,
        'payload': {'client-key': clientKey},
      },
      SsapError(:final id, :final errorCode, :final errorText) => {
        'type': 'error',
        'id': id,
        'errorCode': errorCode,
        'errorText': errorText,
      },
    };
  }

  /// Disposes the data source and closes the connection.
  void dispose() {
    _isDisposed = true;
    _cleanupTimers();
    _channel?.sink.close(ws_status.normalClosure);
    _statusController.close();
    _eventController.close();
    for (final controller in _subscriptionControllers.values) {
      controller.close();
    }
    _subscriptionControllers.clear();
    _responseCompleters.clear();
  }
}
