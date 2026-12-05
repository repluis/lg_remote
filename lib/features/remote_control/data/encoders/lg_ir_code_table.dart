// lib/features/remote_control/data/encoders/lg_ir_code_table.dart
// LG NEC infrared command codes (PLAN.md §7.2). Address is always 0x04.

import '../../domain/entities/remote_key.dart';

/// LG IR code table with optional per-TV overrides.
class LgIrCodeTable {
  /// Creates a table; [overrides] win over the default codes.
  LgIrCodeTable({Map<RemoteKey, int> overrides = const {}})
    : _overrides = Map.unmodifiable(overrides);

  /// NEC address used by LG TVs.
  static const int address = 0x04;

  final Map<RemoteKey, int> _overrides;

  /// Default command byte per key (table §7.2). Keys without IR are absent.
  static final Map<RemoteKey, int> defaults = Map.unmodifiable({
    const RemoteKey.power(): 0x08,
    const RemoteKey.powerOn(): 0xC4,
    const RemoteKey.powerOff(): 0xC5,
    const RemoteKey.volumeUp(): 0x02,
    const RemoteKey.volumeDown(): 0x03,
    const RemoteKey.mute(): 0x09,
    const RemoteKey.channelUp(): 0x00,
    const RemoteKey.channelDown(): 0x01,
    const RemoteKey.up(): 0x40,
    const RemoteKey.down(): 0x41,
    const RemoteKey.left(): 0x07,
    const RemoteKey.right(): 0x06,
    const RemoteKey.ok(): 0x44,
    const RemoteKey.back(): 0x28,
    const RemoteKey.home(): 0x7C,
    const RemoteKey.exit(): 0x5B,
    const RemoteKey.settings(): 0x43,
    const RemoteKey.quickMenu(): 0x45,
    const RemoteKey.info(): 0xAA,
    const RemoteKey.guide(): 0xAB,
    const RemoteKey.input(): 0x0B,
    const RemoteKey.subtitles(): 0x39,
    const RemoteKey.digit0(): 0x10,
    const RemoteKey.digit1(): 0x11,
    const RemoteKey.digit2(): 0x12,
    const RemoteKey.digit3(): 0x13,
    const RemoteKey.digit4(): 0x14,
    const RemoteKey.digit5(): 0x15,
    const RemoteKey.digit6(): 0x16,
    const RemoteKey.digit7(): 0x17,
    const RemoteKey.digit8(): 0x18,
    const RemoteKey.digit9(): 0x19,
    const RemoteKey.dash(): 0x4C,
    const RemoteKey.play(): 0xB0,
    const RemoteKey.pause(): 0xBA,
    const RemoteKey.stop(): 0xB1,
    const RemoteKey.rewind(): 0x8F,
    const RemoteKey.fastForward(): 0x8E,
    const RemoteKey.red(): 0x72,
    const RemoteKey.green(): 0x71,
    const RemoteKey.yellow(): 0x63,
    const RemoteKey.blue(): 0x61,
    const RemoteKey.hdmi1(): 0xCE,
    const RemoteKey.hdmi2(): 0xCC,
    const RemoteKey.hdmi3(): 0xE9,
    const RemoteKey.liveTv(): 0xD6,
    const RemoteKey.netflix(): 0x56,
    const RemoteKey.primeVideo(): 0x5C,
  });

  /// Command byte for [key], or null when the key has no IR code.
  int? commandFor(RemoteKey key) => _overrides[key] ?? defaults[key];

  /// Whether [key] can be sent over IR.
  bool supports(RemoteKey key) => commandFor(key) != null;

  /// Returns a copy with [overrides] applied on top of the current ones.
  LgIrCodeTable withOverrides(Map<RemoteKey, int> overrides) =>
      LgIrCodeTable(overrides: {..._overrides, ...overrides});
}
