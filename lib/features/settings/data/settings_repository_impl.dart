// lib/features/settings/data/settings_repository_impl.dart
// SharedPreferences implementation of [SettingsRepository].

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../remote_control/domain/entities/control_mode.dart';
import '../domain/settings_repository.dart';

/// Stores settings in SharedPreferences.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  static const _kControlMode = 'settings_control_mode';
  static const _kIrOverrides = 'settings_ir_overrides';
  static const _kIrTestResults = 'settings_ir_test_results';

  @override
  ControlMode loadControlMode() {
    final name = _prefs.getString(_kControlMode);
    return ControlMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => ControlMode.auto,
    );
  }

  @override
  Future<void> saveControlMode(ControlMode mode) =>
      _prefs.setString(_kControlMode, mode.name);

  @override
  Map<String, int> loadIrOverrides() =>
      _readMap(_kIrOverrides)
          .map((key, value) => MapEntry(key, (value as num).toInt()));

  @override
  Future<void> saveIrOverride(String keyId, int? command) {
    final map = loadIrOverrides();
    if (command == null) {
      map.remove(keyId);
    } else {
      map[keyId] = command;
    }
    return _prefs.setString(_kIrOverrides, jsonEncode(map));
  }

  @override
  Map<String, bool> loadIrTestResults() =>
      _readMap(_kIrTestResults)
          .map((key, value) => MapEntry(key, value == true));

  @override
  Future<void> saveIrTestResult(String keyId, {required bool works}) {
    final map = loadIrTestResults()..[keyId] = works;
    return _prefs.setString(_kIrTestResults, jsonEncode(map));
  }

  Map<String, Object?> _readMap(String prefKey) {
    final raw = _prefs.getString(prefKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      return Map<String, Object?>.from(jsonDecode(raw) as Map);
    } on FormatException {
      return {};
    }
  }
}
