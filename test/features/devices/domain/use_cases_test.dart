// test/features/devices/domain/use_cases_test.dart
// Tests for devices use cases.

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:lg_remote/features/devices/domain/tv_device.dart'
    show TvDevice, AddManualTv, PairTv, SelectTv, RemoveTv, WatchSelectedTv;
import 'package:lg_remote/features/devices/domain/tv_device_repository.dart'
    show TvDeviceRepository;

class MockTvDeviceRepository extends Mock implements TvDeviceRepository {}

void main() {
  group('Devices Use Cases', () {
    late MockTvDeviceRepository mockRepo;

    setUp(() {
      mockRepo = MockTvDeviceRepository();
    });

    group('AddManualTv', () {
      test('calls repository.addManualTv with correct params', () async {
        const ip = '192.168.1.100';
        const name = 'Test TV';
        const expectedDevice = TvDevice(id: 'test-id', name: name, ip: ip);

        when(() => mockRepo.addManualTv(ip: ip, name: name))
            .thenAnswer((_) async => const Right(expectedDevice));

        final useCase = AddManualTv(mockRepo);
        final result = await useCase(ip: ip, name: name);

        result.fold(
          (error) => fail('Unexpected error: $error'),
          (device) => expect(device, equals(expectedDevice)),
        );
        verify(() => mockRepo.addManualTv(ip: ip, name: name)).called(1);
      });
    });

    group('PairTv', () {
      test('calls repository.pairTv with tvId', () async {
        const tvId = 'test-id';
        const expectedDevice = TvDevice(
          id: tvId,
          name: 'Test',
          ip: '192.168.1.1',
        );

        when(() => mockRepo.pairTv(tvId))
            .thenAnswer((_) async => const Right(expectedDevice));

        final useCase = PairTv(mockRepo);
        final result = await useCase(tvId);

        result.fold(
          (error) => fail('Unexpected error: $error'),
          (device) => expect(device, equals(expectedDevice)),
        );
        verify(() => mockRepo.pairTv(tvId)).called(1);
      });
    });

    group('SelectTv', () {
      test('calls repository.selectTv with tvId', () async {
        const tvId = 'test-id';

        when(() => mockRepo.selectTv(tvId))
            .thenAnswer((_) async => const Right(null));

        final useCase = SelectTv(mockRepo);
        final result = await useCase(tvId);

        expect(result.isRight(), isTrue);
        verify(() => mockRepo.selectTv(tvId)).called(1);
      });
    });

    group('RemoveTv', () {
      test('calls repository.removeTv with tvId', () async {
        const tvId = 'test-id';

        when(() => mockRepo.removeTv(tvId))
            .thenAnswer((_) async => const Right(null));

        final useCase = RemoveTv(mockRepo);
        final result = await useCase(tvId);

        expect(result.isRight(), isTrue);
        verify(() => mockRepo.removeTv(tvId)).called(1);
      });
    });

    group('WatchSelectedTv', () {
      test('returns stream of selected TV', () async {
        const device = TvDevice(id: 'test-id', name: 'Test', ip: '192.168.1.1');
        when(() => mockRepo.watchSelectedTvId())
            .thenAnswer((_) => Stream.value('test-id'));
        when(() => mockRepo.watchDevices())
            .thenAnswer((_) => Stream.value([device]));

        final useCase = WatchSelectedTv(mockRepo);
        final stream = useCase();

        final result = await stream.first;
        expect(result, equals(device));
      });

      test('returns null when no TV selected', () async {
        when(() => mockRepo.watchSelectedTvId())
            .thenAnswer((_) => Stream.value(null));
        when(() => mockRepo.watchDevices())
            .thenAnswer((_) => Stream.value(const []));

        final useCase = WatchSelectedTv(mockRepo);
        final stream = useCase();

        final result = await stream.first;
        expect(result, isNull);
      });

      test('emits again when the selected TV data changes', () async {
        const before = TvDevice(id: 'tv', name: 'Sala', ip: '192.168.1.1');
        final after = before.copyWith(mac: 'A4:5E:60:01:02:03');
        const other = TvDevice(id: 'x', name: 'Otro', ip: '192.168.1.2');
        when(() => mockRepo.watchSelectedTvId())
            .thenAnswer((_) => Stream.value('tv'));
        when(() => mockRepo.watchDevices()).thenAnswer(
          (_) => Stream.fromIterable([
            [before],
            [before, other], // unrelated change → no new emission
            [after, other],
          ]),
        );

        final emitted = await WatchSelectedTv(mockRepo)().take(2).toList();
        expect(emitted, [before, after]);
      });
    });
  });
}
