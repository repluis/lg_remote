// lib/features/devices/data/local_storage_datasource.dart
// Local storage data source using shared_preferences.

import 'dart:async';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/logger.dart';
import '../domain/tv_device.dart';
import 'tv_device_model.dart';

/// Key for storing the list of TVs in shared_preferences.
const _kDevicesKey = 'saved_tvs';

/// Key for storing the selected TV ID.
const _kSelectedTvIdKey = 'selected_tv_id';

/// Local storage data source for TV devices.
class LocalStorageDataSource {
  LocalStorageDataSource({required this._prefs});

  final SharedPreferences _prefs;
  final _uuid = const Uuid();

  /// Stream controller for device list changes.
  final _devicesController = StreamController<List<TvDevice>>.broadcast();

  /// Stream controller for selected TV ID changes.
  final _selectedTvIdController = StreamController<String?>.broadcast();

  /// Stream of all saved TVs. Emits the current list first, then changes.
  Stream<List<TvDevice>> get watchDevices async* {
    yield _loadDevices();
    yield* _devicesController.stream;
  }

  /// Stream of the selected TV ID. Emits the current value first, then changes.
  Stream<String?> get watchSelectedTvId async* {
    yield _prefs.getString(_kSelectedTvIdKey);
    yield* _selectedTvIdController.stream;
  }

  /// Initializes the data source and emits current state.
  Future<void> initialize() async {
    final devices = _loadDevices();
    final selectedId = _prefs.getString(_kSelectedTvIdKey);
    _devicesController.add(devices);
    _selectedTvIdController.add(selectedId);
  }

  /// Loads devices from shared_preferences.
  List<TvDevice> _loadDevices() {
    final jsonString = _prefs.getString(_kDevicesKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map(
            (e) =>
                TvDeviceModel.fromJson(Map<String, dynamic>.from(e)).toEntity(),
          )
          .toList();
    } catch (e) {
      AppLogger.error(
        'Failed to load devices: $e',
        name: 'LocalStorageDataSource',
      );
      return [];
    }
  }

  /// Saves devices to shared_preferences.
  Future<void> _saveDevices(List<TvDevice> devices) async {
    final jsonList = devices
        .map(
          (d) => TvDeviceModel(
            id: d.id,
            name: d.name,
            ip: d.ip,
            secure: d.secure,
            mac: d.mac,
            lastConnected: d.lastConnected,
          ).toJson(),
        )
        .toList();
    await _prefs.setString(_kDevicesKey, jsonEncode(jsonList));
    _devicesController.add(devices);
  }

  /// Adds a TV manually by IP.
  Future<Either<Exception, TvDevice>> addManualTv({
    required String ip,
    String? name,
  }) async {
    // Validate IP
    if (!_isValidIpv4(ip)) {
      return const Left(InvalidInputException('Invalid IPv4 address'));
    }

    final devices = _loadDevices();

    // Check if IP already exists
    if (devices.any((d) => d.ip == ip)) {
      return const Left(DuplicateException('TV with this IP already exists'));
    }

    final id = _uuid.v4();
    final device = TvDevice(
      id: id,
      name: name?.isNotEmpty == true ? name! : 'TV $ip',
      ip: ip,
      secure: null,
      mac: null,
      lastConnected: null,
    );

    final updated = [...devices, device];
    await _saveDevices(updated);

    // Auto-select if this is the first TV
    if (devices.isEmpty) {
      await selectTv(id);
    }

    return Right(device);
  }

  /// Updates a TV device.
  Future<Either<Exception, void>> updateTv(TvDevice device) async {
    final devices = _loadDevices();
    final index = devices.indexWhere((d) => d.id == device.id);
    if (index == -1) {
      return const Left(NotFoundException('TV not found'));
    }

    final updated = [...devices];
    updated[index] = device;
    await _saveDevices(updated);
    return const Right(null);
  }

  /// Selects a TV as the active one.
  Future<Either<Exception, void>> selectTv(String tvId) async {
    final devices = _loadDevices();
    if (!devices.any((d) => d.id == tvId)) {
      return const Left(NotFoundException('TV not found'));
    }

    await _prefs.setString(_kSelectedTvIdKey, tvId);
    _selectedTvIdController.add(tvId);
    return const Right(null);
  }

  /// Removes a TV.
  Future<Either<Exception, void>> removeTv(String tvId) async {
    final devices = _loadDevices();
    final filtered = devices.where((d) => d.id != tvId).toList();

    if (filtered.length == devices.length) {
      return const Left(NotFoundException('TV not found'));
    }

    await _saveDevices(filtered);

    // Clear selected ID if it was the removed TV
    final selectedId = _prefs.getString(_kSelectedTvIdKey);
    if (selectedId == tvId) {
      await _prefs.remove(_kSelectedTvIdKey);
      _selectedTvIdController.add(null);
    }

    return const Right(null);
  }

  /// Gets a TV by ID.
  Future<TvDevice?> getTv(String tvId) async {
    final devices = _loadDevices();
    try {
      return devices.firstWhere((d) => d.id == tvId);
    } on StateError {
      return null;
    }
  }

  /// Gets the selected TV.
  Future<TvDevice?> getSelectedTv() async {
    final selectedId = _prefs.getString(_kSelectedTvIdKey);
    if (selectedId == null) return null;
    return getTv(selectedId);
  }

  /// Validates IPv4 address format.
  bool _isValidIpv4(String ip) {
    final parts = ip.split('.');
    if (parts.length != 4) return false;
    for (final part in parts) {
      final num = int.tryParse(part);
      if (num == null || num < 0 || num > 255) return false;
      // No leading zeros (except "0")
      if (part.length > 1 && part.startsWith('0')) return false;
    }
    return true;
  }

  /// Disposes the data source.
  void dispose() {
    _devicesController.close();
    _selectedTvIdController.close();
  }
}
