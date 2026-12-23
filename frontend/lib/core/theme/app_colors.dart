import 'package:flutter/material.dart';

/// Central color palette extracted pixel-faithfully from the Stitch design tokens.
abstract final class AppColors {
  // Brand & Semantic Status
  static const Color success = Color(0xFF15803D);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color onSuccessContainer = Color(0xFF14532D);

  static const Color warning = Color(0xFFB45309);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF78350F);

  // Light Theme (Primary Stitch Theme)
  static const Color primary = Color(0xFF001835);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF0F2D52);
  static const Color onPrimaryContainer = Color(0xFFD5E3FF);

  static const Color secondary = Color(0xFFA73A00);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFD651E);
  static const Color onSecondaryContainer = Color(0xFF2E2E2E);

  static const Color tertiary = Color(0xFF291300);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF472400);
  static const Color onTertiaryContainer = Color(0xFFFFDCC1);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color background = Color(0xFFF4F6FA);
  static const Color onBackground = Color(0xFF1A1C1E);
  static const Color surface = Color(0xFFFAF9FC);
  static const Color surfaceDim = Color(0xFFDAD9DD);
  static const Color surfaceBright = Color(0xFFFAF9FC);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF4F3F7);
  static const Color surfaceContainer = Color(0xFFEFEDF1);
  static const Color surfaceContainerHigh = Color(0xFFE9E7EB);
  static const Color surfaceContainerHighest = Color(0xFFE3E2E6);
  static const Color onSurface = Color(0xFF1A1C1E);
  static const Color surfaceVariant = Color(0xFFE0E2EB);
  static const Color onSurfaceVariant = Color(0xFF43474E);

  static const Color outline = Color(0xFF74777F);
  static const Color outlineVariant = Color(0xFFC4C6CF);
  static const Color inverseSurface = Color(0xFF2F3033);
  static const Color inverseOnSurface = Color(0xFFF1F0F4);
  static const Color inversePrimary = Color(0xFFADC8F5);
  static const Color shadow = Color(0xFF0F2D52);
  static const Color scrim = Color(0xFF000000);

  // Dark Theme Tokens (from Stitch config)
  static const Color darkPrimary = Color(0xFFADC8F5);
  static const Color darkOnPrimary = Color(0xFF143156);
  static const Color darkPrimaryContainer = Color(0xFF0F2D52);
  static const Color darkOnPrimaryContainer = Color(0xFFD5E3FF);
  static const Color darkSecondary = Color(0xFFFFB599);
  static const Color darkOnSecondary = Color(0xFF5A1C00);
  static const Color darkSecondaryContainer = Color(0xFFF66018);
  static const Color darkOnSecondaryContainer = Color(0xFF2A2A2A);
  static const Color darkBackground = Color(0xFF121316);
  static const Color darkOnBackground = Color(0xFFE3E2E6);
  static const Color darkSurface = Color(0xFF121316);
  static const Color darkSurfaceContainerLowest = Color(0xFF0D0E11);
  static const Color darkSurfaceContainerLow = Color(0xFF1A1C1E);
  static const Color darkSurfaceContainer = Color(0xFF1E2022);
  static const Color darkSurfaceContainerHigh = Color(0xFF292A2D);
  static const Color darkSurfaceContainerHighest = Color(0xFF343538);
  static const Color darkOnSurface = Color(0xFFE3E2E6);
  static const Color darkOnSurfaceVariant = Color(0xFFC4C6CF);
  static const Color darkOutline = Color(0xFF8E9199);
  static const Color darkOutlineVariant = Color(0xFF43474E);
}
