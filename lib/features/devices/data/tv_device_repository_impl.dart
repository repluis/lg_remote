// lib/features/devices/data/tv_device_repository_impl.dart
// TV device repository implementation.

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/logger.dart';
import '../domain/tv_device.dart';
import '../domain/tv_device_repository.dart';
import 'local_storage_datasource.dart';
import 'secure_storage_datasource.dart';

/// TV device repository implementation.
class TvDeviceRepositoryImpl implements TvDeviceRepository {
  TvDeviceRepositoryImpl({
    required this.localStorage,
    required this.secureStorage,
  });

  final LocalStorageDataSource localStorage;
  final SecureStorageDataSource secureStorage;

  @override
  Stream<List<TvDevice>> watchDevices() {
    return localStorage.watchDevices;
  }

  @override
  Stream<String?> watchSelectedTvId() {
    return localStorage.watchSelectedTvId;
  }

  @override
  Future<Either<Exception, TvDevice>> addManualTv({
    required String ip,
    String? name,
  }) async {
    return localStorage.addManualTv(ip: ip, name: name);
  }

  @override
  Future<Either<Exception, TvDevice>> pairTv(String tvId) async {
    // Get the device
    final device = await localStorage.getTv(tvId);
    if (device == null) {
      return const Left(NotFoundException('TV not found'));
    }

    // The actual pairing is done by the WebOsRemoteChannel
    // This use case just ensures the device exists and returns it
    // The client key will be stored by the pairing flow
    return Right(device);
  }

  @override
  Future<Either<Exception, void>> selectTv(String tvId) async {
    return localStorage.selectTv(tvId);
  }

  @override
  Future<Either<Exception, void>> removeTv(String tvId) async {
    // Delete client key from secure storage
    final deleteResult = await secureStorage.deleteClientKey(tvId);
    deleteResult.fold(
      (error) => AppLogger.warning(
        'Failed to delete client key: $error',
        name: 'TvDeviceRepositoryImpl',
      ),
      (_) => null,
    );

    // Remove from local storage
    return localStorage.removeTv(tvId);
  }

  @override
  Future<Either<Exception, void>> updateTv(TvDevice device) async {
    return localStorage.updateTv(device);
  }

  @override
  Future<TvDevice?> getTv(String tvId) async {
    return localStorage.getTv(tvId);
  }
}
