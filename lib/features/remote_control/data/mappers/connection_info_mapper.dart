// lib/features/remote_control/data/mappers/connection_info_mapper.dart
// Extracts the TV MAC from `ssap://com.webos.service.connectionmanager/getinfo`.

import '../../../../core/utils/mac_address.dart';

/// SSAP URI that returns the TV network interfaces.
const connectionInfoUri = 'ssap://com.webos.service.connectionmanager/getinfo';

/// MAC of the interface the TV is using, normalized, or null.
///
/// Known payload: `{wiredInfo: {macAddress, state}, wifiInfo: {macAddress,
/// state}}`. The connected interface wins, then wired, then Wi‑Fi, then a
/// top-level `macAddress`.
String? macFromConnectionInfo(Map<String, dynamic> payload) {
  Map<String, dynamic>? info(String key) {
    final value = payload[key];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  final wired = info('wiredInfo');
  final wifi = info('wifiInfo');
  String? mac(Map<String, dynamic>? i) =>
      MacAddress.normalize(i?['macAddress'] as String?);
  bool connected(Map<String, dynamic>? i) => i?['state'] == 'connected';

  if (connected(wired) && mac(wired) != null) return mac(wired);
  if (connected(wifi) && mac(wifi) != null) return mac(wifi);
  return mac(wired) ??
      mac(wifi) ??
      MacAddress.normalize(payload['macAddress'] as String?);
}
