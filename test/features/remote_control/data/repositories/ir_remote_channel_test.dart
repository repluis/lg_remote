import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/data/datasources/ir_platform_datasource.dart';
import 'package:lg_remote/features/remote_control/data/encoders/lg_ir_code_table.dart';
import 'package:lg_remote/features/remote_control/data/encoders/nec_encoder.dart';
import 'package:lg_remote/features/remote_control/data/repositories/ir_remote_channel.dart';
import 'package:lg_remote/features/remote_control/domain/entities/channel_status.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('lg_remote/ir_test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<MethodCall> calls;

  void mockPlatform({required bool hasEmitter, String? transmitError}) {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'hasIrEmitter':
          return hasEmitter;
        case 'getCarrierFrequencies':
          return [
            {'min': 30000, 'max': 60000},
          ];
        case 'transmit':
          if (transmitError != null) {
            throw PlatformException(code: transmitError);
          }
          return null;
      }
      return null;
    });
  }

  IrRemoteChannel buildChannel() => IrRemoteChannel(
    IrPlatformDataSource(channel),
    LgIrCodeTable(),
    NecEncoder(),
  );

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('IrPlatformDataSource', () {
    test('missing native plugin means no emitter', () async {
      // No handler registered → MissingPluginException.
      final ds = IrPlatformDataSource(const MethodChannel('lg_remote/none'));
      expect(await ds.hasIrEmitter(), isFalse);
      expect(await ds.getCarrierFrequencies(), isEmpty);
    });

    test('reads carrier frequencies', () async {
      mockPlatform(hasEmitter: true);
      final ds = IrPlatformDataSource(channel);
      expect(await ds.getCarrierFrequencies(), [
        {'min': 30000, 'max': 60000},
      ]);
    });
  });

  group('IrRemoteChannel', () {
    test('is unavailable without an IR emitter', () async {
      mockPlatform(hasEmitter: false);
      final status = await buildChannel().watchStatus().first;
      expect(status, isA<ChannelStatusUnavailable>());
    });

    test('is available with an IR emitter', () async {
      mockPlatform(hasEmitter: true);
      final status = await buildChannel().watchStatus().first;
      expect(status, isA<ChannelStatusAvailable>());
    });

    test('send without emitter returns IrNotSupported', () async {
      mockPlatform(hasEmitter: false);
      final result = await buildChannel().send(const RemoteKey.power());
      expect(result.getLeft().toNullable(), isA<IrNotSupported>());
      expect(calls.where((c) => c.method == 'transmit'), isEmpty);
    });

    test('send transmits the encoded NEC pattern at 38 kHz', () async {
      mockPlatform(hasEmitter: true);
      final result = await buildChannel().send(const RemoteKey.volumeUp());

      expect(result.isRight(), isTrue);
      final transmit = calls.singleWhere((c) => c.method == 'transmit');
      final args = Map<String, Object?>.from(transmit.arguments as Map);
      expect(args['frequency'], 38000);
      expect(
        args['pattern'],
        NecEncoder().encode(address: 0x04, command: 0x02),
      );
    });

    test('key without IR code returns UnsupportedKey', () async {
      mockPlatform(hasEmitter: true);
      final result = await buildChannel().send(const RemoteKey.youtube());
      expect(result.getLeft().toNullable(), isA<UnsupportedKey>());
    });

    test('platform NO_IR_EMITTER maps to IrNotSupported', () async {
      mockPlatform(hasEmitter: true, transmitError: 'NO_IR_EMITTER');
      final result = await buildChannel().send(const RemoteKey.ok());
      expect(result.getLeft().toNullable(), isA<IrNotSupported>());
    });
  });
}
