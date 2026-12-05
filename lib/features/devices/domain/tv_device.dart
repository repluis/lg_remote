// lib/features/devices/domain/tv_device.dart
// TV device entity.

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import 'tv_device_repository.dart';

/// Represents a TV device saved in the app.
class TvDevice extends Equatable {
  const TvDevice({
    required this.id,
    required this.name,
    required this.ip,
    this.secure,
    this.mac,
    this.lastConnected,
  });

  /// Unique identifier for this TV.
  final String id;

  /// User-friendly name (e.g., "LG Sala").
  final String name;

  /// IP address of the TV.
  final String ip;

  /// Whether the TV uses secure connection (wss:3001).
  final bool? secure;

  /// MAC address for Wake-on-LAN (optional).
  final String? mac;

  /// Timestamp of last successful connection.
  final DateTime? lastConnected;

  /// Creates a copy with updated fields.
  TvDevice copyWith({
    String? id,
    String? name,
    String? ip,
    bool? secure,
    String? mac,
    DateTime? lastConnected,
  }) {
    return TvDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      ip: ip ?? this.ip,
      secure: secure ?? this.secure,
      mac: mac ?? this.mac,
      lastConnected: lastConnected ?? this.lastConnected,
    );
  }

  @override
  List<Object?> get props => [id, name, ip, secure, mac, lastConnected];
}

/// Use case for adding a TV manually by IP.
class AddManualTv {
  const AddManualTv(this._repository);

  final TvDeviceRepository _repository;

  Future<Either<Exception, TvDevice>> call({required String ip, String? name}) {
    return _repository.addManualTv(ip: ip, name: name);
  }
}

/// Use case for pairing with a TV.
class PairTv {
  const PairTv(this._repository);

  final TvDeviceRepository _repository;

  Future<Either<Exception, TvDevice>> call(String tvId) {
    return _repository.pairTv(tvId);
  }
}

/// Use case for selecting a TV.
class SelectTv {
  const SelectTv(this._repository);

  final TvDeviceRepository _repository;

  Future<Either<Exception, void>> call(String tvId) {
    return _repository.selectTv(tvId);
  }
}

/// Use case for removing a TV.
class RemoveTv {
  const RemoveTv(this._repository);

  final TvDeviceRepository _repository;

  Future<Either<Exception, void>> call(String tvId) {
    return _repository.removeTv(tvId);
  }
}

/// Use case for watching the selected TV.
class WatchSelectedTv {
  const WatchSelectedTv(this._repository);

  final TvDeviceRepository _repository;

  Stream<TvDevice?> call() {
    return _repository.watchSelectedTvId().asyncMap((id) async {
      if (id == null) return null;
      return _repository.getTv(id);
    });
  }
}
