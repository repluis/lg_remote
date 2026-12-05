// lib/features/settings/presentation/settings_providers.dart
// Dependency wiring and state for settings.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../devices/presentation/providers/devices_providers.dart'
    show sharedPreferencesProvider;
import '../data/settings_repository_impl.dart';
import '../domain/settings_repository.dart';

/// Settings repository backed by SharedPreferences.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.watch(sharedPreferencesProvider));
});

/// IR command overrides (key id → command byte), persisted.
class IrOverridesNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() =>
      ref.watch(settingsRepositoryProvider).loadIrOverrides();

  /// Saves or clears ([command] == null) an override.
  Future<void> set(String keyId, int? command) async {
    await ref.read(settingsRepositoryProvider).saveIrOverride(keyId, command);
    final next = {...state};
    if (command == null) {
      next.remove(keyId);
    } else {
      next[keyId] = command;
    }
    state = next;
  }
}

/// Provider for IR command overrides.
final irOverridesProvider =
    NotifierProvider<IrOverridesNotifier, Map<String, int>>(
      IrOverridesNotifier.new,
    );

/// IR diagnostic marks (key id → works), persisted.
class IrTestResultsNotifier extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() =>
      ref.watch(settingsRepositoryProvider).loadIrTestResults();

  /// Records whether a key works on the TV.
  Future<void> mark(String keyId, {required bool works}) async {
    await ref
        .read(settingsRepositoryProvider)
        .saveIrTestResult(keyId, works: works);
    state = {...state, keyId: works};
  }
}

/// Provider for IR diagnostic marks.
final irTestResultsProvider =
    NotifierProvider<IrTestResultsNotifier, Map<String, bool>>(
      IrTestResultsNotifier.new,
    );
