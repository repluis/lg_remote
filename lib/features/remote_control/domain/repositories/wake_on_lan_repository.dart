// lib/features/remote_control/domain/repositories/wake_on_lan_repository.dart
// Contract for turning the selected TV on over the network (PLAN.md §9.6).

import 'package:fpdart/fpdart.dart';

import '../../../../core/result/result.dart';

/// Sends Wake‑on‑LAN to one TV (its MAC and IP are bound at creation).
abstract interface class WakeOnLanRepository {
  /// Broadcasts the magic packet. Success only means it was sent.
  Future<Result<Unit>> wake();
}
