// test/features/remote_control/data/repositories/webos_remote_channel_session_test.dart
// Session behaviour of the Wi‑Fi channel against a tiny in-process TV.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/data/datasources/pointer_socket_datasource.dart';
import 'package:lg_remote/features/remote_control/data/datasources/webos_socket_datasource.dart';
import 'package:lg_remote/features/remote_control/data/mappers/ssap_key_mapper.dart';
import 'package:lg_remote/features/remote_control/data/repositories/webos_remote_channel.dart';
import 'package:lg_remote/features/remote_control/domain/entities/channel_status.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Minimal TV: registers the known key and answers every request.
class _MiniTv {
  late HttpServer server;
  final sockets = <WebSocket>[];
  final registrations = <String>[];
  final requests = <String>[];
  bool online = true;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      if (!online || !WebSocketTransformer.isUpgradeRequest(req)) {
        req.response.statusCode = 503;
        await req.response.close();
        return;
      }
      final ws = await WebSocketTransformer.upgrade(req);
      sockets.add(ws);
      ws.listen((raw) {
        // A closed (powered off) TV does not answer.
        if (ws.closeCode != null || !online) return;
        final msg = jsonDecode(raw as String) as Map<String, dynamic>;
        final id = msg['id'];
        if (msg['type'] == 'register') {
          registrations.add(id as String);
          ws.add(
            jsonEncode({
              'type': 'registered',
              'id': id,
              'payload': {'client-key': 'key'},
            }),
          );
        } else {
          requests.add(msg['uri'] as String);
          final payload = <String, dynamic>{'returnValue': true};
          if (msg['uri'] ==
              'ssap://com.webos.service.connectionmanager/getinfo') {
            payload['wiredInfo'] = {
              'macAddress': 'a4:5e:60:01:02:03',
              'state': 'connected',
            };
          }
          ws.add(
            jsonEncode({'type': 'response', 'id': id, 'payload': payload}),
          );
        }
      });
    });
  }

  /// Simulates the TV turning off: drops every connection.
  Future<void> powerOff() async {
    online = false;
    for (final s in sockets) {
      await s.close();
    }
    sockets.clear();
  }

  Future<void> stop() => server.close(force: true);
}

/// Sends every URL to the mini TV over plain ws (wss always fails).
class _LocalFactory implements WebSocketFactory {
  _LocalFactory(this.port);
  final int port;

  @override
  Future<WebSocketChannel> connect(String url, {HttpClient? customClient}) {
    if (url.startsWith('wss://')) {
      throw const SocketException('no tls in tests');
    }
    return DefaultWebSocketFactory(handshakeTimeout: const Duration(seconds: 2))
        .connect('ws://127.0.0.1:$port/');
  }
}

void main() {
  late _MiniTv tv;
  late WebOsRemoteChannel channel;

  setUp(() async {
    tv = _MiniTv();
    await tv.start();
    final factory = _LocalFactory(tv.server.port);
    final socket = WebOsSocketDataSource(
      tvIp: '127.0.0.1',
      clientKey: 'key',
      socketFactory: factory,
    );
    channel = WebOsRemoteChannel(
      socketDataSource: socket,
      pointerDataSource: PointerSocketDataSource(
        webOsSocketDataSource: socket,
        socketFactory: factory,
      ),
      keyMapper: const SsapKeyMapper(),
      initialClientKey: 'key',
    );
  });

  tearDown(() async {
    channel.dispose();
    await tv.stop();
  });

  test('starts unavailable and becomes available once registered', () async {
    expect(await channel.watchStatus().first, isA<ChannelStatusUnavailable>());
    final result = await channel.connect();
    expect(result.isRight(), isTrue);
    expect(channel.currentStatus, isA<ChannelStatusAvailable>());
    expect(tv.registrations, hasLength(1));
  });

  test('concurrent connects share one registration', () async {
    await Future.wait([
      channel.connect(),
      channel.connect(),
      channel.connect(),
    ]);
    expect(tv.registrations, hasLength(1));
  });

  test('sends requests after registering', () async {
    final result = await channel.send(const RemoteKey.volumeUp());
    expect(result.isRight(), isTrue);
    expect(tv.requests, contains('ssap://audio/volumeUp'));
  });

  test('reads the MAC of the connected interface', () async {
    await channel.connect();
    expect(await channel.fetchMacAddress(), 'A4:5E:60:01:02:03');
  });

  test('unreachable TV maps to TvNotReachable and stays unavailable', () async {
    tv.online = false;
    final result = await channel.connect();
    expect(result.getLeft().toNullable(), isA<TvNotReachable>());
    expect(channel.currentStatus, isA<ChannelStatusUnavailable>());
  });

  test('registers again after the TV comes back', () async {
    await channel.connect();
    await tv.powerOff();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(channel.currentStatus, isNot(isA<ChannelStatusAvailable>()));

    tv.online = true;
    final back = await channel.reconnect(
      timeout: const Duration(seconds: 10),
      interval: const Duration(milliseconds: 300),
    );
    expect(back, isTrue);
    expect(channel.currentStatus, isA<ChannelStatusAvailable>());
    expect(tv.registrations.length, greaterThanOrEqualTo(2));

    final result = await channel.send(const RemoteKey.volumeDown());
    expect(result.isRight(), isTrue);
  });
}
