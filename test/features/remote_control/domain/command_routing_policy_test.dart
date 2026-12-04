// test/features/remote_control/domain/command_routing_policy_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/domain/entities/channel_kind.dart';
import 'package:lg_remote/features/remote_control/domain/entities/control_mode.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/services/command_routing_policy.dart';

void main() {
  group('CommandRoutingPolicy', () {
    late CommandRoutingPolicy policy;

    setUp(() {
      policy = const CommandRoutingPolicy();
    });

    group('ControlMode.auto', () {
      test('both channels up, volumeUp prefers Wi‑Fi then IR', () {
        final result = policy.orderFor(
          const RemoteKey.volumeUp(),
          ControlMode.auto,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.wifi, ChannelKind.ir]));
      });

      test('only IR up, volumeUp uses IR', () {
        final result = policy.orderFor(
          const RemoteKey.volumeUp(),
          ControlMode.auto,
          irUp: true,
          wifiUp: false,
        );
        expect(result, equals([ChannelKind.ir]));
      });

      test('only Wi‑Fi up, volumeUp uses Wi‑Fi', () {
        final result = policy.orderFor(
          const RemoteKey.volumeUp(),
          ControlMode.auto,
          irUp: false,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.wifi]));
      });

      test('YouTube is Wi‑Fi only', () {
        final result = policy.orderFor(
          const RemoteKey.youtube(),
          ControlMode.auto,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.wifi]));
      });

      test('YouTube with IR only returns empty list', () {
        final result = policy.orderFor(
          const RemoteKey.youtube(),
          ControlMode.auto,
          irUp: true,
          wifiUp: false,
        );
        expect(result, isEmpty);
      });

      test('power with Wi‑Fi up uses powerOff via Wi‑Fi then IR', () {
        final result = policy.orderFor(
          const RemoteKey.power(),
          ControlMode.auto,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.wifi, ChannelKind.ir]));
      });

      test('power with Wi‑Fi down uses powerOn via IR', () {
        final result = policy.orderFor(
          const RemoteKey.power(),
          ControlMode.auto,
          irUp: true,
          wifiUp: false,
        );
        expect(result, equals([ChannelKind.ir]));
      });

      test('powerOff with Wi‑Fi up uses Wi‑Fi then IR', () {
        final result = policy.orderFor(
          const RemoteKey.powerOff(),
          ControlMode.auto,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.wifi, ChannelKind.ir]));
      });

      test('powerOn with Wi‑Fi up uses IR', () {
        final result = policy.orderFor(
          const RemoteKey.powerOn(),
          ControlMode.auto,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.ir]));
      });
    });

    group('ControlMode.irOnly', () {
      test('never includes Wi‑Fi even if up', () {
        final result = policy.orderFor(
          const RemoteKey.volumeUp(),
          ControlMode.irOnly,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.ir]));
      });

      test('returns empty if IR is down', () {
        final result = policy.orderFor(
          const RemoteKey.volumeUp(),
          ControlMode.irOnly,
          irUp: false,
          wifiUp: true,
        );
        expect(result, isEmpty);
      });

      test('power uses IR toggle code', () {
        final result = policy.orderFor(
          const RemoteKey.power(),
          ControlMode.irOnly,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.ir]));
      });
    });

    group('ControlMode.wifiOnly', () {
      test('never includes IR even if up', () {
        final result = policy.orderFor(
          const RemoteKey.volumeUp(),
          ControlMode.wifiOnly,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.wifi]));
      });

      test('returns empty if Wi‑Fi is down', () {
        final result = policy.orderFor(
          const RemoteKey.volumeUp(),
          ControlMode.wifiOnly,
          irUp: true,
          wifiUp: false,
        );
        expect(result, isEmpty);
      });

      test('YouTube works with Wi‑Fi only', () {
        final result = policy.orderFor(
          const RemoteKey.youtube(),
          ControlMode.wifiOnly,
          irUp: false,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.wifi]));
      });

      test('power uses Wi‑Fi powerOff', () {
        final result = policy.orderFor(
          const RemoteKey.power(),
          ControlMode.wifiOnly,
          irUp: true,
          wifiUp: true,
        );
        expect(result, equals([ChannelKind.wifi]));
      });
    });

    group('disabled keys', () {
      test('key without IR support returns empty in irOnly mode', () {
        final result = policy.orderFor(
          const RemoteKey.youtube(),
          ControlMode.irOnly,
          irUp: true,
          wifiUp: false,
        );
        expect(result, isEmpty);
      });
    });
  });
}
