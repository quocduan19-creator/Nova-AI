import 'package:flutter/material.dart';

import 'cosmic_colors.dart';

export 'cosmic_colors.dart';

/// Central theme. Dark = deep-space cosmos, light = "dawn" cosmos (same motifs,
/// pale base from the original light spec).
abstract final class AppTheme {
  static ThemeData get dark => _build(CosmicPalette.dark, Brightness.dark);
  static ThemeData get light => _build(CosmicPalette.light, Brightness.light);

  static ThemeData _build(CosmicPalette p, Brightness brightness) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final scheme = ColorScheme.fromSeed(
      seedColor: CosmicColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: CosmicColors.primary,
      secondary: CosmicColors.violet,
      tertiary: CosmicColors.blue,
      surface: p.bgB,
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bgA,
      textTheme: base.textTheme.apply(bodyColor: p.text, displayColor: p.text),
      extensions: <ThemeExtension<dynamic>>[p],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.isDark ? CosmicColors.darkPurple : CosmicColors.lightText,
        contentTextStyle: const TextStyle(color: Colors.white),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? CosmicColors.primary
              : p.text3.o(0.35),
        ),
        trackOutlineColor: WidgetStatePropertyAll(p.inputBorder),
      ),
      dividerColor: p.cardBorder,
    );
  }
}
