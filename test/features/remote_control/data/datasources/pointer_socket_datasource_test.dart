// test/features/remote_control/data/datasources/pointer_socket_datasource_test.dart
// Tests for PointerSocketDataSource.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lg_remote/core/error/exceptions.dart';
import 'package:lg_remote/features/remote_control/data/datasources/pointer_socket_datasource.dart'
    show PointerSocketDataSource;
import 'package:lg_remote/features/remote_control/data/datasources/webos_socket_datasource.dart'
    show WebOsSocketDataSource, WebSocketFactory;
import 'package:web_socket_channel/web_socket_channel.dart'
    show WebSocketChannel;

class _TestWebSocketFactory implements WebSocketFactory {
  @override
  Future<WebSocketChannel> connect(
    String url, {
    HttpClient? customClient,
  }) async {
    throw UnimplementedError();
  }
}

void main() {
  group('PointerSocketDataSource', () {
    late _TestWebSocketFactory factory;
    late WebOsSocketDataSource socketDataSource;
    late PointerSocketDataSource pointerDataSource;
    const tvIp = '192.168.1.100';

    setUp(() {
      factory = _TestWebSocketFactory();
      socketDataSource = WebOsSocketDataSource(
        tvIp: tvIp,
        socketFactory: factory,
      );
      pointerDataSource = PointerSocketDataSource(
        webOsSocketDataSource: socketDataSource,
        socketFactory: factory,
      );
    });

    tearDown(() {
      pointerDataSource.dispose();
      socketDataSource.dispose();
    });

    test('isConnected is false initially', () {
      expect(pointerDataSource.isConnected, isFalse);
    });

    test('sendButton returns TvNotReachable when not connected', () async {
      final result = await pointerDataSource.sendButton('UP');
      expect(result.isLeft(), isTrue);
      result.fold(
        (l) => expect(l, isA<TvNotReachableException>()),
        (r) => fail('Expected failure'),
      );
    });

    test('click returns TvNotReachable when not connected', () async {
      final result = await pointerDataSource.click();
      expect(result.isLeft(), isTrue);
      result.fold(
        (l) => expect(l, isA<TvNotReachableException>()),
        (r) => fail('Expected failure'),
      );
    });

    test('scroll returns TvNotReachable when not connected', () async {
      final result = await pointerDataSource.scroll(0, -5);
      expect(result.isLeft(), isTrue);
      result.fold(
        (l) => expect(l, isA<TvNotReachableException>()),
        (r) => fail('Expected failure'),
      );
    });
  });
}
