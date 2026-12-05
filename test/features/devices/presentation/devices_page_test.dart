// test/features/devices/presentation/devices_page_test.dart
// Widget tests for DevicesPage.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:lg_remote/features/devices/presentation/devices_page.dart';
import 'package:lg_remote/features/devices/presentation/providers/devices_providers.dart';
import 'package:lg_remote/features/devices/data/local_storage_datasource.dart'
    show LocalStorageDataSource;
import 'package:lg_remote/features/devices/data/secure_storage_datasource.dart'
    show SecureStorageDataSource;
import 'package:lg_remote/features/devices/domain/tv_device.dart' show TvDevice;

class MockLocalStorageDataSource extends Mock
    implements LocalStorageDataSource {}

class MockSecureStorageDataSource extends Mock
    implements SecureStorageDataSource {}

void main() {
  group('DevicesPage', () {
    late MockLocalStorageDataSource mockLocalStorage;
    late MockSecureStorageDataSource mockSecureStorage;

    setUp(() {
      mockLocalStorage = MockLocalStorageDataSource();
      mockSecureStorage = MockSecureStorageDataSource();

      when(() => mockLocalStorage.watchDevices)
          .thenAnswer((_) => Stream.value([]));
      when(() => mockLocalStorage.watchSelectedTvId)
          .thenAnswer((_) => Stream.value(null));
      when(() => mockLocalStorage.selectTv(any()))
          .thenAnswer((_) async => const Right(null));
      when(() => mockSecureStorage.getClientKey(any()))
          .thenAnswer((_) async => const Right(null));
    });

    Widget createTestApp({List<TvDevice> devices = const []}) {
      when(() => mockLocalStorage.watchDevices)
          .thenAnswer((_) => Stream.value(devices));

      return ProviderScope(
        overrides: [
          localStorageDataSourceProvider.overrideWithValue(mockLocalStorage),
          secureStorageDataSourceProvider.overrideWithValue(mockSecureStorage),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('es'),
          routerConfig: GoRouter(
            initialLocation: '/devices',
            routes: [
              GoRoute(
                path: '/devices',
                builder: (context, state) => const DevicesPage(),
              ),
              GoRoute(
                path: '/devices/pair/:id',
                builder: (context, state) =>
                    const Scaffold(body: Center(child: Text('Pairing'))),
              ),
              GoRoute(
                path: '/remote',
                builder: (context, state) =>
                    const Scaffold(body: Center(child: Text('Remote'))),
              ),
              GoRoute(
                path: '/settings',
                builder: (context, state) =>
                    const Scaffold(body: Center(child: Text('Settings'))),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('shows empty state when no devices', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('No hay televisores guardados'), findsOneWidget);
      expect(
        find.text(
          'No encontramos TVs. Revisa que estén en la misma red Wi‑Fi o agrégalo manualmente.',
        ),
        findsOneWidget,
      );
      expect(find.text('Agregar por IP'), findsWidgets);
    });

    testWidgets('shows saved devices list', (tester) async {
      final devices = [
        const TvDevice(id: '1', name: 'LG Sala', ip: '192.168.1.100'),
        const TvDevice(id: '2', name: 'LG Dormitorio', ip: '192.168.1.101'),
      ];

      await tester.pumpWidget(createTestApp(devices: devices));
      await tester.pumpAndSettle();

      expect(find.text('LG Sala'), findsOneWidget);
      expect(find.text('192.168.1.100'), findsOneWidget);
      expect(find.text('LG Dormitorio'), findsOneWidget);
      expect(find.text('192.168.1.101'), findsOneWidget);
    });

    testWidgets('tap on device navigates to remote', (tester) async {
      final devices = [
        const TvDevice(id: '1', name: 'LG Sala', ip: '192.168.1.100'),
      ];

      await tester.pumpWidget(createTestApp(devices: devices));
      await tester.pumpAndSettle();

      await tester.tap(find.text('LG Sala'));
      await tester.pumpAndSettle();

      // Should navigate to /remote
      expect(find.text('Remote'), findsOneWidget);
    });
  });
}
