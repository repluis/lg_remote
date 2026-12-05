// lib/features/remote_control/data/repositories/wake_on_lan_repository_impl.dart
// Wake‑on‑LAN for one TV.

import 'dart:io';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/repositories/wake_on_lan_repository.dart';
import '../datasources/wol_datasource.dart';

/// Wakes the TV with [mac] that lives at [tvIp].
class WakeOnLanRepositoryImpl implements WakeOnLanRepository {
  const WakeOnLanRepositoryImpl(
    this._dataSource, {
    required this.mac,
    required this.tvIp,
  });

  final WolDataSource _dataSource;
  final String mac;
  final String tvIp;

  @override
  Future<Result<Unit>> wake() async {
    try {
      await _dataSource.send(mac, tvIp: tvIp);
      return const Right(unit);
    } on FormatException {
      return const Left(Failure.noChannelAvailable());
    } on SocketException catch (e) {
      AppLogger.warning('Wake-on-LAN failed: $e', name: 'WakeOnLan');
      return const Left(Failure.tvNotReachable());
    }
  }
}
