// lib/features/remote_control/data/repositories/logging_remote_channel.dart
import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/result/result.dart';
import '../../../../../core/utils/logger.dart';
import '../../domain/entities/channel_kind.dart';
import '../../domain/entities/channel_status.dart' show ChannelStatus;
import '../../domain/entities/remote_key.dart';
import '../../domain/repositories/remote_channel.dart';

/// IR channel implementation that just logs the key sent.
/// Used in Phase 0 for the provisional UI.
class LoggingIrChannel implements RemoteChannel {
  const LoggingIrChannel();
  @override
  final ChannelKind kind = ChannelKind.ir;

  @override
  Stream<ChannelStatus> watchStatus() {
    return const Stream<ChannelStatus>.empty();
  }

  @override
  bool supports(RemoteKey key) => key.hasIrSupport;

  @override
  Future<Result<Unit>> send(RemoteKey key) async {
    AppLogger.info(
      'IR channel sending key: ${key.label}',
      name: 'LoggingIrChannel',
    );
    return const Right(unit);
  }
}

/// Wi‑Fi channel implementation that just logs the key sent.
/// Used in Phase 0 for the provisional UI.
class LoggingWifiChannel implements RemoteChannel {
  @override
  final ChannelKind kind = ChannelKind.wifi;

  @override
  Stream<ChannelStatus> watchStatus() {
    return const Stream<ChannelStatus>.empty();
  }

  @override
  bool supports(RemoteKey key) => key.hasWifiSupport;

  @override
  Future<Result<Unit>> send(RemoteKey key) async {
    AppLogger.info(
      'Wi‑Fi channel sending key: ${key.label}',
      name: 'LoggingWifiChannel',
    );
    return const Right(unit);
  }
}
