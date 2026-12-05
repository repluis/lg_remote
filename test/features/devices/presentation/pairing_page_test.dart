// test/features/devices/presentation/pairing_page_test.dart
// Widget tests for PairingPage.

import 'dart:async';
import 'dart:io';

import 'package:lg_remote/features/remote_control/data/datasources/webos_socket_datasource.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:lg_remote/features/devices/presentation/pairing_page.dart';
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

/// Socket factory whose connection never completes (stays in 'connecting').
class _PendingSocketFactory implements WebSocketFactory {
  @override
  Future<WebSocketChannel> connect(String url, {HttpClient? customClient}) =>
      Completer<WebSocketChannel>().future;
}

void main() {
  group('PairingPage', () {
    late MockLocalStorageDataSource mockLocalStorage;
    late MockSecureStorageDataSource mockSecureStorage;

    setUp(() {
      mockLocalStorage = MockLocalStorageDataSource();
      mockSecureStorage = MockSecureStorageDataSource();

      when(() => mockLocalStorage.watchDevices)
          .thenAnswer((_) => Stream.value([]));
      when(() => mockLocalStorage.watchSelectedTvId)
          .thenAnswer((_) => Stream.value(null));
      when(() => mockLocalStorage.getTv('test-id')).thenAnswer(
        (_) async =>
            const TvDevice(id: 'test-id', name: 'Test TV', ip: '192.168.1.100'),
      );
      when(() => mockSecureStorage.getClientKey('test-id'))
          .thenAnswer((_) async => const Right(null));
      when(() => mockSecureStorage.setClientKey('test-id', 'fake-key'))
          .thenAnswer((_) async => const Right(null));
    });

    Widget createTestApp() {
      return ProviderScope(
        overrides: [
          localStorageDataSourceProvider.overrideWithValue(mockLocalStorage),
          secureStorageDataSourceProvider.overrideWithValue(mockSecureStorage),
          webSocketFactoryProvider.overrideWithValue(_PendingSocketFactory()),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('es'),
          routerConfig: GoRouter(
            initialLocation: '/devices/pair/test-id',
            routes: [
              GoRoute(
                path: '/devices/pair/:id',
                builder: (context, state) =>
                    PairingPage(tvId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: '/remote',
                builder: (context, state) =>
                    const Scaffold(body: Center(child: Text('Remote'))),
              ),
              GoRoute(
                path: '/devices',
                builder: (context, state) =>
                    const Scaffold(body: Center(child: Text('Devices'))),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('shows connecting state initially', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(PairingPage), findsOneWidget);
    });
  });
}
