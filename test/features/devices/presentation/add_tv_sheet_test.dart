// test/features/devices/presentation/add_tv_sheet_test.dart
// Widget tests for AddTvSheet.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/features/devices/presentation/devices_page.dart';
import 'package:go_router/go_router.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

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
  group('AddTvSheet', () {
    late MockLocalStorageDataSource mockLocalStorage;
    late MockSecureStorageDataSource mockSecureStorage;

    setUp(() {
      mockLocalStorage = MockLocalStorageDataSource();
      mockSecureStorage = MockSecureStorageDataSource();

      when(() => mockLocalStorage.watchDevices)
          .thenAnswer((_) => Stream.value([]));
      when(() => mockLocalStorage.watchSelectedTvId)
          .thenAnswer((_) => Stream.value(null));
      when(
        () => mockLocalStorage.addManualTv(
          ip: any(named: 'ip'),
          name: any(named: 'name'),
        ),
      ).thenAnswer(
        (_) async => const Right(
          TvDevice(id: 'new-id', name: 'Test', ip: '192.168.1.100'),
        ),
      );
    });

    Widget createTestApp() {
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
            ],
          ),
        ),
      );
    }

    testWidgets('shows validation error for empty IP', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Show the sheet
      await tester.tap(find.text('Agregar por IP').first);
      await tester.pumpAndSettle();

      // With an empty IP the submit button stays disabled
      final submit = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Conectar'),
          matching: find.byType(FilledButton),
        ),
      );
      expect(submit.onPressed, isNull);
    });

    testWidgets('shows validation error for invalid IP format', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar por IP').first);
      await tester.pumpAndSettle();

      // Enter invalid IP
      await tester.enterText(find.byType(TextFormField).first, 'not-an-ip');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Conectar'));
      await tester.tap(find.text('Conectar'));
      await tester.pumpAndSettle();

      expect(find.text('IP inválida (formato: 192.168.x.x)'), findsOneWidget);
    });

    testWidgets('accepts valid IP and creates device', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar por IP').first);
      await tester.pumpAndSettle();

      // Enter valid IP
      await tester.enterText(find.byType(TextFormField).first, '192.168.1.100');
      await tester.pumpAndSettle();

      // Enter name
      await tester.enterText(find.byType(TextFormField).last, 'Mi TV');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Conectar'));
      await tester.tap(find.text('Conectar'));
      await tester.pumpAndSettle();

      // Should call addManualTv
      verify(
        () => mockLocalStorage.addManualTv(ip: '192.168.1.100', name: 'Mi TV'),
      ).called(1);
    });

    testWidgets('rejects IP with leading zeros', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar por IP').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        '192.168.001.100',
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Conectar'));
      await tester.tap(find.text('Conectar'));
      await tester.pumpAndSettle();

      expect(find.text('IP inválida (formato: 192.168.x.x)'), findsOneWidget);
    });

    testWidgets('rejects IP with numbers > 255', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar por IP').first);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, '192.168.1.256');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Conectar'));
      await tester.tap(find.text('Conectar'));
      await tester.pumpAndSettle();

      expect(find.text('IP inválida (formato: 192.168.x.x)'), findsOneWidget);
    });
  });
}
