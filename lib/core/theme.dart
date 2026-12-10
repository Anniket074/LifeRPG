import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- Obsidian Odyssey Color Palette ---
  // Backgrounds / Surfaces
  static const Color background = Color(0xFF111317); // base deep void
  static const Color surfaceContainerLow =
      Color(0xFF1A1C20); // Layer 1 (primary regions)
  static const Color surfaceContainerHigh =
      Color(0xFF282A2E); // Layer 2 (cards/elevated)
  static const Color surfaceContainerHighest =
      Color(0xFF333539); // Layer 3 (hover states)
  static const Color surfaceContainerLowest = Color(0xFF0C0E12); // Recessed

  // Accents
  static const Color primary = Color(0xFFD0BCFF);
  static const Color primaryContainer = Color(0xFF7645E0);
  static const Color onPrimary = Color(0xFF3C0091);

  static const Color secondary = Color(0xFF4EDEA3);
  static const Color secondaryContainer = Color(0xFF00A572); // Success

  static const Color tertiary = Color(0xFFFFB95F);
  static const Color tertiaryContainer = Color(0xFF905B00); // Progress Chips
  static const Color onTertiaryContainer = Color(0xFFFFE1C0);

  // Text & Lines
  static const Color onSurface = Color(0xFFE2E2E8); // No pure white
  static const Color onSurfaceVariant = Color(0xFFA1A1AA);
  static const Color outlineVariant = Color(0xFF4A4455); // Ghost border
  static const Color outline = Color(0xFF52525B); // Generic outline
  static const Color primaryFixed = Color(0xFFE9DDFF);
  static const Color tertiaryFixedDim = Color(0xFFFFB95F);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        primaryContainer: primaryContainer,
        secondary: secondary,
        secondaryContainer: secondaryContainer,
        tertiary: tertiary,
        tertiaryContainer: tertiaryContainer,
        surface: background,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceContainerHighest,
        surfaceContainerLowest: surfaceContainerLowest,
        error: Color(0xFFFFB4AB),
        onSurface: onSurface,
        outlineVariant: outlineVariant,
      ),
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.manrope(
            color: onSurface,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.02),
        displayMedium: GoogleFonts.manrope(
            color: onSurface,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.02),
        displaySmall: GoogleFonts.manrope(
            color: onSurface,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.02),
        headlineLarge:
            GoogleFonts.manrope(color: onSurface, fontWeight: FontWeight.w700),
        titleLarge:
            GoogleFonts.manrope(color: onSurface, fontWeight: FontWeight.w600),
        titleMedium:
            GoogleFonts.manrope(color: onSurface, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: onSurface),
        bodyMedium: GoogleFonts.inter(color: onSurface.withOpacity(0.85)),
        bodySmall: GoogleFonts.inter(color: onSurface.withOpacity(0.7)),
        labelLarge:
            GoogleFonts.inter(color: onSurface, fontWeight: FontWeight.w600),
        labelMedium:
            GoogleFonts.inter(color: onSurface, fontWeight: FontWeight.w500),
        labelSmall:
            GoogleFonts.inter(color: onSurface, fontWeight: FontWeight.w500),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerHigh,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(48)), // 'xl' rounding
        elevation:
            0, // No default structural elevation, relies on tonal/ambient
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: onSurface),
        titleTextStyle: GoogleFonts.manrope(
            color: onSurface, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryContainer,
          foregroundColor: onPrimary,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9999)), // 'full' pill
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          elevation: 0,
          textStyle:
              GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryContainer,
        foregroundColor: onPrimary,
      ),
    );
  }
}
