import 'dart:io';
// lib/features/remote_control/data/repositories/webos_remote_channel.dart
// WebOS remote channel implementation using WebOS socket data source.

import 'dart:async';

import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/exceptions.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/result/result.dart';
import '../../../../../core/utils/logger.dart';
import '../../domain/entities/channel_status.dart';
import '../../domain/entities/remote_key.dart';
import '../../domain/entities/volume_state.dart';
import '../../domain/repositories/remote_channel.dart';
import '../datasources/pointer_socket_datasource.dart'
    show PointerSocketDataSource;
import '../datasources/webos_socket_datasource.dart'
    show WebOsSocketDataSource, WebOsConnectionStatus;
import '../mappers/connection_info_mapper.dart';
import '../mappers/ssap_key_mapper.dart';
import '../models/ssap_message_model.dart'
    show PairingResult, PairingResultPatterns;

/// WebOS remote channel for Wi‑Fi control.
class WebOsRemoteChannel implements RemoteChannel {
  WebOsRemoteChannel({
    required this.socketDataSource,
    required this.pointerDataSource,
    required this.keyMapper,
    String? initialClientKey,
  }) : _clientKey = initialClientKey,
       _volumeController = StreamController<VolumeState>.broadcast() {
    _socketStatusSub = socketDataSource.statusStream.listen(_onSocketStatus);
  }

  final WebOsSocketDataSource socketDataSource;
  final PointerSocketDataSource pointerDataSource;
  final SsapKeyMapper keyMapper;
  final String? _clientKey;
  final StreamController<VolumeState> _volumeController;
  final _statusController = StreamController<ChannelStatus>.broadcast();
  late final StreamSubscription<WebOsConnectionStatus> _socketStatusSub;

  String? get clientKey => _clientKey ?? socketDataSource.effectiveClientKey;

  bool _isInitialized = false;
  bool _hadSession = false;
  bool _isDisposed = false;
  Future<Result<Unit>>? _pendingConnect;
  ChannelStatus _status = const ChannelStatus.unavailable('Disconnected');
  bool _isMute = false;
  int _currentVolume = 0;
  Timer? _volumeSubscriptionTimer;
  StreamSubscription<Map<String, dynamic>>? _volumeSub;

  /// How long to wait for the TV to answer the register message.
  static const _registerTimeout = Duration(seconds: 5);

  @override
  ChannelKind get kind => ChannelKind.wifi;

  /// Current status. Available only once registered with the TV.
  ChannelStatus get currentStatus => _status;

  @override
  Stream<ChannelStatus> watchStatus() async* {
    yield _status;
    yield* _statusController.stream;
  }

  void _setStatus(ChannelStatus status) {
    if (_isDisposed || status == _status) return;
    _status = status;
    _statusController.add(status);
  }

  /// Follows the socket: a drop invalidates the registration, and an
  /// automatic reconnection registers again.
  void _onSocketStatus(WebOsConnectionStatus status) {
    switch (status) {
      case WebOsConnectionStatus.connected:
        if (!_isInitialized && _pendingConnect == null && _hadSession) {
          connect();
        }
      case WebOsConnectionStatus.connecting:
      case WebOsConnectionStatus.reconnecting:
        _dropSession();
        _setStatus(const ChannelStatus.connecting());
      case WebOsConnectionStatus.disconnected:
      case WebOsConnectionStatus.failed:
        _dropSession();
        if (_pendingConnect == null) {
          _setStatus(const ChannelStatus.unavailable('Disconnected'));
        }
    }
  }

  void _dropSession() {
    if (!_isInitialized) return;
    _isInitialized = false;
    pointerDataSource.reset();
  }

  @override
  bool supports(RemoteKey key) {
    final result = keyMapper.map(key);
    return result.isRight();
  }

  @override
  Future<Result<Unit>> send(RemoteKey key) async {
    // Reject keys without a Wi‑Fi command before touching the network.
    final commandResult = keyMapper.map(key);
    if (commandResult.isLeft()) {
      return Left(Failure.unsupportedKey(key.label, ChannelKind.wifi));
    }

    // Ensure connected and registered
    if (!_isInitialized) {
      final connected = await connect();
      if (connected case Left(:final value)) return Left(value);
    }

    final command = commandResult.fold((l) => throw StateError(l), (r) => r);

    try {
      return await _sendCommand(command, key);
    } on Exception catch (e) {
      return Left(_mapException(e));
    }
  }

  /// Stream of volume state changes from the TV.
  Stream<VolumeState> get volumeStream => _volumeController.stream;

  /// Current volume state.
  VolumeState get currentVolumeState =>
      VolumeState(volume: _currentVolume, muted: _isMute);

  /// Connects, registers with the stored client key and starts subscriptions.
  ///
  /// Safe to call more than once: concurrent calls share one attempt and it
  /// returns immediately once registered.
  Future<Result<Unit>> connect() {
    if (_isInitialized) return Future.value(const Right(unit));
    return _pendingConnect ??= _connect().whenComplete(
      () => _pendingConnect = null,
    );
  }

  Future<Result<Unit>> _connect() async {
    _setStatus(const ChannelStatus.connecting());
    final result = await _initialize();
    return result.fold(
      (e) {
        _setStatus(ChannelStatus.unavailable(e.toString()));
        return Left(_mapException(e));
      },
      (_) {
        _hadSession = true;
        _setStatus(const ChannelStatus.available());
        return const Right(unit);
      },
    );
  }

  /// Retries [connect] every [interval] until it succeeds or [timeout]
  /// passes (used after turning the TV on, PLAN.md §9.6).
  Future<bool> reconnect({
    Duration timeout = const Duration(seconds: 20),
    Duration interval = const Duration(seconds: 2),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!_isDisposed) {
      if ((await connect()).isRight()) return true;
      if (DateTime.now().add(interval).isAfter(deadline)) return false;
      await Future<void>.delayed(interval);
    }
    return false;
  }

  /// MAC address reported by the TV, normalized, or null if unknown.
  Future<String?> fetchMacAddress() async {
    if (!_isInitialized) return null;
    final result = await socketDataSource.request(connectionInfoUri, {});
    return result.fold((_) => null, macFromConnectionInfo);
  }

  /// Initializes the connection and starts volume subscription.
  Future<Either<Exception, void>> _initialize() async {
    // Connect to main socket
    final connectResult = await socketDataSource.connect();
    if (connectResult.isLeft()) {
      return connectResult;
    }

    // Register with the stored client key; without it the TV rejects requests.
    final key = _clientKey ?? socketDataSource.effectiveClientKey;
    if (key == null) return const Left(NotPairedException());
    final PairingResult registration;
    try {
      registration = await socketDataSource
          .register(clientKey: key)
          .firstWhere(
            (r) => r.maybeWhen(
              connecting: () => false,
              waitingUser: () => false,
              orElse: () => true,
            ),
          )
          .timeout(_registerTimeout);
    } on TimeoutException {
      return const Left(RequestTimeoutException());
    } on StateError {
      return const Left(NotPairedException());
    }
    final registered = registration.maybeWhen(
      registered: (_) => true,
      orElse: () => false,
    );
    if (!registered) return const Left(NotPairedException());

    // Initialize pointer socket
    final pointerResult = await pointerDataSource.initialize();
    if (pointerResult.isLeft()) {
      AppLogger.warning(
        'Pointer socket init failed: ${pointerResult.fold((l) => l.toString(), (r) => '')}',
        name: 'WebOsRemoteChannel',
      );
      // Pointer socket is optional for basic control
    }

    // Start volume subscription
    await _startVolumeSubscription();

    _isInitialized = true;
    return const Right(null);
  }

  /// Starts the volume subscription.
  Future<void> _startVolumeSubscription() async {
    _volumeSubscriptionTimer?.cancel();
    await _volumeSub?.cancel();

    final subscription = socketDataSource.subscribe('ssap://audio/getVolume');
    _volumeSubscriptionTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      // Periodically request volume to catch up if subscription missed events
      socketDataSource.request('ssap://audio/getVolume', {}).then((result) {
        result.fold((_) {}, (payload) => _handleVolumeEvent(payload));
      });
    });

    _volumeSub = subscription.listen(
      _handleVolumeEvent,
      onError: (e) {
        AppLogger.warning(
          'Volume subscription error: $e',
          name: 'WebOsRemoteChannel',
        );
      },
      onDone: () {
        AppLogger.info('Volume subscription ended', name: 'WebOsRemoteChannel');
      },
    );
  }

  /// Handles volume events from the TV.
  void _handleVolumeEvent(Map<String, dynamic> payload) {
    final volume = payload['volume'] as int?;
    final muted = payload['muted'] as bool?;

    if (volume != null) _currentVolume = volume;
    if (muted != null) _isMute = muted;

    _volumeController.add(VolumeState(volume: _currentVolume, muted: _isMute));
  }

  /// Sends a mapped Wi‑Fi command.
  Future<Result<Unit>> _sendCommand(WifiCommand command, RemoteKey key) async {
    return switch (command) {
      WifiRequest(:final uri, :final payload) => _sendRequest(
        uri,
        payload,
        key,
      ),
      WifiPointerButton(:final name) => _sendPointerButton(name, key),
    };
  }

  /// Sends an SSAP request.
  Future<Result<Unit>> _sendRequest(
    String uri,
    Map<String, dynamic> payload,
    RemoteKey key,
  ) async {
    // Special handling for mute toggle
    Map<String, dynamic> finalPayload = payload;
    if (uri == 'ssap://audio/setMute' && key == const RemoteKey.mute()) {
      finalPayload = keyMapper.mutePayload(_isMute);
    }

    final result = await socketDataSource.request(uri, finalPayload);
    return result.fold(
      (error) => Left(_mapException(error)),
      (_) => const Right(unit),
    );
  }

  /// Sends a pointer button command.
  Future<Result<Unit>> _sendPointerButton(String name, RemoteKey key) async {
    final result = await pointerDataSource.sendButton(name);
    return result.fold(
      (error) => Left(_mapException(error)),
      (_) => const Right(unit),
    );
  }

  /// Maps data layer exceptions to domain failures.
  Failure _mapException(Exception e) {
    return switch (e) {
      RequestTimeoutException() => const Failure.timeout(ChannelKind.wifi),
      TvNotReachableException() => const Failure.tvNotReachable(),
      SocketException() ||
      WebSocketException() ||
      HandshakeException() => const Failure.tvNotReachable(),
      TvRejectedException(:final message) when message.contains('pairing') =>
        const Failure.tvRejectedPairing(),
      TvRejectedException() => const Failure.tvNotReachable(),
      NotPairedException() => const Failure.notPaired(),
      UnsupportedKeyException(:final keyName, :final channel) =>
        Failure.unsupportedKey(keyName, channel),
      _ => Failure.unexpected(e.toString()),
    };
  }

  /// Disposes the channel and closes subscriptions.
  void dispose() {
    _isDisposed = true;
    _socketStatusSub.cancel();
    _volumeSub?.cancel();
    _volumeSubscriptionTimer?.cancel();
    _volumeController.close();
    _statusController.close();
    socketDataSource.dispose();
    pointerDataSource.dispose();
  }
}
