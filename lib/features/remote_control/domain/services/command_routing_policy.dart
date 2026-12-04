// lib/features/remote_control/domain/services/command_routing_policy.dart
import '../entities/channel_kind.dart';
import '../entities/control_mode.dart';
import '../entities/remote_key.dart';

/// Policy for determining which channels to try for a given key and control mode.
/// Implements all routing rules from §10 of the specification.
class CommandRoutingPolicy {
  const CommandRoutingPolicy();

  /// Returns the ordered list of channels to try for the given key and mode.
  /// Returns an empty list if the key cannot be sent via any available channel.
  List<ChannelKind> orderFor(
    RemoteKey key,
    ControlMode mode, {
    required bool irUp,
    required bool wifiUp,
  }) {
    // Special handling for power keys
    if (key.isPowerKey) {
      return _orderForPower(key, mode, irUp: irUp, wifiUp: wifiUp);
    }

    // Regular keys
    switch (mode) {
      case ControlMode.irOnly:
        return _filterChannels(
          [ChannelKind.ir],
          key,
          irUp: irUp,
          wifiUp: wifiUp,
        );
      case ControlMode.wifiOnly:
        return _filterChannels(
          [ChannelKind.wifi],
          key,
          irUp: irUp,
          wifiUp: wifiUp,
        );
      case ControlMode.auto:
        // Order by preferred channel first, then fallback
        final preferred = key.preferredChannel;
        final fallback = preferred == ChannelKind.ir
            ? ChannelKind.wifi
            : ChannelKind.ir;
        return _filterChannels(
          [preferred, fallback],
          key,
          irUp: irUp,
          wifiUp: wifiUp,
        );
    }
  }

  /// Special routing rules for power keys per §10.
  List<ChannelKind> _orderForPower(
    RemoteKey key,
    ControlMode mode, {
    required bool irUp,
    required bool wifiUp,
  }) {
    switch (mode) {
      case ControlMode.irOnly:
        // In irOnly mode, power sends the toggle code (0x08)
        return _filterChannels(
          [ChannelKind.ir],
          key,
          irUp: irUp,
          wifiUp: wifiUp,
        );

      case ControlMode.wifiOnly:
        // In wifiOnly mode, only Wi‑Fi power commands
        if (key == const RemoteKey.power() ||
            key == const RemoteKey.powerOff()) {
          return _filterChannels(
            [ChannelKind.wifi],
            key,
            irUp: irUp,
            wifiUp: wifiUp,
          );
        }
        // powerOn has no Wi‑Fi command (WoL is separate)
        return _filterChannels(
          [ChannelKind.wifi],
          key,
          irUp: irUp,
          wifiUp: wifiUp,
        );

      case ControlMode.auto:
        // If Wi‑Fi is connected (wifiUp), TV is ON → use powerOff via Wi‑Fi first
        // If Wi‑Fi is NOT connected, TV is OFF → use powerOn via IR first
        if (wifiUp) {
          // TV is on: prefer powerOff via Wi‑Fi, fallback to powerOff via IR, then power toggle via IR
          if (key == const RemoteKey.power() ||
              key == const RemoteKey.powerOff()) {
            return _filterChannels(
              [ChannelKind.wifi, ChannelKind.ir],
              key,
              irUp: irUp,
              wifiUp: wifiUp,
            );
          }
          // powerOn internal key: prefer IR (0xC4), fallback WoL (handled elsewhere)
          return _filterChannels(
            [ChannelKind.ir],
            key,
            irUp: irUp,
            wifiUp: wifiUp,
          );
        } else {
          // TV is off: prefer powerOn via IR (0xC4), fallback WoL
          if (key == const RemoteKey.power() ||
              key == const RemoteKey.powerOn()) {
            return _filterChannels(
              [ChannelKind.ir],
              key,
              irUp: irUp,
              wifiUp: wifiUp,
            );
          }
          // powerOff internal key: no Wi‑Fi, try IR (0xC5)
          return _filterChannels(
            [ChannelKind.ir],
            key,
            irUp: irUp,
            wifiUp: wifiUp,
          );
        }
    }
  }

  /// Filters a list of channels by availability and key support.
  List<ChannelKind> _filterChannels(
    List<ChannelKind> channels,
    RemoteKey key, {
    required bool irUp,
    required bool wifiUp,
  }) {
    return channels.where((channel) {
      final isUp = channel == ChannelKind.ir ? irUp : wifiUp;
      if (!isUp) return false;

      // Check if the channel supports this key
      final supportsKey = switch (channel) {
        ChannelKind.ir => key.hasIrSupport,
        ChannelKind.wifi => key.hasWifiSupport,
      };
      return supportsKey;
    }).toList();
  }
}

/// Extension on RemoteKey for command routing policy helpers.
extension RemoteKeyRoutingExt on RemoteKey {
  /// Whether this key is a power-related key.
  bool get isPowerKey =>
      this == const RemoteKey.power() ||
      this == const RemoteKey.powerOn() ||
      this == const RemoteKey.powerOff();
}
