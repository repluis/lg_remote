// lib/features/remote_control/domain/entities/route_step.dart
// One attempt in the routing plan of a key press (PLAN.md §10).

import 'package:equatable/equatable.dart';

import 'channel_kind.dart';
import 'remote_key.dart';

/// A single attempt to deliver a key press to the TV.
sealed class RouteStep extends Equatable {
  const RouteStep();
}

/// Send [key] through the [channel]. The key may differ from the pressed one
/// (e.g. `power` is sent as `powerOff` over Wi‑Fi).
final class ChannelStep extends RouteStep {
  const ChannelStep(this.channel, this.key);

  final ChannelKind channel;
  final RemoteKey key;

  @override
  List<Object?> get props => [channel, key];

  @override
  String toString() => 'ChannelStep(${channel.name}, ${key.label})';
}

/// Send a Wake‑on‑LAN magic packet to the selected TV.
final class WakeOnLanStep extends RouteStep {
  const WakeOnLanStep();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => 'WakeOnLanStep()';
}
