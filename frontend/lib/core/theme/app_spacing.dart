import 'package:flutter/material.dart';

/// Spacing & corner radius tokens extracted from Stitch Tailwind config.
abstract final class AppSpacing {
  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 12.0;
  static const double gutterLg = 16.0;
  static const double gutterXl = 24.0;
  static const double section = 28.0;
  static const double pageMargin = 16.0;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pageMargin,
    vertical: gutterLg,
  );
}

abstract final class AppRadius {
  static const double sm = 8.0;
  static const double defaultRadius = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double full = 9999.0;

  static final BorderRadius smAll = BorderRadius.circular(sm);
  static final BorderRadius defaultAll = BorderRadius.circular(defaultRadius);
  static final BorderRadius mdAll = BorderRadius.circular(md);
  static final BorderRadius lgAll = BorderRadius.circular(lg);
  static final BorderRadius xlAll = BorderRadius.circular(xl);
  static final BorderRadius fullAll = BorderRadius.circular(full);
}
