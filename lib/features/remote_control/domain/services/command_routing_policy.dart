// lib/features/remote_control/domain/services/command_routing_policy.dart
// Routing rules of the hybrid mode (PLAN.md §10).

import '../entities/channel_kind.dart';
import '../entities/control_mode.dart';
import '../entities/remote_key.dart';
import '../entities/route_step.dart';
import '../entities/routing_context.dart';

/// Decides which channels (and which exact key) to try for a key press.
class CommandRoutingPolicy {
  const CommandRoutingPolicy();

  /// Ordered attempts for [key]. Empty when the key cannot be sent now.
  ///
  /// At most two steps: the preferred one and a single fallback.
  List<RouteStep> routeFor(RemoteKey key, RoutingContext context) {
    if (key.isPowerKey) return _routeForPower(key, context);

    final candidates = switch (context.mode) {
      ControlMode.irOnly => [ChannelKind.ir],
      ControlMode.wifiOnly => [ChannelKind.wifi],
      ControlMode.auto => [key.preferredChannel, _other(key.preferredChannel)],
    };
    return [
      for (final channel in candidates)
        if (_canUse(channel, key, context)) ChannelStep(channel, key),
    ];
  }

  /// What a power key will do, or null when [key] is not a power key.
  PowerIntent? powerIntent(RemoteKey key, RoutingContext context) {
    if (!key.isPowerKey) return null;
    if (key == const RemoteKey.powerOn()) return PowerIntent.on;
    if (key == const RemoteKey.powerOff()) return PowerIntent.off;
    if (context.mode == ControlMode.irOnly) return PowerIntent.toggle;
    // A registered Wi‑Fi connection means the TV is on.
    return context.wifiUp ? PowerIntent.off : PowerIntent.on;
  }

  /// Reason shown on a disabled button, or null when the key can be sent.
  DisabledReason? disabledReason(RemoteKey key, RoutingContext context) {
    if (routeFor(key, context).isNotEmpty) return null;

    if (key.isPowerKey) {
      return switch (context.mode) {
        ControlMode.irOnly => DisabledReason.requiresIr,
        ControlMode.wifiOnly =>
          powerIntent(key, context) == PowerIntent.on
              ? DisabledReason.requiresMac
              : DisabledReason.requiresWifi,
        ControlMode.auto =>
          powerIntent(key, context) == PowerIntent.on
              ? DisabledReason.requiresIrOrMac
              : DisabledReason.requiresWifiOrIr,
      };
    }

    if (!key.hasIrSupport) return DisabledReason.requiresWifi;
    return switch (context.mode) {
      ControlMode.irOnly => DisabledReason.requiresIr,
      ControlMode.wifiOnly => DisabledReason.requiresWifi,
      ControlMode.auto => DisabledReason.requiresWifiOrIr,
    };
  }

  /// Power rules of §10:
  /// - IR only: the pressed key over IR (`power` = 0x08 toggle).
  /// - TV on (Wi‑Fi up): `powerOff` over Wi‑Fi, then IR `powerOff`
  ///   (or the 0x08 toggle when 0xC5 was marked as broken).
  /// - TV off (Wi‑Fi down): IR `powerOn` (or 0x08), then Wake‑on‑LAN.
  List<RouteStep> _routeForPower(RemoteKey key, RoutingContext context) {
    final ir = context.irUp && context.mode != ControlMode.wifiOnly;
    final wifi = context.wifiUp && context.mode != ControlMode.irOnly;

    switch (powerIntent(key, context)!) {
      case PowerIntent.toggle:
        return [if (ir) ChannelStep(ChannelKind.ir, key)];
      case PowerIntent.off:
        if (context.mode == ControlMode.irOnly) {
          return [if (ir) ChannelStep(ChannelKind.ir, key)];
        }
        return [
          if (wifi) const ChannelStep(ChannelKind.wifi, RemoteKey.powerOff()),
          if (ir)
            ChannelStep(
              ChannelKind.ir,
              context.irPowerOffWorks
                  ? const RemoteKey.powerOff()
                  : const RemoteKey.power(),
            ),
        ];
      case PowerIntent.on:
        return [
          if (ir)
            ChannelStep(
              ChannelKind.ir,
              context.irPowerOnWorks
                  ? const RemoteKey.powerOn()
                  : const RemoteKey.power(),
            ),
          if (context.canWake && context.mode != ControlMode.irOnly)
            const WakeOnLanStep(),
        ];
    }
  }

  bool _canUse(ChannelKind channel, RemoteKey key, RoutingContext context) {
    return switch (channel) {
      ChannelKind.ir => context.irUp && key.hasIrSupport,
      ChannelKind.wifi => context.wifiUp && key.hasWifiSupport,
    };
  }

  ChannelKind _other(ChannelKind channel) =>
      channel == ChannelKind.ir ? ChannelKind.wifi : ChannelKind.ir;
}

/// Extension on RemoteKey for command routing policy helpers.
extension RemoteKeyRoutingExt on RemoteKey {
  /// Whether this key is a power-related key.
  bool get isPowerKey =>
      this == const RemoteKey.power() ||
      this == const RemoteKey.powerOn() ||
      this == const RemoteKey.powerOff();
}
