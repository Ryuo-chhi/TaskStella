import 'package:flutter/animation.dart';

/// Central spacing, layout, radius, motion, and accessibility constants.
///
/// Widgets must read all dimensional values from [AppTokens] instead of
/// hard-coding pixel numbers.
abstract final class AppTokens {
  // 8-point spacing scale.
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space18 = 18.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;

  // Layout spacing.
  static const double screenPadding = 20.0;
  static const double cardPadding = 20.0;
  static const double sectionGap = 28.0;

  // Corner radii.
  static const double radiusInput = 20.0;
  static const double radiusCard = 28.0;
  static const double radiusHero = 32.0;
  static const double radiusSheet = 32.0;
  static const double radiusPill = 999.0;

  // Motion.
  static const Duration durationMotion = Duration(milliseconds: 300);
  static const Duration durationMotionShort = Duration(milliseconds: 250);
  static const Duration durationMotionLong = Duration(milliseconds: 1000);
  static const Curve curveMotion = Curves.easeInOut;

  // Accessibility minimums.
  static const double minTouchTarget = 48.0;
  static const double minFontSize = 12.0;
}
