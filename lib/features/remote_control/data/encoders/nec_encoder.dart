// lib/features/remote_control/data/encoders/nec_encoder.dart
// NEC infrared encoder (protocol detail §8).
//
// Produces an alternating ON/OFF microsecond pattern for Android's
// `ConsumerIrManager.transmit`. Carrier is 38 kHz.

class NecEncoder {
  static const int carrierHz = 38000;

  static const int _headerMark = 9000;
  static const int _headerSpace = 4500;
  static const int _bitMark = 562;
  static const int _bit0Space = 562;
  static const int _bit1Space = 1687;
  static const int _footerMark = 562;

  /// Encodes an NEC frame for [address] and [command] (both 0..255).
  ///
  /// Returns 67 microsecond values: header, 32 bits LSB first, footer.
  /// Throws [ArgumentError] if [address] or [command] is outside 0..255.
  List<int> encode({required int address, required int command}) {
    if (address < 0 || address > 255) {
      throw ArgumentError('Address must be between 0 and 255, got $address');
    }
    if (command < 0 || command > 255) {
      throw ArgumentError('Command must be between 0 and 255, got $command');
    }

    final pattern = <int>[_headerMark, _headerSpace];

    // 32 bits: address, ~address, command, ~command — each LSB first.
    final bytes = <int>[
      address & 0xFF,
      (~address) & 0xFF,
      command & 0xFF,
      (~command) & 0xFF,
    ];

    for (final byte in bytes) {
      for (var i = 0; i < 8; i++) {
        final bit = (byte >> i) & 1;
        pattern.add(_bitMark);
        pattern.add(bit == 1 ? _bit1Space : _bit0Space);
      }
    }

    pattern.add(_footerMark);
    return pattern;
  }

  /// Builds the 32-bit NEC value MSB-first from [address] and [command].
  ///
  /// Used for test vectors (§8.2). For example `toMsbFirst32(0x04, 0x08)`
  /// equals `0x20DF10EF` (Power).
  static int toMsbFirst32(int address, int command) {
    final a = _reverseBits8(address & 0xFF);
    final na = _reverseBits8((~address) & 0xFF);
    final c = _reverseBits8(command & 0xFF);
    final nc = _reverseBits8((~command) & 0xFF);
    return (a << 24) | (na << 16) | (c << 8) | nc;
  }

  static int _reverseBits8(int value) {
    var result = 0;
    for (var i = 0; i < 8; i++) {
      result = (result << 1) | ((value >> i) & 1);
    }
    return result;
  }
}
