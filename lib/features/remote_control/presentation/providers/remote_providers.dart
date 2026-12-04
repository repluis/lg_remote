// lib/features/remote_control/presentation/providers/remote_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/logging_remote_channel.dart';
import '../../domain/entities/control_mode.dart';
import '../../domain/repositories/remote_channel.dart';
import '../../domain/services/command_routing_policy.dart';
import '../../domain/usecases/send_remote_key.dart';

/// Provider for the command routing policy.
final commandRoutingPolicyProvider = Provider<CommandRoutingPolicy>((ref) {
  return const CommandRoutingPolicy();
});

/// Provider for the IR channel (logging implementation for Phase 0).
final irChannelProvider = Provider<RemoteChannel>((ref) {
  return LoggingIrChannel();
});

/// Provider for the Wi‑Fi channel (logging implementation for Phase 0).
final wifiChannelProvider = Provider<RemoteChannel>((ref) {
  return LoggingWifiChannel();
});

/// Provider for all available channels.
final remoteChannelsProvider = Provider<List<RemoteChannel>>((ref) {
  return [ref.watch(irChannelProvider), ref.watch(wifiChannelProvider)];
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
class WifiUpNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void setUp(bool up) => state = up;
}

/// Provider for Wi‑Fi availability (simulated with a switch in Phase 0).
final wifiUpProvider = NotifierProvider<WifiUpNotifier, bool>(
  WifiUpNotifier.new,
);
