// lib/features/remote_control/presentation/providers/remote_providers.dart
// Providers for the remote_control feature.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lg_remote/features/devices/domain/tv_device.dart';
import 'package:lg_remote/features/devices/presentation/providers/devices_providers.dart';

import '../../data/repositories/logging_remote_channel.dart';
import '../../data/repositories/webos_remote_channel.dart';
import '../../domain/entities/channel_status.dart';
import '../../domain/entities/control_mode.dart';
import '../../domain/entities/volume_state.dart';
import '../../domain/repositories/remote_channel.dart';
import '../../domain/services/command_routing_policy.dart';
import '../../domain/usecases/send_remote_key.dart';

import 'wifi_channel_provider.dart';

/// Provider for the command routing policy.
final commandRoutingPolicyProvider = Provider<CommandRoutingPolicy>((ref) {
  return const CommandRoutingPolicy();
});

/// Provider for the IR channel (logging implementation for Phase 0).
/// Will be replaced with real IR channel in Phase 2.
final irChannelProvider = Provider<RemoteChannel>((ref) {
  // TODO: Replace with real IR channel in Phase 2
  return const LoggingIrChannel();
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
  ControlMode build() => ControlMode.auto;

  void setMode(ControlMode mode) => state = mode;
}

/// Provider for the current control mode (stateful for UI).
final controlModeProvider = NotifierProvider<ControlModeNotifier, ControlMode>(
  ControlModeNotifier.new,
);

/// Notifier for IR availability.
class IrUpNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void setUp(bool up) => state = up;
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

/// Currently selected TV (subscribed once, not on every rebuild).
final selectedTvProvider = StreamProvider<TvDevice?>((ref) {
  return ref.watch(watchSelectedTvProvider).call();
});

/// Provider for the volume state stream from the Wi‑Fi channel.
final volumeStateProvider = StreamProvider<VolumeState>((ref) {
  final wifiChannel = ref.watch(wifiChannelProvider);
  if (wifiChannel is WebOsRemoteChannel) {
    return wifiChannel.volumeStream;
  }
  return const Stream<VolumeState>.empty();
});
