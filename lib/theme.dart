import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors
  static const Color primary = Color(0xFF53DDFC);
  static const Color primaryContainer = Color(0xFF21BEDC);
  static const Color onPrimary = Color(0xFF004B58);
  static const Color onPrimaryContainer = Color(0xFF00343E);

  static const Color secondary = Color(0xFFAC8AFF);
  static const Color secondaryContainer = Color(0xFF5516BE);
  static const Color onSecondary = Color(0xFF280067);
  static const Color onSecondaryContainer = Color(0xFFD9C8FF);

  static const Color tertiary = Color(0xFF9BFFCE);
  static const Color tertiaryContainer = Color(0xFF69F6B8);
  static const Color onTertiary = Color(0xFF006443);
  static const Color onTertiaryContainer = Color(0xFF005A3C);

  static const Color error = Color(0xFFFF716C);
  static const Color errorContainer = Color(0xFF9F0519);
  static const Color onError = Color(0xFF490006);
  static const Color onErrorContainer = Color(0xFFFFA8A3);

  // Surface Colors
  static const Color surface = Color(0xFF060E20);
  static const Color surfaceDim = Color(0xFF060E20);
  static const Color surfaceBright = Color(0xFF1F2B49);

  static const Color surfaceContainerLowest = Color(0xFF000000);
  static const Color surfaceContainerLow = Color(0xFF091328);
  static const Color surfaceContainer = Color(0xFF0F1930);
  static const Color surfaceContainerHigh = Color(0xFF141F38);
  static const Color surfaceContainerHighest = Color(0xFF192540);

  static const Color surfaceVariant = Color(0xFF192540);
  static const Color onSurface = Color(0xFFDEE5FF);
  static const Color onSurfaceVariant = Color(0xFFA3AAC4);
  static const Color outline = Color(0xFF6D758C);
  static const Color outlineVariant = Color(0xFF40485D);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: onSurface,
        surfaceContainerHighest: surfaceVariant,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
      ),
      scaffoldBackgroundColor: surface,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme)
          .copyWith(
            displayLarge: GoogleFonts.inter(color: onSurface),
            displayMedium: GoogleFonts.inter(color: onSurface),
            displaySmall: GoogleFonts.inter(color: onSurface),
            headlineLarge: GoogleFonts.inter(color: onSurface),
            headlineMedium: GoogleFonts.inter(color: onSurface),
            headlineSmall: GoogleFonts.inter(color: onSurface),
            titleLarge: GoogleFonts.inter(color: onSurface),
            titleMedium: GoogleFonts.inter(color: onSurface),
            titleSmall: GoogleFonts.inter(color: onSurface),
            bodyLarge: GoogleFonts.inter(color: onSurface),
            bodyMedium: GoogleFonts.inter(color: onSurface),
            bodySmall: GoogleFonts.inter(color: onSurfaceVariant),
            labelLarge: GoogleFonts.inter(color: onSurface),
            labelMedium: GoogleFonts.inter(color: onSurfaceVariant),
            labelSmall: GoogleFonts.inter(color: onSurfaceVariant),
          ),
      iconTheme: const IconThemeData(color: onSurface),
    );
  }
}
