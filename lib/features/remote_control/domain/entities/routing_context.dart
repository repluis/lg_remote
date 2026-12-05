// lib/features/remote_control/domain/entities/routing_context.dart
// Everything the routing policy needs to know about the current situation.

import 'package:equatable/equatable.dart';

import 'control_mode.dart';

/// Snapshot of the control mode and channel availability (PLAN.md §10).
class RoutingContext extends Equatable {
  const RoutingContext({
    required this.mode,
    required this.irUp,
    required this.wifiUp,
    this.canWake = false,
    this.irPowerOnWorks = true,
    this.irPowerOffWorks = true,
  });

  /// Control mode chosen by the user.
  final ControlMode mode;

  /// The phone has a working IR emitter.
  final bool irUp;

  /// The Wi‑Fi channel is connected and registered with the TV.
  final bool wifiUp;

  /// A MAC address is known, so Wake‑on‑LAN can be sent.
  final bool canWake;

  /// Discrete IR `powerOn` (0xC4) was not marked as broken in diagnostics.
  final bool irPowerOnWorks;

  /// Discrete IR `powerOff` (0xC5) was not marked as broken in diagnostics.
  final bool irPowerOffWorks;

  @override
  List<Object?> get props => [
    mode,
    irUp,
    wifiUp,
    canWake,
    irPowerOnWorks,
    irPowerOffWorks,
  ];
}

/// Why a key cannot be sent right now (shown on disabled buttons).
enum DisabledReason {
  /// The key only exists over Wi‑Fi, or Wi‑Fi only mode is on.
  requiresWifi,

  /// IR only mode is on and the phone has no working IR.
  requiresIr,

  /// Neither channel is available.
  requiresWifiOrIr,

  /// Turning the TV on needs IR or a MAC address for Wake‑on‑LAN.
  requiresIrOrMac,

  /// Turning the TV on over the network needs its MAC address.
  requiresMac,
}

/// What a power key press is expected to do.
enum PowerIntent { on, off, toggle }
