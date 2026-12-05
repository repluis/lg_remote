// test/features/remote_control/data/datasources/webos_socket_datasource_test.dart
// Tests for WebOsSocketDataSource.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lg_remote/features/remote_control/data/datasources/webos_socket_datasource.dart'
    show WebOsSocketDataSource, WebOsConnectionStatus, WebSocketFactory;
import 'package:web_socket_channel/web_socket_channel.dart'
    show WebSocketChannel;
import 'package:lg_remote/features/remote_control/data/models/ssap_message_model.dart'
    show PairingResult;

class _TestWebSocketFactory implements WebSocketFactory {
  @override
  Future<WebSocketChannel> connect(
    String url, {
    HttpClient? customClient,
  }) async {
    throw const SocketException('Connection refused');
  }
}

void main() {
  group('WebOsSocketDataSource', () {
    late _TestWebSocketFactory factory;
    late WebOsSocketDataSource dataSource;
    const tvIp = '192.168.1.100';

    setUp(() {
      factory = _TestWebSocketFactory();
      dataSource = WebOsSocketDataSource(tvIp: tvIp, socketFactory: factory);
    });

    tearDown(() {
      dataSource.dispose();
    });

    test('initial status is disconnected', () {
      expect(
        dataSource.currentStatus,
        equals(WebOsConnectionStatus.disconnected),
      );
      expect(dataSource.isConnected, isFalse);
    });

    test('connect returns Left when factory throws', () async {
      final result = await dataSource.connect();
      expect(result.isLeft(), isTrue);
      expect(dataSource.currentStatus, equals(WebOsConnectionStatus.failed));
    });

    test('effectiveClientKey returns provided client key', () {
      final ds = WebOsSocketDataSource(
        tvIp: tvIp,
        clientKey: 'test-key',
        socketFactory: factory,
      );
      expect(ds.effectiveClientKey, equals('test-key'));
      ds.dispose();
    });

    test('effectiveClientKey returns null when not provided', () {
      final ds = WebOsSocketDataSource(tvIp: tvIp, socketFactory: factory);
      expect(ds.effectiveClientKey, isNull);
      ds.dispose();
    });

    test('isSecure is false by default', () {
      final ds = WebOsSocketDataSource(tvIp: tvIp, socketFactory: factory);
      expect(ds.isSecure, isFalse);
      ds.dispose();
    });

    test('register returns a stream', () {
      final stream = dataSource.register();
      expect(stream, isA<Stream<PairingResult>>());
    });
  });
}
