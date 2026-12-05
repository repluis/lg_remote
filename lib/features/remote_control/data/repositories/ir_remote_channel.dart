// lib/features/remote_control/data/repositories/ir_remote_channel.dart
// IR remote channel implementation (§7.2, §8.1–8.3).
//
// Sends a remote key by looking up its LG IR command byte, encoding it with
// the NEC encoder, and transmitting it through the platform data source.

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/channel_status.dart';
import '../../domain/entities/remote_key.dart';
import '../../domain/repositories/remote_channel.dart';
import '../datasources/ir_platform_datasource.dart';
import '../encoders/lg_ir_code_table.dart';
import '../encoders/nec_encoder.dart';

/// IR remote channel. Sends keys via the device's IR emitter.
class IrRemoteChannel implements RemoteChannel {
  IrRemoteChannel(this._platform, this._codeTable, this._encoder);

  final IrPlatformDataSource _platform;
  final LgIrCodeTable _codeTable;
  final NecEncoder _encoder;

  @override
  ChannelKind get kind => ChannelKind.ir;

  @override
  Stream<ChannelStatus> watchStatus() async* {
    final hasEmitter = await _platform.hasIrEmitter();
    if (hasEmitter) {
      yield const ChannelStatus.available();
    } else {
      yield const ChannelStatus.unavailable('No IR emitter');
    }
  }

  @override
  bool supports(RemoteKey key) => _codeTable.supports(key);

  @override
  Future<Result<Unit>> send(RemoteKey key) async {
    final command = _codeTable.commandFor(key);
    if (command == null) {
      return Left(Failure.unsupportedKey(key.label, ChannelKind.ir));
    }

    final hasEmitter = await _platform.hasIrEmitter();
    if (!hasEmitter) {
      return const Left(Failure.irNotSupported());
    }

    final pattern = _encoder.encode(
      address: LgIrCodeTable.address,
      command: command,
    );

    try {
      await _platform.transmit(
        frequency: NecEncoder.carrierHz,
        pattern: pattern,
      );
      return const Right(unit);
    } on IrNotSupportedException {
      return const Left(Failure.irNotSupported());
    } on IrInvalidPatternException {
      return Left(Failure.unexpected('Invalid IR pattern for ${key.label}'));
    } on IrTransmitFailedException {
      return Left(Failure.unexpected('IR transmit failed for ${key.label}'));
    }
  }
}
