import 'package:flutter/material.dart';

/// Colour tokens: near-black navy ground, waves in blue -> violet -> pink.
class Ink {
  static const ground = Color(0xFF05071A);
  static const surface = Color(0xFF0C1030);
  static const surfaceHi = Color(0xFF141A44);
  static const line = Color(0xFF232A5C);
  static const text = Color(0xFFE8ECFF);
  static const muted = Color(0xFF8A93B8);
  static const blue = Color(0xFF3D8BFF);
  static const violet = Color(0xFF8B5CF6);
  static const pink = Color(0xFFF0489E);
  static const wave = [blue, violet, pink];
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Ink.violet,
    brightness: Brightness.dark,
  ).copyWith(
    surface: Ink.surface,
    primary: Ink.blue,
    secondary: Ink.pink,
    onSurface: Ink.text,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Ink.ground,
    appBarTheme: const AppBarTheme(
      backgroundColor: Ink.ground,
      foregroundColor: Ink.text,
      elevation: 0,
    ),
    dividerColor: Ink.line,
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : Ink.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Ink.violet : Ink.line,
      ),
    ),
    textTheme: Typography.whiteMountainView.apply(
      bodyColor: Ink.text,
      displayColor: Ink.text,
    ),
  );
}
