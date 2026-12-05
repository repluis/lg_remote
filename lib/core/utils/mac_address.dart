// lib/core/utils/mac_address.dart
// MAC address parsing for Wake‑on‑LAN.

/// MAC address helpers.
abstract final class MacAddress {
  static final _hex12 = RegExp(r'^[0-9A-Fa-f]{12}$');

  /// Returns the MAC as `AA:BB:CC:DD:EE:FF`, or null when [input] is not a
  /// valid MAC. Accepts `:`/`-`/`.` separators or 12 plain hex digits.
  static String? normalize(String? input) {
    if (input == null) return null;
    final hex = input.trim().replaceAll(RegExp(r'[:\-.\s]'), '');
    if (!_hex12.hasMatch(hex)) return null;
    final upper = hex.toUpperCase();
    // All-zero or broadcast addresses are not real NICs.
    if (upper == '000000000000' || upper == 'FFFFFFFFFFFF') return null;
    return [for (var i = 0; i < 12; i += 2) upper.substring(i, i + 2)]
        .join(':');
  }

  /// The 6 bytes of a MAC. Throws [FormatException] when invalid.
  static List<int> bytes(String input) {
    final normalized = normalize(input);
    if (normalized == null) {
      throw FormatException('Invalid MAC address', input);
    }
    return [
      for (final part in normalized.split(':')) int.parse(part, radix: 16),
    ];
  }
}
