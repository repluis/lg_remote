import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/features/remote_control/data/encoders/lg_ir_code_table.dart';
import 'package:lg_remote/features/remote_control/data/encoders/nec_encoder.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';

/// "NEC 32 bits" vectors of every ✅ row of PLAN.md table §7.2.
final _verifiedVectors = <RemoteKey, int>{
  const RemoteKey.power(): 0x20DF10EF,
  const RemoteKey.volumeUp(): 0x20DF40BF,
  const RemoteKey.volumeDown(): 0x20DFC03F,
  const RemoteKey.mute(): 0x20DF906F,
  const RemoteKey.channelUp(): 0x20DF00FF,
  const RemoteKey.channelDown(): 0x20DF807F,
  const RemoteKey.up(): 0x20DF02FD,
  const RemoteKey.down(): 0x20DF827D,
  const RemoteKey.left(): 0x20DFE01F,
  const RemoteKey.right(): 0x20DF609F,
  const RemoteKey.ok(): 0x20DF22DD,
  const RemoteKey.back(): 0x20DF14EB,
  const RemoteKey.home(): 0x20DF3EC1,
  const RemoteKey.exit(): 0x20DFDA25,
  const RemoteKey.settings(): 0x20DFC23D,
  const RemoteKey.info(): 0x20DF55AA,
  const RemoteKey.guide(): 0x20DFD52A,
  const RemoteKey.input(): 0x20DFD02F,
  const RemoteKey.digit0(): 0x20DF08F7,
  const RemoteKey.digit1(): 0x20DF8877,
  const RemoteKey.digit2(): 0x20DF48B7,
  const RemoteKey.digit3(): 0x20DFC837,
  const RemoteKey.digit4(): 0x20DF28D7,
  const RemoteKey.digit5(): 0x20DFA857,
  const RemoteKey.digit6(): 0x20DF6897,
  const RemoteKey.digit7(): 0x20DFE817,
  const RemoteKey.digit8(): 0x20DF18E7,
  const RemoteKey.digit9(): 0x20DF9867,
  const RemoteKey.play(): 0x20DF0DF2,
  const RemoteKey.pause(): 0x20DF5DA2,
  const RemoteKey.stop(): 0x20DF8D72,
  const RemoteKey.rewind(): 0x20DFF10E,
  const RemoteKey.fastForward(): 0x20DF718E,
  const RemoteKey.red(): 0x20DF4EB1,
  const RemoteKey.green(): 0x20DF8E71,
  const RemoteKey.yellow(): 0x20DFC639,
  const RemoteKey.blue(): 0x20DF8679,
};

/// Decodes a 67-value NEC pattern back to its MSB-first 32-bit value.
int _decodeMsbFirst(List<int> pattern) {
  final bits = <int>[
    for (var i = 0; i < 32; i++) pattern[3 + i * 2] == 1687 ? 1 : 0,
  ];
  var value = 0;
  for (var byte = 0; byte < 4; byte++) {
    var b = 0;
    for (var i = 0; i < 8; i++) {
      b = (b << 1) | bits[byte * 8 + i]; // LSB was sent first → reverses
    }
    value = (value << 8) | b;
  }
  return value;
}

void main() {
  final encoder = NecEncoder();
  final table = LgIrCodeTable();

  group('NecEncoder', () {
    test('Power (0x04, 0x08) is 0x20DF10EF', () {
      expect(NecEncoder.toMsbFirst32(0x04, 0x08), 0x20DF10EF);
      expect(
        _decodeMsbFirst(encoder.encode(address: 4, command: 8)),
        0x20DF10EF,
      );
    });

    test('frame has 67 values: 9000/4500 header and 562 footer', () {
      final p = encoder.encode(address: 0x04, command: 0x08);
      expect(p, hasLength(67));
      expect(p.take(2), [9000, 4500]);
      expect(p.last, 562);
      for (var i = 2; i < 66; i += 2) {
        expect(p[i], 562, reason: 'bit mark at $i');
        expect(p[i + 1], anyOf(562, 1687), reason: 'bit space at ${i + 1}');
      }
    });

    test('rejects address or command outside 0..255', () {
      expect(
        () => encoder.encode(address: 256, command: 0),
        throwsArgumentError,
      );
      expect(
        () => encoder.encode(address: 0, command: -1),
        throwsArgumentError,
      );
    });

    test('carrier is 38 kHz', () => expect(NecEncoder.carrierHz, 38000));
  });

  group('LgIrCodeTable + NecEncoder against PLAN.md §7.2', () {
    for (final entry in _verifiedVectors.entries) {
      test(
        '${entry.key.label} → 0x${entry.value.toRadixString(16).toUpperCase()}',
        () {
          final command = table.commandFor(entry.key);
          expect(command, isNotNull);
          final pattern = encoder.encode(
            address: LgIrCodeTable.address,
            command: command!,
          );
          expect(_decodeMsbFirst(pattern), entry.value);
        },
      );
    }

    test('YouTube has no IR code (Wi-Fi only)', () {
      expect(table.commandFor(const RemoteKey.youtube()), isNull);
      expect(table.supports(const RemoteKey.youtube()), isFalse);
    });

    test('overrides win over defaults', () {
      final custom = LgIrCodeTable(overrides: {const RemoteKey.hdmi1(): 0x5A});
      expect(custom.commandFor(const RemoteKey.hdmi1()), 0x5A);
      expect(custom.commandFor(const RemoteKey.power()), 0x08);
    });
  });
}
