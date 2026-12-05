import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/devices/domain/tv_device.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/entities/volume_state.dart';
import 'package:lg_remote/features/remote_control/presentation/pages/remote_page.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/remote_providers.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/wifi_channel_provider.dart';
import 'package:lg_remote/features/settings/presentation/settings_providers.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';

import '../../../helpers/fakes.dart';

void main() {
  const tv = TvDevice(id: '1', name: 'LG Sala', ip: '192.168.1.100');

  late FakeRemoteChannel wifiChannel;
  late FakeRemoteChannel irChannel;

  Widget buildApp({
    required bool withWifi,
    bool withIr = false,
    Failure? wifiFailure,
  }) {
    wifiChannel = FakeRemoteChannel(
      kind: ChannelKind.wifi,
      failureToThrow: wifiFailure,
    );
    irChannel = FakeRemoteChannel(kind: ChannelKind.ir, up: withIr);
    return ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        irChannelProvider.overrideWithValue(irChannel),
        selectedTvProvider.overrideWith((ref) => Stream.value(tv)),
        wifiChannelProvider.overrideWithValue(withWifi ? wifiChannel : null),
        volumeStateProvider.overrideWith(
          (ref) => Stream.value(const VolumeState(volume: 10)),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('es'),
        home: RemotePage(),
      ),
    );
  }

  FilledButton buttonWithText(WidgetTester tester, String text) {
    return tester.widget<FilledButton>(
      find
          .ancestor(
            of: find.text(text).first,
            matching: find.byType(FilledButton),
          )
          .first,
    );
  }

  group('RemotePage', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    Future<void> pumpTall(WidgetTester tester, Widget app) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
    }

    testWidgets('renders the remote buttons', (tester) async {
      await tester.pumpWidget(buildApp(withWifi: true));
      await tester.pumpAndSettle();

      expect(find.byType(RemotePage), findsOneWidget);
      expect(find.text('Power'), findsOneWidget);
      expect(find.text('Volume Up'), findsOneWidget);
    });

    testWidgets('power with the TV on sends powerOff over Wi‑Fi silently', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp(withWifi: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Power'));
      await tester.pumpAndSettle();

      expect(wifiChannel.sent, [const RemoteKey.powerOff()]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('fallback to IR shows a snackbar only the first time', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          withWifi: true,
          withIr: true,
          wifiFailure: const Failure.timeout(ChannelKind.wifi),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Volume Up'));
      await tester.pumpAndSettle();
      expect(irChannel.sent, [const RemoteKey.volumeUp()]);
      expect(find.text('Se envió por IR (respaldo)'), findsOneWidget);

      ScaffoldMessenger.of(tester.element(find.byType(RemotePage)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Volume Up'));
      await tester.pumpAndSettle();
      expect(irChannel.sent, hasLength(2));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a failed key shows a readable error', (tester) async {
      await tester.pumpWidget(
        buildApp(
          withWifi: true,
          wifiFailure: const Failure.timeout(ChannelKind.wifi),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Volume Up'));
      await tester.pumpAndSettle();
      expect(find.text('El TV no respondió a tiempo'), findsOneWidget);
    });

    testWidgets('YouTube is disabled when Wi-Fi is unavailable', (
      tester,
    ) async {
      await pumpTall(tester, buildApp(withWifi: false));

      expect(buttonWithText(tester, 'YouTube').onPressed, isNull);
      expect(find.byTooltip('Requiere Wi‑Fi'), findsWidgets);
    });

    testWidgets('power without IR, Wi‑Fi or MAC explains why', (tester) async {
      await pumpTall(tester, buildApp(withWifi: false));

      expect(buttonWithText(tester, 'Power').onPressed, isNull);
      expect(
        find.byTooltip('Requiere infrarrojo o la MAC del TV (Wake‑on‑LAN)'),
        findsOneWidget,
      );
    });

    testWidgets('only IR: power is enabled and sends IR powerOn', (
      tester,
    ) async {
      await pumpTall(tester, buildApp(withWifi: false, withIr: true));

      await tester.tap(find.text('Power'));
      await tester.pumpAndSettle();
      expect(irChannel.sent, [const RemoteKey.powerOn()]);
      expect(find.text('Encendiendo el TV…'), findsOneWidget);
    });

    testWidgets('YouTube is enabled when Wi-Fi is available', (tester) async {
      await pumpTall(tester, buildApp(withWifi: true));

      expect(buttonWithText(tester, 'YouTube').onPressed, isNotNull);
    });
  });
}
