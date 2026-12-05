// test/features/remote_control/domain/command_routing_policy_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/domain/entities/control_mode.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/entities/route_step.dart';
import 'package:lg_remote/features/remote_control/domain/entities/routing_context.dart';
import 'package:lg_remote/features/remote_control/domain/services/command_routing_policy.dart';

const ir = ChannelKind.ir;
const wifi = ChannelKind.wifi;

RoutingContext ctx(
  ControlMode mode, {
  bool irUp = true,
  bool wifiUp = true,
  bool canWake = false,
  bool irPowerOnWorks = true,
  bool irPowerOffWorks = true,
}) => RoutingContext(
  mode: mode,
  irUp: irUp,
  wifiUp: wifiUp,
  canWake: canWake,
  irPowerOnWorks: irPowerOnWorks,
  irPowerOffWorks: irPowerOffWorks,
);

void main() {
  const policy = CommandRoutingPolicy();
  const volumeUp = RemoteKey.volumeUp();
  const youtube = RemoteKey.youtube();
  const power = RemoteKey.power();
  const powerOn = RemoteKey.powerOn();
  const powerOff = RemoteKey.powerOff();

  group('regular keys (§12.3)', () {
    test('auto, both up, volumeUp → [wifi, ir]', () {
      expect(policy.routeFor(volumeUp, ctx(ControlMode.auto)), const [
        ChannelStep(wifi, volumeUp),
        ChannelStep(ir, volumeUp),
      ]);
    });

    test('auto, only IR, volumeUp → [ir]', () {
      expect(
        policy.routeFor(volumeUp, ctx(ControlMode.auto, wifiUp: false)),
        const [ChannelStep(ir, volumeUp)],
      );
    });

    test('auto, only Wi‑Fi, youtube → [wifi]; only IR → []', () {
      expect(
        policy.routeFor(youtube, ctx(ControlMode.auto, irUp: false)),
        const [ChannelStep(wifi, youtube)],
      );
      expect(
        policy.routeFor(youtube, ctx(ControlMode.auto, wifiUp: false)),
        isEmpty,
      );
    });

    test('irOnly never includes Wi‑Fi', () {
      expect(policy.routeFor(volumeUp, ctx(ControlMode.irOnly)), const [
        ChannelStep(ir, volumeUp),
      ]);
      expect(
        policy.routeFor(volumeUp, ctx(ControlMode.irOnly, irUp: false)),
        isEmpty,
      );
    });

    test('wifiOnly never includes IR', () {
      expect(policy.routeFor(volumeUp, ctx(ControlMode.wifiOnly)), const [
        ChannelStep(wifi, volumeUp),
      ]);
      expect(
        policy.routeFor(volumeUp, ctx(ControlMode.wifiOnly, wifiUp: false)),
        isEmpty,
      );
    });
  });

  group('power rules (§10)', () {
    test('Wi‑Fi up → powerOff via Wi‑Fi, then IR powerOff (0xC5)', () {
      expect(policy.routeFor(power, ctx(ControlMode.auto)), const [
        ChannelStep(wifi, powerOff),
        ChannelStep(ir, powerOff),
      ]);
    });

    test('IR powerOff marked broken → IR toggle 0x08 as fallback', () {
      expect(
        policy.routeFor(power, ctx(ControlMode.auto, irPowerOffWorks: false)),
        const [ChannelStep(wifi, powerOff), ChannelStep(ir, power)],
      );
    });

    test('Wi‑Fi down → powerOn via IR, then Wake‑on‑LAN', () {
      expect(
        policy.routeFor(
          power,
          ctx(ControlMode.auto, wifiUp: false, canWake: true),
        ),
        const [ChannelStep(ir, powerOn), WakeOnLanStep()],
      );
    });

    test('IR powerOn marked broken → IR toggle, then WoL', () {
      expect(
        policy.routeFor(
          power,
          ctx(
            ControlMode.auto,
            wifiUp: false,
            canWake: true,
            irPowerOnWorks: false,
          ),
        ),
        const [ChannelStep(ir, power), WakeOnLanStep()],
      );
    });

    test('Wi‑Fi down, no IR, MAC known → only WoL', () {
      expect(
        policy.routeFor(
          power,
          ctx(ControlMode.auto, irUp: false, wifiUp: false, canWake: true),
        ),
        const [WakeOnLanStep()],
      );
    });

    test('Wi‑Fi down, no IR and no MAC → nothing', () {
      final c = ctx(ControlMode.auto, irUp: false, wifiUp: false);
      expect(policy.routeFor(power, c), isEmpty);
      expect(policy.disabledReason(power, c), DisabledReason.requiresIrOrMac);
    });

    test('irOnly → IR toggle 0x08 regardless of Wi‑Fi', () {
      expect(policy.routeFor(power, ctx(ControlMode.irOnly)), const [
        ChannelStep(ir, power),
      ]);
      expect(
        policy.powerIntent(power, ctx(ControlMode.irOnly)),
        PowerIntent.toggle,
      );
    });

    test('irOnly never sends Wake‑on‑LAN', () {
      expect(
        policy.routeFor(
          power,
          ctx(ControlMode.irOnly, irUp: false, wifiUp: false, canWake: true),
        ),
        isEmpty,
      );
    });

    test('wifiOnly: TV on → Wi‑Fi powerOff; TV off → WoL', () {
      expect(policy.routeFor(power, ctx(ControlMode.wifiOnly)), const [
        ChannelStep(wifi, powerOff),
      ]);
      final off = ctx(ControlMode.wifiOnly, wifiUp: false, canWake: true);
      expect(policy.routeFor(power, off), const [WakeOnLanStep()]);
      expect(
        policy.disabledReason(power, ctx(ControlMode.wifiOnly, wifiUp: false)),
        DisabledReason.requiresMac,
      );
    });

    test('discrete powerOn/powerOff keep their intent', () {
      final c = ctx(ControlMode.auto, canWake: true);
      expect(policy.routeFor(powerOn, c), const [
        ChannelStep(ir, powerOn),
        WakeOnLanStep(),
      ]);
      expect(policy.routeFor(powerOff, c), const [
        ChannelStep(wifi, powerOff),
        ChannelStep(ir, powerOff),
      ]);
    });

    test('power intent follows the Wi‑Fi state in auto', () {
      expect(policy.powerIntent(power, ctx(ControlMode.auto)), PowerIntent.off);
      expect(
        policy.powerIntent(power, ctx(ControlMode.auto, wifiUp: false)),
        PowerIntent.on,
      );
      expect(policy.powerIntent(volumeUp, ctx(ControlMode.auto)), isNull);
    });
  });

  group('disabled reasons', () {
    test('enabled key has no reason', () {
      expect(policy.disabledReason(volumeUp, ctx(ControlMode.auto)), isNull);
    });

    test('Wi‑Fi only key without Wi‑Fi → requiresWifi', () {
      expect(
        policy.disabledReason(youtube, ctx(ControlMode.auto, wifiUp: false)),
        DisabledReason.requiresWifi,
      );
      expect(
        policy.disabledReason(youtube, ctx(ControlMode.irOnly)),
        DisabledReason.requiresWifi,
      );
    });

    test('irOnly without IR → requiresIr', () {
      expect(
        policy.disabledReason(volumeUp, ctx(ControlMode.irOnly, irUp: false)),
        DisabledReason.requiresIr,
      );
    });

    test('auto with nothing up → requiresWifiOrIr', () {
      expect(
        policy.disabledReason(
          volumeUp,
          ctx(ControlMode.auto, irUp: false, wifiUp: false),
        ),
        DisabledReason.requiresWifiOrIr,
      );
    });
  });
}
