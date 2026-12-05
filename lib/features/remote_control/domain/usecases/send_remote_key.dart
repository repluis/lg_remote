// lib/features/remote_control/domain/usecases/send_remote_key.dart
import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/result/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../../core/utils/logger.dart';
import '../entities/remote_key.dart';
import '../entities/route_step.dart';
import '../entities/routing_context.dart';
import '../repositories/remote_channel.dart';
import '../repositories/wake_on_lan_repository.dart';
import '../services/command_routing_policy.dart';

/// Parameters for [SendRemoteKey] use case.
class SendRemoteKeyParams {
  const SendRemoteKeyParams({required this.key, required this.context});

  final RemoteKey key;
  final RoutingContext context;
}

/// Result of sending a remote key.
class SendRemoteKeyResult {
  const SendRemoteKeyResult({
    required this.step,
    this.usedFallback = false,
    this.powerIntent,
  });

  /// The step that succeeded.
  final RouteStep step;

  /// True when the preferred step failed and the fallback was used.
  final bool usedFallback;

  /// What a power key press did (null for other keys).
  final PowerIntent? powerIntent;

  /// Channel used, or null when Wake‑on‑LAN was used.
  ChannelKind? get channelUsed => switch (step) {
    ChannelStep(:final channel) => channel,
    WakeOnLanStep() => null,
  };
}

/// Sends a key following the routing plan of §10.
///
/// Tries the steps in order. On `Timeout`, `TvNotReachable` or
/// `IrNotSupported` it moves to the next step (a single fallback per press).
class SendRemoteKey
    implements UseCase<SendRemoteKeyResult, SendRemoteKeyParams> {
  SendRemoteKey({
    required this._channels,
    required this._policy,
    this._wakeOnLan,
  });

  final List<RemoteChannel> _channels;
  final CommandRoutingPolicy _policy;
  final WakeOnLanRepository? _wakeOnLan;

  @override
  Future<Result<SendRemoteKeyResult>> call(SendRemoteKeyParams params) async {
    final steps = _policy.routeFor(params.key, params.context);
    if (steps.isEmpty) {
      AppLogger.warning(
        'No channel available for key: ${params.key.label}',
        name: 'SendRemoteKey',
      );
      return const Left(Failure.noChannelAvailable());
    }

    Failure? lastFailure;
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      final result = await _run(step);

      switch (result) {
        case Right():
          AppLogger.info(
            'Key ${params.key.label} sent via $step',
            name: 'SendRemoteKey',
          );
          return Right(
            SendRemoteKeyResult(
              step: step,
              usedFallback: i > 0,
              powerIntent: _policy.powerIntent(params.key, params.context),
            ),
          );
        case Left(value: final failure):
          lastFailure = failure;
          final retry = switch (failure) {
            Timeout() || TvNotReachable() || IrNotSupported() => true,
            _ => false,
          };
          if (!retry) return Left(failure);
          AppLogger.warning(
            'Key ${params.key.label} failed via $step ($failure)',
            name: 'SendRemoteKey',
          );
      }
    }
    return Left(lastFailure!);
  }

  Future<Result<Unit>> _run(RouteStep step) async {
    switch (step) {
      case WakeOnLanStep():
        final wol = _wakeOnLan;
        if (wol == null) return const Left(Failure.noChannelAvailable());
        return wol.wake();
      case ChannelStep(:final channel, :final key):
        final remote = _channels.where((c) => c.kind == channel).firstOrNull;
        if (remote == null) {
          return Left(
            channel == ChannelKind.ir
                ? const Failure.irNotSupported()
                : const Failure.tvNotReachable(),
          );
        }
        if (!remote.supports(key)) {
          return Left(Failure.unsupportedKey(key.label, channel));
        }
        return remote.send(key);
    }
  }

  @override
  Future<Result<SendRemoteKeyResult>> callNoParams() {
    throw UnimplementedError('SendRemoteKey requires parameters');
  }
}
