// lib/features/remote_control/domain/usecases/send_remote_key.dart
import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/result/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../../core/utils/logger.dart';
import '../entities/control_mode.dart';
import '../entities/remote_key.dart';
import '../repositories/remote_channel.dart';
import '../services/command_routing_policy.dart';

/// Parameters for [SendRemoteKey] use case.
class SendRemoteKeyParams {
  final RemoteKey key;
  final ControlMode mode;
  final bool irUp;
  final bool wifiUp;

  const SendRemoteKeyParams({
    required this.key,
    required this.mode,
    required this.irUp,
    required this.wifiUp,
  });
}

/// Result of sending a remote key, including which channel was used.
class SendRemoteKeyResult {
  final ChannelKind channelUsed;

  const SendRemoteKeyResult({required this.channelUsed});
}

/// Use case for sending a remote key with fallback logic per §10.
/// Tries channels in order; on Timeout or TvNotReachable, tries the next channel.
/// Only one retry per press. Reports the channel used.
class SendRemoteKey
    implements UseCase<SendRemoteKeyResult, SendRemoteKeyParams> {
  final List<RemoteChannel> _channels;
  final CommandRoutingPolicy _policy;

  SendRemoteKey({required this._channels, required this._policy});

  @override
  Future<Result<SendRemoteKeyResult>> call(SendRemoteKeyParams params) async {
    final channelsToTry = _policy.orderFor(
      params.key,
      params.mode,
      irUp: params.irUp,
      wifiUp: params.wifiUp,
    );

    if (channelsToTry.isEmpty) {
      AppLogger.warning(
        'No channel available for key: ${params.key.label}',
        name: 'SendRemoteKey',
      );
      return const Left(Failure.noChannelAvailable());
    }

    Failure? lastFailure;
    for (int i = 0; i < channelsToTry.length; i++) {
      final channelKind = channelsToTry[i];
      final channel = _channels.firstWhere(
        (c) => c.kind == channelKind,
        orElse: () => throw StateError('Channel $channelKind not found'),
      );

      // Check if channel supports the key (should already be filtered by policy)
      if (!channel.supports(params.key)) {
        lastFailure = Failure.unsupportedKey(params.key.label, channelKind);
        continue;
      }

      final result = await channel.send(params.key);

      switch (result) {
        case Right():
          AppLogger.info(
            'Key ${params.key.label} sent successfully via ${channelKind.name}',
            name: 'SendRemoteKey',
          );
          return Right(SendRemoteKeyResult(channelUsed: channelKind));
        case Left(value: final failure):
          lastFailure = failure;
          // Only retry on Timeout or TvNotReachable
          final shouldRetry = switch (failure) {
            Timeout(channel: final ch) => ch == channelKind,
            TvNotReachable() => true,
            _ => false,
          };

          if (shouldRetry && i < channelsToTry.length - 1) {
            AppLogger.warning(
              'Key ${params.key.label} failed on ${channelKind.name} ($failure), trying next channel',
              name: 'SendRemoteKey',
            );
            continue;
          }
          // Don't retry for other failures or if this was the last channel
          return Left(lastFailure);
      }
    }

    // All channels failed
    AppLogger.error(
      'Key ${params.key.label} failed on all channels. Last error: $lastFailure',
      name: 'SendRemoteKey',
    );
    return Left(lastFailure ?? const Failure.unexpected('All channels failed'));
  }

  @override
  Future<Result<SendRemoteKeyResult>> callNoParams() {
    throw UnimplementedError('SendRemoteKey requires parameters');
  }
}
