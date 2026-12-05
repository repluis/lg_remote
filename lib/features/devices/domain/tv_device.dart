// lib/features/devices/domain/tv_device.dart
// TV device entity.

import 'dart:async';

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

  /// Emits the selected TV whenever the selection or its data (name, MAC…)
  /// changes.
  Stream<TvDevice?> call() {
    late final StreamController<TvDevice?> controller;
    StreamSubscription<String?>? idSub;
    StreamSubscription<List<TvDevice>>? devicesSub;
    String? selectedId;
    List<TvDevice>? devices;
    var hasId = false;
    TvDevice? last;
    var emitted = false;

    void emit() {
      if (!hasId || devices == null) return;
      final tv = selectedId == null
          ? null
          : devices!.where((d) => d.id == selectedId).firstOrNull;
      if (emitted && tv == last) return;
      emitted = true;
      last = tv;
      controller.add(tv);
    }

    controller = StreamController<TvDevice?>(
      onListen: () {
        idSub = _repository.watchSelectedTvId().listen((id) {
          selectedId = id;
          hasId = true;
          emit();
        }, onError: controller.addError);
        devicesSub = _repository.watchDevices().listen((list) {
          devices = list;
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await idSub?.cancel();
        await devicesSub?.cancel();
      },
    );
    return controller.stream;
  }
}
