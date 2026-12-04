// test/features/remote_control/domain/send_remote_key_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/domain/entities/control_mode.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/services/command_routing_policy.dart';
import 'package:lg_remote/features/remote_control/domain/usecases/send_remote_key.dart';

import '../../../helpers/fakes.dart';

void main() {
  group('SendRemoteKey', () {
    late CommandRoutingPolicy policy;
    late FakeRemoteChannel irChannel;
    late FakeRemoteChannel wifiChannel;
    late SendRemoteKey useCase;

    setUp(() {
      policy = const CommandRoutingPolicy();
      irChannel = FakeRemoteChannel(kind: ChannelKind.ir, up: true);
      wifiChannel = FakeRemoteChannel(kind: ChannelKind.wifi, up: true);
      useCase = SendRemoteKey(
        channels: [irChannel, wifiChannel],
        policy: policy,
      );
    });

    test('first channel succeeds, returns success with channel used', () async {
      final result = await useCase(
        const SendRemoteKeyParams(
          key: RemoteKey.volumeUp(),
          mode: ControlMode.auto,
          irUp: true,
          wifiUp: true,
        ),
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (l) => fail('Expected success'),
        (r) => expect(r.channelUsed, equals(ChannelKind.wifi)),
      );
    });

    test('first channel times out, falls back to second channel', () async {
      // Wi‑Fi channel times out
      wifiChannel = FakeRemoteChannel(
        kind: ChannelKind.wifi,
        up: true,
        failureToThrow: const Failure.timeout(ChannelKind.wifi),
      );
      useCase = SendRemoteKey(
        channels: [irChannel, wifiChannel],
        policy: policy,
      );

      final result = await useCase(
        const SendRemoteKeyParams(
          key: RemoteKey.volumeUp(),
          mode: ControlMode.auto,
          irUp: true,
          wifiUp: true,
        ),
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (l) => fail('Expected success'),
        (r) => expect(r.channelUsed, equals(ChannelKind.ir)),
      );
    });

    test('both channels fail, returns last failure', () async {
      irChannel = FakeRemoteChannel(
        kind: ChannelKind.ir,
        up: true,
        failureToThrow: const Failure.tvNotReachable(),
      );
      wifiChannel = FakeRemoteChannel(
        kind: ChannelKind.wifi,
        up: true,
        failureToThrow: const Failure.timeout(ChannelKind.wifi),
      );
      useCase = SendRemoteKey(
        channels: [irChannel, wifiChannel],
        policy: policy,
      );

      final result = await useCase(
        const SendRemoteKeyParams(
          key: RemoteKey.volumeUp(),
          mode: ControlMode.auto,
          irUp: true,
          wifiUp: true,
        ),
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (l) => expect(l, isA<TvNotReachable>()),
        (r) => fail('Expected failure'),
      );
    });

    test(
      'empty channel list returns NoChannelAvailable without calling channels',
      () async {
        useCase = SendRemoteKey(channels: [], policy: policy);

        final result = await useCase(
          const SendRemoteKeyParams(
            key: RemoteKey.volumeUp(),
            mode: ControlMode.auto,
            irUp: false,
            wifiUp: false,
          ),
        );

        expect(result.isLeft(), isTrue);
        result.fold(
          (l) => expect(l, isA<NoChannelAvailable>()),
          (r) => fail('Expected failure'),
        );
      },
    );

    test(
      'key not supported by any channel returns NoChannelAvailable',
      () async {
        final result = await useCase(
          const SendRemoteKeyParams(
            key: RemoteKey.youtube(),
            mode: ControlMode.irOnly,
            irUp: true,
            wifiUp: false,
          ),
        );

        expect(result.isLeft(), isTrue);
        result.fold(
          (l) => expect(l, isA<NoChannelAvailable>()),
          (r) => fail('Expected failure'),
        );
      },
    );

    test('only retries on Timeout or TvNotReachable', () async {
      // UnsupportedKey should not trigger retry
      wifiChannel = FakeRemoteChannel(
        kind: ChannelKind.wifi,
        up: true,
        failureToThrow: const Failure.unsupportedKey(
          'volumeUp',
          ChannelKind.wifi,
        ),
      );
      useCase = SendRemoteKey(
        channels: [irChannel, wifiChannel],
        policy: policy,
      );

      final result = await useCase(
        const SendRemoteKeyParams(
          key: RemoteKey.volumeUp(),
          mode: ControlMode.auto,
          irUp: true,
          wifiUp: true,
        ),
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (l) => expect(l, isA<UnsupportedKey>()),
        (r) => fail('Expected failure'),
      );
    });
  });
}
