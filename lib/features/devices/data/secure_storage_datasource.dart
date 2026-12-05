// lib/features/devices/data/secure_storage_datasource.dart
// Secure storage data source for client keys using flutter_secure_storage.

import 'package:fpdart/fpdart.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/utils/logger.dart';

/// Key prefix for client keys.
const _kClientKeyPrefix = 'tv_';

/// Key suffix for client keys.
const _kClientKeySuffix = '_client_key';

/// Secure storage data source for sensitive data (client keys).
class SecureStorageDataSource {
  SecureStorageDataSource({required this._storage});

  final FlutterSecureStorage _storage;

  /// Gets the client key for a TV.
  Future<Either<Exception, String?>> getClientKey(String tvId) async {
    try {
      final key = '$_kClientKeyPrefix$tvId$_kClientKeySuffix';
      final value = await _storage.read(key: key);
      return Right(value);
    } on Exception catch (e) {
      AppLogger.error(
        'Failed to read client key: $e',
        name: 'SecureStorageDataSource',
      );
      return Left(e);
    }
  }

  /// Stores the client key for a TV.
  Future<Either<Exception, void>> setClientKey(
    String tvId,
    String clientKey,
  ) async {
    try {
      final key = '$_kClientKeyPrefix$tvId$_kClientKeySuffix';
      await _storage.write(key: key, value: clientKey);
      return const Right(null);
    } on Exception catch (e) {
      AppLogger.error(
        'Failed to write client key: $e',
        name: 'SecureStorageDataSource',
      );
      return Left(e);
    }
  }

  /// Deletes the client key for a TV.
  Future<Either<Exception, void>> deleteClientKey(String tvId) async {
    try {
      final key = '$_kClientKeyPrefix$tvId$_kClientKeySuffix';
      await _storage.delete(key: key);
      return const Right(null);
    } on Exception catch (e) {
      AppLogger.error(
        'Failed to delete client key: $e',
        name: 'SecureStorageDataSource',
      );
      return Left(e);
    }
  }

  /// Checks if a client key exists for a TV.
  Future<bool> hasClientKey(String tvId) async {
    final key = '$_kClientKeyPrefix$tvId$_kClientKeySuffix';
    return _storage.containsKey(key: key);
  }
}
