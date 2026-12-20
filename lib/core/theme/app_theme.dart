import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgDark = Color(0xFF0B0E14);
  static const Color surfaceDark = Color(0xFF151A24);
  static const Color cardDark = Color(0xFF1E2534);
  static const Color neonYellow = Color(0xFFFFD600);
  static const Color neonBlue = Color(0xFF00E5FF);
  static const Color neonGreen = Color(0xFF00E676);
  static const Color dangerRed = Color(0xFFFF3D57);
  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      primaryColor: neonYellow,
      colorScheme: const ColorScheme.dark(
        primary: neonYellow,
        secondary: neonBlue,
        surface: surfaceDark,
        error: dangerRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: neonYellow,
          foregroundColor: Colors.black,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            letterSpacing: 0.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
    );
  }
}
