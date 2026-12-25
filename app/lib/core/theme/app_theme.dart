import 'package:flutter/material.dart';

/// Tema PROVISÓRIO. O Daniel substitui este ficheiro no card 24 (guia visual).
class AppTheme {
  const AppTheme._();

  static ThemeData get claro => ThemeData(
        colorSchemeSeed: const Color(0xFF1D4E89),
        brightness: Brightness.light,
      );

  static ThemeData get escuro => ThemeData(
        colorSchemeSeed: const Color(0xFF1D4E89),
        brightness: Brightness.dark,
      );
}
