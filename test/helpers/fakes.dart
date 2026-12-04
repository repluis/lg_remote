// test/helpers/fakes.dart
import 'dart:async';

import 'package:fpdart/fpdart.dart';

import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/core/result/result.dart';
import 'package:lg_remote/features/remote_control/domain/entities/channel_status.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/repositories/remote_channel.dart';

/// Fake implementation of [RemoteChannel] for testing.
/// Allows controlling behavior via constructor parameters.
class FakeRemoteChannel implements RemoteChannel {
  @override
  final ChannelKind kind;
  final bool up;
  final Set<RemoteKey> supportedKeys;
  final Failure? failureToThrow;
  final Duration? delay;

  FakeRemoteChannel({
    required this.kind,
    this.up = true,
    Set<RemoteKey>? supportedKeys,
    this.failureToThrow,
    this.delay,
  }) : supportedKeys =
           supportedKeys ??
           {
             const RemoteKey.power(),
             const RemoteKey.volumeUp(),
             const RemoteKey.volumeDown(),
             const RemoteKey.up(),
             const RemoteKey.down(),
             const RemoteKey.left(),
             const RemoteKey.right(),
             const RemoteKey.ok(),
             const RemoteKey.back(),
             const RemoteKey.home(),
             const RemoteKey.youtube(),
           };

  @override
  Stream<ChannelStatus> watchStatus() {
    return Stream.value(
      up
          ? const ChannelStatus.available()
          : const ChannelStatus.unavailable('Manually set down'),
    );
  }

  @override
  bool supports(RemoteKey key) => supportedKeys.contains(key);

  @override
  Future<Result<Unit>> send(RemoteKey key) async {
    if (delay != null) {
      await Future.delayed(delay!);
    }
    if (failureToThrow != null) {
      return Left(failureToThrow!);
    }
    if (!supports(key)) {
      return Left(Failure.unsupportedKey(key.label, kind));
    }
    return const Right(unit);
  }
}

/// Fake IR channel that logs the key sent.
class LoggingIrChannel implements RemoteChannel {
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
    // Log the key and channel for debugging
    // ignore: avoid_print
    print('[IR] Sending key: ${key.label}');
    return const Right(unit);
  }
}

/// Fake Wi‑Fi channel that logs the key sent.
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
    // Log the key and channel for debugging
    // ignore: avoid_print
    print('[Wi‑Fi] Sending key: ${key.label}');
    return const Right(unit);
  }
}
