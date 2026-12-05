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

  Widget buildApp({VolumeState volume = const VolumeState(volume: 18)}) {
    return ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        irChannelProvider.overrideWithValue(
          FakeRemoteChannel(kind: ChannelKind.ir, up: false),
        ),
        selectedTvProvider.overrideWith((ref) => Stream.value(tv)),
        wifiChannelProvider.overrideWithValue(
          FakeRemoteChannel(kind: ChannelKind.wifi),
        ),
        volumeStateProvider.overrideWith((ref) => Stream.value(volume)),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('es'),
        home: RemotePage(),
      ),
    );
  }

  group('RemotePage with Wi-Fi channel', () {
    testWidgets('shows the selected TV name in the AppBar', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('LG Sala'), findsOneWidget);
    });

    testWidgets('shows the volume reported by the channel', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('18'), findsOneWidget);
    });

    testWidgets('shows IR and Wi-Fi status chips', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('IR'), findsOneWidget);
      expect(find.text('Wi‑Fi'), findsOneWidget);
    });
  });
}
