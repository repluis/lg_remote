// test/features/remote_control/data/datasources/wol_datasource_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/core/utils/mac_address.dart';
import 'package:lg_remote/features/remote_control/data/datasources/wol_datasource.dart';
import 'package:lg_remote/features/remote_control/data/mappers/connection_info_mapper.dart';

void main() {
  group('MacAddress', () {
    test('normalizes common formats', () {
      expect(MacAddress.normalize('a4:5e:60:01:02:03'), 'A4:5E:60:01:02:03');
      expect(MacAddress.normalize('A4-5E-60-01-02-03'), 'A4:5E:60:01:02:03');
      expect(MacAddress.normalize('a45e.6001.0203'), 'A4:5E:60:01:02:03');
      expect(MacAddress.normalize(' a45e60010203 '), 'A4:5E:60:01:02:03');
    });

    test('rejects invalid or placeholder MACs', () {
      expect(MacAddress.normalize(null), isNull);
      expect(MacAddress.normalize(''), isNull);
      expect(MacAddress.normalize('A4:5E:60:01:02'), isNull);
      expect(MacAddress.normalize('G4:5E:60:01:02:03'), isNull);
      expect(MacAddress.normalize('00:00:00:00:00:00'), isNull);
      expect(MacAddress.normalize('FF:FF:FF:FF:FF:FF'), isNull);
    });
  });

  group('WolDataSource.buildMagicPacket (§12.3)', () {
    test('is 102 bytes: 6 × 0xFF + the MAC 16 times', () {
      final packet = WolDataSource.buildMagicPacket('A4:5E:60:01:02:03');
      expect(packet.length, 102);
      expect(packet.sublist(0, 6), List.filled(6, 0xFF));
      for (var i = 0; i < 16; i++) {
        expect(packet.sublist(6 + i * 6, 12 + i * 6), [
          0xA4,
          0x5E,
          0x60,
          0x01,
          0x02,
          0x03,
        ]);
      }
    });

    test('invalid MAC throws', () {
      expect(
        () => WolDataSource.buildMagicPacket('not-a-mac'),
        throwsFormatException,
      );
    });

    test('targets: subnet broadcast, global broadcast and the TV', () {
      expect(WolDataSource.targetsFor('192.168.0.42').map((a) => a.address), [
        '192.168.0.255',
        '255.255.255.255',
        '192.168.0.42',
      ]);
      expect(WolDataSource.targetsFor('not-an-ip').map((a) => a.address), [
        '255.255.255.255',
      ]);
    });

    test('sends the packet over UDP', () async {
      final receiver = await RawDatagramSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      addTearDown(receiver.close);
      final ds = WolDataSource(
        port: receiver.port,
        repeats: 2,
        gap: const Duration(milliseconds: 30),
      );

      final received = <int>[];
      receiver.listen((event) {
        if (event != RawSocketEvent.read) return;
        for (var d = receiver.receive(); d != null; d = receiver.receive()) {
          received.add(d.data.length);
        }
      });
      await ds.send('A4:5E:60:01:02:03', tvIp: '127.0.0.1');
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // Only the unicast copy to 127.0.0.1 reaches a loopback socket (and on
      // Windows an ICMP "port unreachable" may cut later rounds short).
      expect(received, isNotEmpty);
      expect(received, everyElement(102));
    });
  });

  group('macFromConnectionInfo', () {
    test('prefers the connected interface', () {
      expect(
        macFromConnectionInfo({
          'wiredInfo': {
            'macAddress': 'aa:aa:aa:aa:aa:aa',
            'state': 'disconnected',
          },
          'wifiInfo': {'macAddress': 'bb:bb:bb:bb:bb:bb', 'state': 'connected'},
        }),
        'BB:BB:BB:BB:BB:BB',
      );
    });

    test('falls back to wired, then top-level', () {
      expect(
        macFromConnectionInfo({
          'wiredInfo': {'macAddress': 'aa:aa:aa:aa:aa:aa'},
          'wifiInfo': {'macAddress': 'bb:bb:bb:bb:bb:bb'},
        }),
        'AA:AA:AA:AA:AA:AA',
      );
      expect(
        macFromConnectionInfo({'macAddress': 'cc-cc-cc-cc-cc-cc'}),
        'CC:CC:CC:CC:CC:CC',
      );
      expect(macFromConnectionInfo({'returnValue': true}), isNull);
    });
  });
}
