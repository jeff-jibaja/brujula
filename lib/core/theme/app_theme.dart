import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color semilla = Color(0xFF0F766E);
  static const Color positivo = Color(0xFF15803D);
  static const Color negativo = Color(0xFFB91C1C);
  static const Color advertencia = Color(0xFFB45309);

  static ThemeData claro() => _base(Brightness.light);
  static ThemeData oscuro() => _base(Brightness.dark);

  static ThemeData _base(Brightness brillo) {
    final esquema = ColorScheme.fromSeed(seedColor: semilla, brightness: brillo);
    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: esquema.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
    );
  }
}
