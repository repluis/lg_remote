// lib/features/remote_control/data/datasources/wol_datasource.dart
// Wake‑on‑LAN magic packet over UDP (PLAN.md §9.6).

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../../../../core/utils/mac_address.dart';

/// Sends Wake‑on‑LAN magic packets.
class WolDataSource {
  const WolDataSource({
    this.port = 9,
    this.repeats = 3,
    this.gap = const Duration(milliseconds: 100),
  });

  final int port;
  final int repeats;
  final Duration gap;

  /// Builds the 102‑byte magic packet: 6 × 0xFF + 16 × MAC.
  /// Throws [FormatException] for an invalid MAC.
  static Uint8List buildMagicPacket(String mac) {
    final macBytes = MacAddress.bytes(mac);
    final packet = Uint8List(102);
    packet.fillRange(0, 6, 0xFF);
    for (var i = 0; i < 16; i++) {
      packet.setRange(6 + i * 6, 12 + i * 6, macBytes);
    }
    return packet;
  }

  /// Destinations for a TV at [tvIp]: the /24 subnet broadcast (the
  /// common home network), the global broadcast and the TV itself.
  static List<InternetAddress> targetsFor(String tvIp) {
    final targets = <InternetAddress>[InternetAddress('255.255.255.255')];
    final ip = InternetAddress.tryParse(tvIp);
    if (ip != null && ip.type == InternetAddressType.IPv4) {
      final parts = ip.address.split('.');
      targets.insert(
        0,
        InternetAddress('${parts[0]}.${parts[1]}.${parts[2]}.255'),
      );
      targets.add(ip);
    }
    return targets;
  }

  /// Sends the magic packet for [mac] [repeats] times to every target.
  Future<void> send(String mac, {required String tvIp}) async {
    final packet = buildMagicPacket(mac);
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    try {
      socket.broadcastEnabled = true;
      final targets = targetsFor(tvIp);
      for (var round = 0; round < repeats; round++) {
        for (final target in targets) {
          socket.send(packet, target, port);
        }
        if (round < repeats - 1) await Future<void>.delayed(gap);
      }
      // Closing right away can drop datagrams still queued by the OS.
      await Future<void>.delayed(const Duration(milliseconds: 50));
    } finally {
      socket.close();
    }
  }
}
