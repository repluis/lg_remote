import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/features/devices/domain/tv_device.dart';
import 'package:lg_remote/features/remote_control/domain/entities/channel_kind.dart';
import 'package:lg_remote/features/remote_control/domain/entities/volume_state.dart';
import 'package:lg_remote/features/remote_control/presentation/pages/remote_page.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/remote_providers.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/wifi_channel_provider.dart';
import 'package:lg_remote/features/settings/presentation/settings_providers.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';

import '../../../helpers/fakes.dart';

void main() {
  const tv = TvDevice(id: '1', name: 'LG Sala', ip: '192.168.1.100');

  Widget buildApp({required bool withWifi}) {
    return ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        irChannelProvider.overrideWithValue(
          FakeRemoteChannel(kind: ChannelKind.ir, up: false),
        ),
        selectedTvProvider.overrideWith((ref) => Stream.value(tv)),
        wifiChannelProvider.overrideWithValue(
          withWifi ? FakeRemoteChannel(kind: ChannelKind.wifi) : null,
        ),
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

    testWidgets('pressing power shows a confirmation snackbar', (tester) async {
      await tester.pumpWidget(buildApp(withWifi: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Power'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('YouTube is disabled when Wi-Fi is unavailable', (
      tester,
    ) async {
      await pumpTall(tester, buildApp(withWifi: false));

      expect(buttonWithText(tester, 'YouTube').onPressed, isNull);
    });

    testWidgets('YouTube is enabled when Wi-Fi is available', (tester) async {
      await pumpTall(tester, buildApp(withWifi: true));

      expect(buttonWithText(tester, 'YouTube').onPressed, isNotNull);
    });
  });
}
