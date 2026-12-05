// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lg_remote/app/app.dart';
import 'package:lg_remote/features/devices/presentation/providers/devices_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Application entry point: loads local storage, then starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const App(),
    ),
  );
}
