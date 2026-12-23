import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography tokens extracted from Stitch Tailwind config:
/// - Display / Headline: Radio Canada Big
/// - Title / Body / Label: Alata (+ Devanagari system fallback)
/// - Mono: Spline Sans Mono
abstract final class AppTypography {
  static TextStyle get displayLg => GoogleFonts.radioCanadaBig(
    fontSize: 36,
    height: 42 / 36,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w700,
    color: AppColors.onBackground,
  );

  static TextStyle get displayLgMobile => GoogleFonts.radioCanadaBig(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w700,
    color: AppColors.onPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get headlineLg => GoogleFonts.radioCanadaBig(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  static TextStyle get headlineMd => GoogleFonts.radioCanadaBig(
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: 0,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  static TextStyle get titleLg => GoogleFonts.radioCanadaBig(
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  static TextStyle get titleMd => GoogleFonts.alata(
    fontSize: 16,
    height: 22 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle get bodyLg => GoogleFonts.alata(
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: AppColors.onBackground,
  );

  static TextStyle get bodyMd => GoogleFonts.alata(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle get labelLg => GoogleFonts.alata(
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle get labelMd => GoogleFonts.alata(
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle get labelSm => GoogleFonts.alata(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.3,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle get monoMd => GoogleFonts.splineSansMono(
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLg,
    displayMedium: displayLgMobile,
    headlineLarge: headlineLg,
    headlineMedium: headlineMd,
    titleLarge: titleLg,
    titleMedium: titleMd,
    bodyLarge: bodyLg,
    bodyMedium: bodyMd,
    labelLarge: labelLg,
    labelMedium: labelMd,
    labelSmall: labelSm,
  );
}
