// test/features/devices/data/tv_device_repository_impl_test.dart
// Tests for TvDeviceRepositoryImpl with fake storages.

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:lg_remote/features/devices/data/local_storage_datasource.dart'
    show LocalStorageDataSource;
import 'package:lg_remote/features/devices/data/secure_storage_datasource.dart'
    show SecureStorageDataSource;
import 'package:lg_remote/features/devices/data/tv_device_repository_impl.dart'
    show TvDeviceRepositoryImpl;
import 'package:lg_remote/features/devices/domain/tv_device.dart' show TvDevice;

class MockSharedPreferences extends Mock implements SharedPreferences {}

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockLocalStorageDataSource extends Mock
    implements LocalStorageDataSource {}

class MockSecureStorageDataSource extends Mock
    implements SecureStorageDataSource {}

void main() {
  group('TvDeviceRepositoryImpl', () {
    late MockLocalStorageDataSource mockLocalStorage;
    late MockSecureStorageDataSource mockSecureStorage;
    late TvDeviceRepositoryImpl repository;

    setUp(() {
      mockLocalStorage = MockLocalStorageDataSource();
      mockSecureStorage = MockSecureStorageDataSource();
      repository = TvDeviceRepositoryImpl(
        localStorage: mockLocalStorage,
        secureStorage: mockSecureStorage,
      );
    });

    group('addManualTv', () {
      test('creates device with generated ID and returns it', () async {
        const ip = '192.168.1.100';
        const name = 'Test TV';

        when(() => mockLocalStorage.addManualTv(ip: ip, name: name)).thenAnswer(
          (_) async => const Right(TvDevice(id: 'test-id', name: name, ip: ip)),
        );
        when(() => mockLocalStorage.watchDevices)
            .thenAnswer((_) => Stream.value([]));
        when(() => mockLocalStorage.watchSelectedTvId)
            .thenAnswer((_) => Stream.value(null));

        final result = await repository.addManualTv(ip: ip, name: name);
        result.fold((error) => fail('Unexpected error: $error'), (device) {
          expect(device.ip, equals(ip));
          expect(device.name, equals(name));
          expect(device.id, isNotEmpty);
        });
        verify(() => mockLocalStorage.addManualTv(ip: ip, name: name))
            .called(1);
      });

      test('returns Left for invalid IP', () async {
        when(() => mockLocalStorage.addManualTv(ip: 'invalid', name: null))
            .thenAnswer((_) async => Left(Exception('Invalid IP')));

        final result = await repository.addManualTv(ip: 'invalid');
        expect(result.isLeft(), isTrue);
      });
    });

    group('selectTv', () {
      test('calls localStorage.selectTv', () async {
        when(() => mockLocalStorage.selectTv('test-id'))
            .thenAnswer((_) async => const Right(null));

        await repository.selectTv('test-id');

        verify(() => mockLocalStorage.selectTv('test-id')).called(1);
      });
    });

    group('removeTv', () {
      test('deletes client key and removes from local storage', () async {
        when(() => mockSecureStorage.deleteClientKey('test-id'))
            .thenAnswer((_) async => const Right(null));
        when(() => mockLocalStorage.removeTv('test-id'))
            .thenAnswer((_) async => const Right(null));

        await repository.removeTv('test-id');

        verify(() => mockSecureStorage.deleteClientKey('test-id')).called(1);
        verify(() => mockLocalStorage.removeTv('test-id')).called(1);
      });
    });

    group('updateTv', () {
      test('calls localStorage.updateTv', () async {
        const device = TvDevice(
          id: 'test-id',
          name: 'Updated',
          ip: '192.168.1.1',
        );
        when(() => mockLocalStorage.updateTv(device))
            .thenAnswer((_) async => const Right(null));

        await repository.updateTv(device);

        verify(() => mockLocalStorage.updateTv(device)).called(1);
      });
    });

    group('getTv', () {
      test('returns device from local storage', () async {
        const device = TvDevice(id: 'test-id', name: 'Test', ip: '192.168.1.1');
        when(() => mockLocalStorage.getTv('test-id'))
            .thenAnswer((_) async => device);

        final result = await repository.getTv('test-id');

        expect(result, equals(device));
      });
    });
  });
}
