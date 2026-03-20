import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF6C63FF); // electric indigo
  static const Color accent = Color(0xFF00D4AA); // mint green
  static const Color warning = Color(0xFFFF6B6B); // coral red
  static const Color background = Color(0xFF0F0F14); // near-black
  static const Color surface = Color(0xFF1A1A24); // dark card
  static const Color surfaceElevated = Color(0xFF22223A);
  static const Color textPrimary = Color(0xFFF0EFFF);
  static const Color textSecondary = Color(0xFF8B8AAE);
  static const Color amber = Color(0xFFFFB300); // Amber 600

  static ThemeData get darkTheme {
    final baseTextTheme = Typography.material2021().white;

    final TextTheme customTextTheme = baseTextTheme.copyWith(
      displayLarge: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.bold,
      ),
      displaySmall: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.bold,
      ),
      headlineLarge: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.w500,
      ),
      titleSmall: GoogleFonts.dmSans(
        color: textPrimary,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: GoogleFonts.inter(
        color: textPrimary,
      ),
      bodyMedium: GoogleFonts.inter(
        color: textPrimary,
      ),
      bodySmall: GoogleFonts.inter(
        color: textSecondary,
      ),
      labelLarge: GoogleFonts.inter(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: GoogleFonts.inter(
        color: textSecondary,
      ),
      labelSmall: GoogleFonts.inter(
        color: textSecondary,
      ),
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        error: warning,
        surface: surface,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onError: Colors.white,
        onSurface: textPrimary,
      ),
      textTheme: customTextTheme,
      cardTheme: CardThemeData(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: primary, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: GoogleFonts.inter(color: textSecondary),
        labelStyle: GoogleFonts.inter(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: warning, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
