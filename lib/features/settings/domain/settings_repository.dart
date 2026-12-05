// lib/features/settings/domain/settings_repository.dart
// Contract for persisted user settings (PLAN.md §11.6, §11.7).

import '../../remote_control/domain/entities/control_mode.dart';

/// Persisted app settings.
abstract interface class SettingsRepository {
  /// Current control mode (Auto / IR only / Wi‑Fi only).
  ControlMode loadControlMode();

  /// Saves the control mode.
  Future<void> saveControlMode(ControlMode mode);

  /// IR command overrides: key id → command byte.
  Map<String, int> loadIrOverrides();

  /// Saves ([command] != null) or removes ([command] == null) an IR override.
  Future<void> saveIrOverride(String keyId, int? command);

  /// IR diagnostic marks: key id → works (true) / does not work (false).
  Map<String, bool> loadIrTestResults();

  /// Saves an IR diagnostic mark.
  Future<void> saveIrTestResult(String keyId, {required bool works});
}
