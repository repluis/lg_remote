// lib/core/error/failures.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Channel kind for routing decisions.
enum ChannelKind { ir, wifi }

/// Base class for all failures in the domain layer.
@freezed
sealed class Failure with _$Failure {
  const factory Failure.noChannelAvailable() = NoChannelAvailable;
  const factory Failure.irNotSupported() = IrNotSupported;
  const factory Failure.tvNotReachable() = TvNotReachable;
  const factory Failure.tvRejectedPairing() = TvRejectedPairing;
  const factory Failure.notPaired() = NotPaired;
  const factory Failure.timeout(ChannelKind channel) = Timeout;
  const factory Failure.unsupportedKey(String keyName, ChannelKind channel) =
      UnsupportedKey;
  const factory Failure.unexpected(String message) = Unexpected;
}
