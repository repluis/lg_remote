import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/features/diagnostics/presentation/ir_diagnostics_page.dart';
import 'package:lg_remote/features/remote_control/domain/entities/channel_kind.dart';
import 'package:lg_remote/features/remote_control/domain/entities/control_mode.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/remote_providers.dart';
import 'package:lg_remote/features/settings/data/settings_repository_impl.dart';
import 'package:lg_remote/features/settings/presentation/settings_page.dart';
import 'package:lg_remote/features/settings/presentation/settings_providers.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  group('SettingsRepositoryImpl', () {
    test('persists control mode, IR overrides and test marks', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SettingsRepositoryImpl(prefs);

      expect(repo.loadControlMode(), ControlMode.auto);
      await repo.saveControlMode(ControlMode.wifiOnly);
      await repo.saveIrOverride('hdmi1', 0x5A);
      await repo.saveIrTestResult('power', works: true);

      final reloaded = SettingsRepositoryImpl(prefs);
      expect(reloaded.loadControlMode(), ControlMode.wifiOnly);
      expect(reloaded.loadIrOverrides(), {'hdmi1': 0x5A});
      expect(reloaded.loadIrTestResults(), {'power': true});

      await reloaded.saveIrOverride('hdmi1', null);
      expect(reloaded.loadIrOverrides(), isEmpty);
    });
  });

  Widget buildApp(
    Widget home, {
    required bool hasIr,
    FakeSettingsRepository? repo,
  }) {
    return ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          repo ?? FakeSettingsRepository(),
        ),
        irChannelProvider.overrideWithValue(
          FakeRemoteChannel(kind: ChannelKind.ir, up: hasIr),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        home: home,
      ),
    );
  }

  group('SettingsPage', () {
    testWidgets('selecting a mode persists it', (tester) async {
      final repo = FakeSettingsRepository();
      await tester.pumpWidget(
        buildApp(const SettingsPage(), hasIr: false, repo: repo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Solo Wi‑Fi'));
      await tester.pumpAndSettle();

      expect(repo.mode, ControlMode.wifiOnly);
    });

    testWidgets('hides IR diagnostics on a phone without IR', (tester) async {
      await tester.pumpWidget(buildApp(const SettingsPage(), hasIr: false));
      await tester.pumpAndSettle();

      expect(find.text('Diagnóstico de infrarrojo'), findsNothing);
      expect(
        find.text('Este celular no tiene emisor infrarrojo'),
        findsOneWidget,
      );
    });

    testWidgets('shows IR diagnostics when an emitter exists', (tester) async {
      await tester.pumpWidget(buildApp(const SettingsPage(), hasIr: true));
      await tester.pumpAndSettle();

      expect(find.text('Diagnóstico de infrarrojo'), findsOneWidget);
    });
  });

  group('IrDiagnosticsPage', () {
    testWidgets('lists LG codes and records test marks', (tester) async {
      final repo = FakeSettingsRepository();
      await tester.pumpWidget(
        buildApp(const IrDiagnosticsPage(), hasIr: true, repo: repo),
      );
      await tester.pumpAndSettle();

      expect(find.text('Power'), findsOneWidget);
      expect(find.textContaining('0x20DF10EF'), findsOneWidget);

      await tester.tap(find.byTooltip('Funciona').first);
      await tester.pumpAndSettle();
      expect(repo.testResults.values, contains(true));
    });
  });
}
