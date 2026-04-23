import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF8C7A6B);
  static const Color background = Color(0xFFFAF9F6);
  static const Color accent = Color(0xFFE8E4DB);
  static const Color text = Color(0xFF2D2D2D);
  static const Color secondaryText = Color(0xFF8E8E8E);
  static const Color warning = Color(0xFFF97316);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: background,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: text,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: text,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: text,
          fontSize: 14,
        ),
        labelSmall: TextStyle(
          color: secondaryText,
          fontSize: 12,
        ),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFF2F2F2)),
        ),
      ),
    );
  }
}
