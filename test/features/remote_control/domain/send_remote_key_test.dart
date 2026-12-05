// test/features/remote_control/domain/send_remote_key_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/domain/entities/control_mode.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/entities/route_step.dart';
import 'package:lg_remote/features/remote_control/domain/entities/routing_context.dart';
import 'package:lg_remote/features/remote_control/domain/services/command_routing_policy.dart';
import 'package:lg_remote/features/remote_control/domain/usecases/send_remote_key.dart';

import '../../../helpers/fakes.dart';

const bothUp = RoutingContext(mode: ControlMode.auto, irUp: true, wifiUp: true);

void main() {
  const policy = CommandRoutingPolicy();
  late FakeRemoteChannel irChannel;
  late FakeRemoteChannel wifiChannel;

  SendRemoteKey build({FakeWakeOnLan? wol}) => SendRemoteKey(
    channels: [irChannel, wifiChannel],
    policy: policy,
    wakeOnLan: wol,
  );

  setUp(() {
    irChannel = FakeRemoteChannel(kind: ChannelKind.ir);
    wifiChannel = FakeRemoteChannel(kind: ChannelKind.wifi);
  });

  test('first channel succeeds', () async {
    final result = await build()(
      const SendRemoteKeyParams(key: RemoteKey.volumeUp(), context: bothUp),
    );
    final sent = result.getRight().toNullable()!;
    expect(sent.channelUsed, ChannelKind.wifi);
    expect(sent.usedFallback, isFalse);
    expect(irChannel.sent, isEmpty);
  });

  test('Wi‑Fi times out → IR fallback, channelUsed = ir', () async {
    wifiChannel = FakeRemoteChannel(
      kind: ChannelKind.wifi,
      failureToThrow: const Failure.timeout(ChannelKind.wifi),
    );
    final result = await build()(
      const SendRemoteKeyParams(key: RemoteKey.volumeUp(), context: bothUp),
    );
    final sent = result.getRight().toNullable()!;
    expect(sent.channelUsed, ChannelKind.ir);
    expect(sent.usedFallback, isTrue);
  });

  test('both fail → last failure', () async {
    irChannel = FakeRemoteChannel(
      kind: ChannelKind.ir,
      failureToThrow: const Failure.tvNotReachable(),
    );
    wifiChannel = FakeRemoteChannel(
      kind: ChannelKind.wifi,
      failureToThrow: const Failure.timeout(ChannelKind.wifi),
    );
    final result = await build()(
      const SendRemoteKeyParams(key: RemoteKey.volumeUp(), context: bothUp),
    );
    expect(result.getLeft().toNullable(), isA<TvNotReachable>());
  });

  test('empty route → NoChannelAvailable without calling channels', () async {
    final result = await build()(
      const SendRemoteKeyParams(
        key: RemoteKey.volumeUp(),
        context: RoutingContext(
          mode: ControlMode.auto,
          irUp: false,
          wifiUp: false,
        ),
      ),
    );
    expect(result.getLeft().toNullable(), isA<NoChannelAvailable>());
    expect(irChannel.sent, isEmpty);
    expect(wifiChannel.sent, isEmpty);
  });

  test('UnsupportedKey is not retried', () async {
    wifiChannel = FakeRemoteChannel(
      kind: ChannelKind.wifi,
      failureToThrow: const Failure.unsupportedKey('x', ChannelKind.wifi),
    );
    final result = await build()(
      const SendRemoteKeyParams(key: RemoteKey.volumeUp(), context: bothUp),
    );
    expect(result.getLeft().toNullable(), isA<UnsupportedKey>());
    expect(irChannel.sent, isEmpty);
  });

  test('power with Wi‑Fi up sends powerOff over Wi‑Fi', () async {
    final result = await build()(
      const SendRemoteKeyParams(key: RemoteKey.power(), context: bothUp),
    );
    expect(wifiChannel.sent, [const RemoteKey.powerOff()]);
    expect(result.getRight().toNullable()!.powerIntent, PowerIntent.off);
  });

  test('power with TV off sends IR powerOn and reports intent on', () async {
    final result = await build()(
      const SendRemoteKeyParams(
        key: RemoteKey.power(),
        context: RoutingContext(
          mode: ControlMode.auto,
          irUp: true,
          wifiUp: false,
        ),
      ),
    );
    expect(irChannel.sent, [const RemoteKey.powerOn()]);
    expect(result.getRight().toNullable()!.powerIntent, PowerIntent.on);
  });

  test('IR without emitter → falls back to Wake‑on‑LAN', () async {
    irChannel = FakeRemoteChannel(
      kind: ChannelKind.ir,
      failureToThrow: const Failure.irNotSupported(),
    );
    final wol = FakeWakeOnLan();
    final result = await build(wol: wol)(
      const SendRemoteKeyParams(
        key: RemoteKey.power(),
        context: RoutingContext(
          mode: ControlMode.auto,
          irUp: true,
          wifiUp: false,
          canWake: true,
        ),
      ),
    );
    final sent = result.getRight().toNullable()!;
    expect(sent.step, const WakeOnLanStep());
    expect(sent.channelUsed, isNull);
    expect(sent.usedFallback, isTrue);
    expect(wol.calls, 1);
  });

  test('WoL step without a repository → NoChannelAvailable', () async {
    final result = await build()(
      const SendRemoteKeyParams(
        key: RemoteKey.power(),
        context: RoutingContext(
          mode: ControlMode.auto,
          irUp: false,
          wifiUp: false,
          canWake: true,
        ),
      ),
    );
    expect(result.getLeft().toNullable(), isA<NoChannelAvailable>());
  });

  test('missing Wi‑Fi channel → falls back to IR', () async {
    final useCase = SendRemoteKey(channels: [irChannel], policy: policy);
    final result = await useCase(
      const SendRemoteKeyParams(key: RemoteKey.volumeUp(), context: bothUp),
    );
    expect(result.getRight().toNullable()!.channelUsed, ChannelKind.ir);
  });
}
