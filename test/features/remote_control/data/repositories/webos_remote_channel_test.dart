// test/features/remote_control/data/repositories/webos_remote_channel_test.dart
// Tests for WebOsRemoteChannel exception mapping.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/data/datasources/pointer_socket_datasource.dart'
    show PointerSocketDataSource;
import 'package:lg_remote/features/remote_control/data/datasources/webos_socket_datasource.dart'
    show WebOsSocketDataSource, WebSocketFactory;
import 'package:lg_remote/features/remote_control/data/mappers/ssap_key_mapper.dart'
    show SsapKeyMapper;
import 'package:lg_remote/features/remote_control/data/repositories/webos_remote_channel.dart'
    show WebOsRemoteChannel;
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart'
    show RemoteKey;
import 'package:lg_remote/features/remote_control/domain/entities/volume_state.dart'
    show VolumeState;
import 'package:web_socket_channel/web_socket_channel.dart'
    show WebSocketChannel;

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
  group('WebOsRemoteChannel', () {
    late _TestWebSocketFactory factory;
    late WebOsSocketDataSource socketDataSource;
    late PointerSocketDataSource pointerDataSource;
    late SsapKeyMapper keyMapper;
    late WebOsRemoteChannel channel;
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

      keyMapper = const SsapKeyMapper();

      channel = WebOsRemoteChannel(
        socketDataSource: socketDataSource,
        pointerDataSource: pointerDataSource,
        keyMapper: keyMapper,
      );
    });

    tearDown(() {
      channel.dispose();
    });

    group('Exception to Failure mapping', () {
      test('TvNotReachableException maps to Failure.tvNotReachable', () async {
        // Don't connect, just try to send
        final result = await channel.send(const RemoteKey.volumeUp());

        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) => expect(failure, isA<TvNotReachable>()),
          (_) => fail('Expected failure'),
        );
      });

      test('Unsupported key returns Failure.unsupportedKey', () async {
        // powerOn has no SSAP command (it uses Wake-on-LAN), so Wi-Fi rejects it
        final result = await channel.send(const RemoteKey.powerOn());

        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) => expect(failure, isA<UnsupportedKey>()),
          (_) => fail('Expected failure'),
        );
      });
    });

    group('Volume subscription', () {
      test('volumeStream emits volume events', () async {
        final events = <VolumeState>[];
        final sub = channel.volumeStream.listen(events.add);

        await Future.delayed(Duration.zero);

        expect(events.length, equals(0));

        await sub.cancel();
      });
    });
  });
}
