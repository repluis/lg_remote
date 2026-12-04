// lib/features/remote_control/domain/repositories/remote_channel.dart
import 'dart:async';

import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/result/result.dart';
import '../entities/channel_kind.dart';
import '../entities/channel_status.dart';
import '../entities/remote_key.dart';

/// Abstract interface for a remote control channel (IR or Wi‑Fi).
/// Implementations handle the actual transmission of keys.
abstract interface class RemoteChannel {
  /// The kind of this channel.
  ChannelKind get kind;

  /// Stream of channel status changes.
  Stream<ChannelStatus> watchStatus();

  /// Whether this channel supports the given key.
  bool supports(RemoteKey key);

  /// Sends a remote key through this channel.
  /// Returns success (Unit) or a Failure.
  Future<Result<Unit>> send(RemoteKey key);
}
