// lib/features/remote_control/presentation/providers/remote_providers.dart
// Providers for the remote_control feature.

export 'wifi_channel_provider.dart' show selectedTvProvider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/channels.dart';
import '../../../../core/utils/mac_address.dart';
import '../../../devices/presentation/providers/devices_providers.dart'
    show tvDeviceRepositoryProvider;
import '../../data/datasources/ir_platform_datasource.dart';
import '../../data/datasources/wol_datasource.dart';
import '../../data/repositories/wake_on_lan_repository_impl.dart';
import '../../domain/entities/routing_context.dart';
import '../../domain/repositories/wake_on_lan_repository.dart';
import '../../data/encoders/lg_ir_code_table.dart';
import '../../data/encoders/nec_encoder.dart';
import '../../data/repositories/ir_remote_channel.dart';
import '../../data/repositories/webos_remote_channel.dart';
import '../../domain/entities/channel_status.dart';
import '../../../settings/presentation/settings_providers.dart';
import '../../domain/entities/control_mode.dart';
import '../../domain/entities/remote_key.dart';
import '../../domain/entities/volume_state.dart';
import '../../domain/repositories/remote_channel.dart';
import '../../domain/services/command_routing_policy.dart';
import '../../domain/usecases/send_remote_key.dart';

import 'wifi_channel_provider.dart';

/// Provider for the command routing policy.
final commandRoutingPolicyProvider = Provider<CommandRoutingPolicy>((ref) {
  return const CommandRoutingPolicy();
});

/// Native IR bridge (`lg_remote/ir` MethodChannel).
final irPlatformDataSourceProvider = Provider<IrPlatformDataSource>((ref) {
  return IrPlatformDataSource(irMethodChannel);
});

/// LG IR code table with the overrides saved from the diagnostics screen.
final irCodeTableProvider = Provider<LgIrCodeTable>((ref) {
  final saved = ref.watch(irOverridesProvider);
  final overrides = <RemoteKey, int>{
    for (final key in LgIrCodeTable.defaults.keys)
      if (saved[irKeyId(key)] != null) key: saved[irKeyId(key)]!,
  };
  return LgIrCodeTable(overrides: overrides);
});

/// Stable id used to persist per-key IR settings.
String irKeyId(RemoteKey key) => key.toString();

/// Real IR channel: LG code table + NEC encoder + Android ConsumerIrManager.
final irChannelProvider = Provider<RemoteChannel>((ref) {
  return IrRemoteChannel(
    ref.watch(irPlatformDataSourceProvider),
    ref.watch(irCodeTableProvider),
    NecEncoder(),
  );
});

/// Live status of the IR channel (unavailable on phones without an emitter).
final irStatusProvider = StreamProvider<ChannelStatus>((ref) {
  return ref.watch(irChannelProvider).watchStatus();
});

/// Provider for all available channels.
final remoteChannelsProvider = Provider<List<RemoteChannel>>((ref) {
  final channels = <RemoteChannel>[ref.watch(irChannelProvider)];

  final wifiChannel = ref.watch(wifiChannelProvider);
  if (wifiChannel != null) {
    channels.add(wifiChannel);
  }

  return channels;
});

/// Wake‑on‑LAN UDP sender.
final wolDataSourceProvider = Provider<WolDataSource>(
  (ref) => const WolDataSource(),
);

/// Wake‑on‑LAN for the selected TV, or null when its MAC is unknown.
final wakeOnLanProvider = Provider<WakeOnLanRepository?>((ref) {
  final tv = ref.watch(selectedTvProvider).value;
  final mac = MacAddress.normalize(tv?.mac);
  if (tv == null || mac == null) return null;
  return WakeOnLanRepositoryImpl(
    ref.watch(wolDataSourceProvider),
    mac: mac,
    tvIp: tv.ip,
  );
});

/// Everything the routing policy needs, derived from live state.
final routingContextProvider = Provider<RoutingContext>((ref) {
  final irResults = ref.watch(irTestResultsProvider);
  return RoutingContext(
    mode: ref.watch(controlModeProvider),
    irUp: ref.watch(irUpProvider),
    wifiUp: ref.watch(wifiUpProvider),
    canWake: ref.watch(wakeOnLanProvider) != null,
    irPowerOnWorks: irResults[irKeyId(const RemoteKey.powerOn())] != false,
    irPowerOffWorks: irResults[irKeyId(const RemoteKey.powerOff())] != false,
  );
});

/// Provider for the SendRemoteKey use case.
final sendRemoteKeyProvider = Provider<SendRemoteKey>((ref) {
  return SendRemoteKey(
    channels: ref.watch(remoteChannelsProvider),
    policy: ref.watch(commandRoutingPolicyProvider),
    wakeOnLan: ref.watch(wakeOnLanProvider),
  );
});

/// Saves the MAC reported by the TV the first time Wi‑Fi connects, so
/// Wake‑on‑LAN works later without typing it (PLAN.md §9.6).
final tvMacAutoFillProvider = Provider<void>((ref) {
  ref.listen(wifiStatusProvider, (_, next) async {
    if (next.value is! ChannelStatusAvailable) return;
    final tv = ref.read(selectedTvProvider).value;
    if (tv == null || MacAddress.normalize(tv.mac) != null) return;
    final channel = ref.read(wifiChannelProvider);
    if (channel is! WebOsRemoteChannel) return;
    final mac = await channel.fetchMacAddress();
    if (mac == null) return;
    await ref.read(tvDeviceRepositoryProvider).updateTv(tv.copyWith(mac: mac));
  });
});

/// Retries the Wi‑Fi connection for a while after turning the TV on.
Future<void> reconnectWifiAfterPowerOn(WidgetRef ref) async {
  final channel = ref.read(wifiChannelProvider);
  if (channel is WebOsRemoteChannel) await channel.reconnect();
}

/// Whether the "sent through the fallback channel" notice was already shown
/// in this session (PLAN.md §10: only the first time).
class FallbackNoticeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  /// Marks the notice as shown.
  void markShown() => state = true;
}

/// Provider for [FallbackNoticeNotifier].
final fallbackNoticeShownProvider =
    NotifierProvider<FallbackNoticeNotifier, bool>(FallbackNoticeNotifier.new);

/// Notifier for the current control mode.
class ControlModeNotifier extends Notifier<ControlMode> {
  @override
  ControlMode build() =>
      ref.watch(settingsRepositoryProvider).loadControlMode();

  /// Changes and persists the control mode.
  void setMode(ControlMode mode) {
    state = mode;
    ref.read(settingsRepositoryProvider).saveControlMode(mode);
  }
}

/// Provider for the current control mode (stateful for UI).
final controlModeProvider = NotifierProvider<ControlModeNotifier, ControlMode>(
  ControlModeNotifier.new,
);

/// IR availability derived from the real channel status.
class IrUpNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(irStatusProvider).value is ChannelStatusAvailable;
}

/// Provider for IR availability (simulated with a switch in Phase 0).
final irUpProvider = NotifierProvider<IrUpNotifier, bool>(IrUpNotifier.new);

/// Notifier for Wi‑Fi availability.
/// Live status of the Wi‑Fi channel (unavailable when no TV is selected).
final wifiStatusProvider = StreamProvider<ChannelStatus>((ref) {
  final wifiChannel = ref.watch(wifiChannelProvider);
  if (wifiChannel == null) {
    return Stream.value(const ChannelStatus.unavailable('No TV selected'));
  }
  return wifiChannel.watchStatus();
});

/// Wi‑Fi availability derived from the real channel status.
class WifiUpNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(wifiStatusProvider).value is ChannelStatusAvailable;
}

/// Provider for Wi‑Fi availability (driven by the real channel status).
final wifiUpProvider = NotifierProvider<WifiUpNotifier, bool>(
  WifiUpNotifier.new,
);

/// Provider for the volume state stream from the Wi‑Fi channel.
final volumeStateProvider = StreamProvider<VolumeState>((ref) {
  final wifiChannel = ref.watch(wifiChannelProvider);
  if (wifiChannel is WebOsRemoteChannel) {
    return wifiChannel.volumeStream;
  }
  return const Stream<VolumeState>.empty();
});
