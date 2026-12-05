// lib/features/remote_control/presentation/providers/wifi_channel_provider.dart
// Providers for the Wi‑Fi channel that are initialized from the devices feature.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/pointer_socket_datasource.dart';
import '../../data/datasources/webos_socket_datasource.dart';
import '../../data/mappers/ssap_key_mapper.dart';
import '../../data/repositories/webos_remote_channel.dart';
import '../../domain/repositories/remote_channel.dart';

/// Notifier for the selected TV IP address.
class SelectedTvIpNotifier extends Notifier<String?> {
  @override
  String? build() => null;
}

/// Provider for the selected TV IP address.
/// Updated by the devices feature when a TV is selected.
final selectedTvIpProvider = NotifierProvider<SelectedTvIpNotifier, String?>(
  SelectedTvIpNotifier.new,
);

/// Notifier for the selected TV client key.
class SelectedTvClientKeyNotifier extends Notifier<String?> {
  @override
  String? build() => null;
}

/// Provider for the selected TV client key.
/// Updated by the devices feature when a TV is selected.
final selectedTvClientKeyProvider =
    NotifierProvider<SelectedTvClientKeyNotifier, String?>(
      SelectedTvClientKeyNotifier.new,
    );

/// Provider for the Wi‑Fi channel (real WebOS implementation).
final wifiChannelProvider = Provider<RemoteChannel?>((ref) {
  final ip = ref.watch(selectedTvIpProvider);
  final clientKey = ref.watch(selectedTvClientKeyProvider);

  if (ip == null) return null;

  final socketDataSource = WebOsSocketDataSource(
    tvIp: ip,
    clientKey: clientKey,
  );

  final pointerDataSource = PointerSocketDataSource(
    webOsSocketDataSource: socketDataSource,
  );

  const keyMapper = SsapKeyMapper();

  return WebOsRemoteChannel(
    socketDataSource: socketDataSource,
    pointerDataSource: pointerDataSource,
    keyMapper: keyMapper,
    initialClientKey: clientKey,
  );
});
