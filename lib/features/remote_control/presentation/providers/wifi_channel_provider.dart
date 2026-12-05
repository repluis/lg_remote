// lib/features/remote_control/presentation/providers/wifi_channel_provider.dart
// Wiring of the Wi‑Fi (webOS) channel for the selected TV.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../devices/domain/tv_device.dart';
import '../../../devices/presentation/providers/devices_providers.dart';
import '../../data/datasources/pointer_socket_datasource.dart';
import '../../data/datasources/webos_socket_datasource.dart';
import '../../data/mappers/ssap_key_mapper.dart';
import '../../data/repositories/webos_remote_channel.dart';
import '../../domain/repositories/remote_channel.dart';

/// Currently selected TV, or null when none is selected.
final selectedTvProvider = StreamProvider<TvDevice?>((ref) {
  return ref.watch(watchSelectedTvProvider).call();
});

/// Stored client key of the selected TV (null when not paired yet).
final selectedTvClientKeyProvider = FutureProvider<String?>((ref) async {
  final tv = await ref.watch(selectedTvProvider.future);
  if (tv == null) return null;
  final result = await ref
      .watch(secureStorageDataSourceProvider)
      .getClientKey(tv.id);
  return result.fold((_) => null, (key) => key);
});

/// Wi‑Fi channel for the selected TV. It connects and registers with the
/// stored client key as soon as it is created.
final wifiChannelProvider = Provider<RemoteChannel?>((ref) {
  final tv = ref.watch(selectedTvProvider).value;
  final clientKey = ref.watch(selectedTvClientKeyProvider).value;
  if (tv == null || clientKey == null) return null;

  final socketDataSource = WebOsSocketDataSource(
    tvIp: tv.ip,
    clientKey: clientKey,
  );
  final channel = WebOsRemoteChannel(
    socketDataSource: socketDataSource,
    pointerDataSource: PointerSocketDataSource(
      webOsSocketDataSource: socketDataSource,
    ),
    keyMapper: const SsapKeyMapper(),
    initialClientKey: clientKey,
  );
  ref.onDispose(channel.dispose);
  channel.connect();
  return channel;
});
