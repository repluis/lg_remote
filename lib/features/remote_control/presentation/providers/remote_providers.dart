// lib/features/remote_control/presentation/providers/remote_providers.dart
// Providers for the remote_control feature.

export 'wifi_channel_provider.dart' show selectedTvProvider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/channels.dart';
import '../../data/datasources/ir_platform_datasource.dart';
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

/// Provider for the SendRemoteKey use case.
final sendRemoteKeyProvider = Provider<SendRemoteKey>((ref) {
  return SendRemoteKey(
    channels: ref.watch(remoteChannelsProvider),
    policy: ref.watch(commandRoutingPolicyProvider),
  );
});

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
