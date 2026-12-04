// lib/app/theme/app_theme.dart
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Application theme configuration following Material 3 guidelines.
/// Supports both light and dark modes, following system preference by default.
class AppTheme {
  const AppTheme._();

  /// Creates a light [ThemeData] with the LG seed color.
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: lgSeedColor,
      brightness: Brightness.light,
    );
    return _themeFrom(colorScheme);
  }

  /// Creates a dark [ThemeData] with the LG seed color.
  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: lgSeedColor,
      brightness: Brightness.dark,
    );
    return _themeFrom(colorScheme);
  }

  /// Builds the complete theme from a color scheme.
  static ThemeData _themeFrom(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      // Button themes for remote control
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(56, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
      ),
      // Typography
      textTheme: const TextTheme(
        labelLarge: TextStyle(fontSize: 12),
        labelMedium: TextStyle(fontSize: 12),
        labelSmall: TextStyle(fontSize: 12),
      ),
    );
  }
}
