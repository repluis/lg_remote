// lib/features/devices/domain/tv_device_repository.dart
// TV device repository contract.

import 'dart:async';

import 'package:fpdart/fpdart.dart';

import 'tv_device.dart';

/// Repository contract for TV device persistence.
abstract interface class TvDeviceRepository {
  /// Stream of all saved TVs.
  Stream<List<TvDevice>> watchDevices();

  /// Stream of the currently selected TV ID.
  Stream<String?> watchSelectedTvId();

  /// Adds a TV manually by IP.
  Future<Either<Exception, TvDevice>> addManualTv({
    required String ip,
    String? name,
  });

  /// Pairs with a TV (stores the device for pairing flow).
  Future<Either<Exception, TvDevice>> pairTv(String tvId);

  /// Selects a TV as the active one.
  Future<Either<Exception, void>> selectTv(String tvId);

  /// Removes a TV and its stored client-key.
  Future<Either<Exception, void>> removeTv(String tvId);

  /// Updates TV metadata (name, MAC, etc.).
  Future<Either<Exception, void>> updateTv(TvDevice device);

  /// Gets a TV by ID.
  Future<TvDevice?> getTv(String tvId);
}
