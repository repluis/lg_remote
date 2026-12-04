// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lg_remote/app/app.dart';

/// Application entry point with ProviderScope.
void main() {
  runApp(const ProviderScope(child: App()));
}
