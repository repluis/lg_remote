// lib/features/remote_control/data/datasources/pointer_socket_datasource.dart
// Pointer socket data source for touchpad/mouse control.

import 'dart:async';
import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as ws_status;

import '../../../../../core/error/exceptions.dart';
import '../../../../../core/utils/logger.dart';
import 'webos_socket_datasource.dart';

/// Pointer socket data source for sending pointer/mouse events.
class PointerSocketDataSource {
  PointerSocketDataSource({
    required this.webOsSocketDataSource,
    WebSocketFactory? socketFactory,
  }) : _socketFactory = socketFactory ?? DefaultWebSocketFactory();

  final WebOsSocketDataSource webOsSocketDataSource;
  final WebSocketFactory _socketFactory;

  WebSocketChannel? _pointerChannel;
  Timer? _moveBatchTimer;
  int _pendingDx = 0;
  int _pendingDy = 0;
  bool _moveDown = false;

  /// Whether the pointer socket is connected.
  bool get isConnected => _pointerChannel != null;

  /// Initializes the pointer socket by requesting the socket path from the TV.
  Future<Either<Exception, void>> initialize() async {
    if (isConnected) return const Right(null);

    // Get the pointer socket path
    final result = await webOsSocketDataSource.request(
      'ssap://com.webos.service.networkinput/getPointerInputSocket',
      {},
    );

    return result.fold((error) => Left(error), (payload) {
      final socketPath = payload['socketPath'] as String?;
      if (socketPath == null) {
        return const Left(
          UnexpectedException('No socketPath in pointer response'),
        );
      }
      return _connectToPointerSocket(socketPath);
    });
  }

  /// Connects to the pointer WebSocket.
  Future<Either<Exception, void>> _connectToPointerSocket(String url) async {
    try {
      // Use the same certificate rule as the main socket
      HttpClient? customClient;
      if (url.startsWith('wss://')) {
        customClient = HttpClient()
          ..badCertificateCallback = (cert, host, port) {
            return host == webOsSocketDataSource.tvIp;
          };
      }

      _pointerChannel = await _socketFactory.connect(
        url,
        customClient: customClient,
      );
      AppLogger.info(
        'Pointer socket connected: $url',
        name: 'PointerSocketDataSource',
      );
      return const Right(null);
    } on Exception catch (e) {
      AppLogger.error(
        'Pointer socket connection failed: $e',
        name: 'PointerSocketDataSource',
      );
      return Left(e);
    }
  }

  /// Sends a button press event (e.g., UP, DOWN, LEFT, RIGHT, ENTER, BACK, etc.).
  Future<Either<Exception, void>> sendButton(String name) async {
    if (!isConnected) {
      return const Left(TvNotReachableException());
    }

    final message = 'type:button\nname:$name\n\n';
    _pointerChannel!.sink.add(message);
    AppLogger.info(
      'Pointer button sent: $name',
      name: 'PointerSocketDataSource',
    );
    return const Right(null);
  }

  /// Moves the pointer by (dx, dy). Batches moves per 16ms frame.
  Future<Either<Exception, void>> move(int dx, int dy) async {
    if (!isConnected) {
      return const Left(TvNotReachableException());
    }

    _pendingDx += dx;
    _pendingDy += dy;
    _moveDown = false;

    // Schedule batched send if not already scheduled
    if (_moveBatchTimer == null || !_moveBatchTimer!.isActive) {
      _moveBatchTimer = Timer(
        const Duration(milliseconds: 16),
        _sendBatchedMove,
      );
    }

    return const Right(null);
  }

  /// Sends the batched move event.
  void _sendBatchedMove() {
    if (!isConnected) return;

    final dx = _pendingDx;
    final dy = _pendingDy;
    _pendingDx = 0;
    _pendingDy = 0;

    if (dx == 0 && dy == 0) return;

    final message = 'type:move\ndx:$dx\ndy:$dy\ndown:${_moveDown ? 1 : 0}\n\n';
    _pointerChannel!.sink.add(message);
    AppLogger.info(
      'Pointer move sent: dx=$dx, dy=$dy',
      name: 'PointerSocketDataSource',
    );
  }

  /// Sends a click event (tap).
  Future<Either<Exception, void>> click() async {
    if (!isConnected) {
      return const Left(TvNotReachableException());
    }

    const message = 'type:click\n\n';
    _pointerChannel!.sink.add(message);
    AppLogger.info('Pointer click sent', name: 'PointerSocketDataSource');
    return const Right(null);
  }

  /// Sends a scroll event.
  Future<Either<Exception, void>> scroll(int dx, int dy) async {
    if (!isConnected) {
      return const Left(TvNotReachableException());
    }

    final message = 'type:scroll\ndx:$dx\ndy:$dy\n\n';
    _pointerChannel!.sink.add(message);
    AppLogger.info(
      'Pointer scroll sent: dx=$dx, dy=$dy',
      name: 'PointerSocketDataSource',
    );
    return const Right(null);
  }

  /// Sends a button down event (for drag operations).
  Future<Either<Exception, void>> buttonDown(String name) async {
    if (!isConnected) {
      return const Left(TvNotReachableException());
    }

    final message = 'type:button\ndown:true\nname:$name\n\n';
    _pointerChannel!.sink.add(message);
    return const Right(null);
  }

  /// Sends a button up event.
  Future<Either<Exception, void>> buttonUp(String name) async {
    if (!isConnected) {
      return const Left(TvNotReachableException());
    }

    final message = 'type:button\ndown:false\nname:$name\n\n';
    _pointerChannel!.sink.add(message);
    return const Right(null);
  }

  /// Drops the pointer socket (e.g. after the main socket reconnects, since
  /// the TV hands out a new socket path per session).
  void reset() {
    _moveBatchTimer?.cancel();
    _pointerChannel?.sink.close(ws_status.normalClosure);
    _pointerChannel = null;
  }

  /// Disposes the pointer socket.
  void dispose() {
    _moveBatchTimer?.cancel();
    _pointerChannel?.sink.close(ws_status.normalClosure);
    _pointerChannel = null;
  }
}
