import 'package:flutter/material.dart';

/// AppPadding holds spacing and padding constants used throughout the app.
class AppPadding {
  AppPadding._();

  static const double xs = 4.0;
  static const double s = 8.0;
  static const double m = 12.0;
  static const double l = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;

  // Standard edge insets
  static const EdgeInsets allXs = EdgeInsets.all(xs);
  static const EdgeInsets allS = EdgeInsets.all(s);
  static const EdgeInsets allM = EdgeInsets.all(m);
  static const EdgeInsets allL = EdgeInsets.all(l);
  static const EdgeInsets allXl = EdgeInsets.all(xl);

  static const EdgeInsets horizontalS = EdgeInsets.symmetric(horizontal: s);
  static const EdgeInsets horizontalM = EdgeInsets.symmetric(horizontal: m);
  static const EdgeInsets horizontalL = EdgeInsets.symmetric(horizontal: l);
  static const EdgeInsets horizontalXl = EdgeInsets.symmetric(horizontal: xl);

  static const EdgeInsets verticalS = EdgeInsets.symmetric(vertical: s);
  static const EdgeInsets verticalM = EdgeInsets.symmetric(vertical: m);
  static const EdgeInsets verticalL = EdgeInsets.symmetric(vertical: l);
  static const EdgeInsets verticalXl = EdgeInsets.symmetric(vertical: xl);
}

/// AppRadius holds border radius constants.
class AppRadius {
  AppRadius._();

  static const double xs = 4.0;
  static const double s = 8.0;
  static const double m = 12.0;
  static const double l = 16.0;
  static const double xl = 24.0;
  static const double rounded = 999.0;

  // Design-specific radii
  static const double sheet = 24.0;
  static const double card = 16.0;
  static const double button = 12.0;
  static const double iconContainer = 10.0;

  static const Radius radiusXs = Radius.circular(xs);
  static const Radius radiusS = Radius.circular(s);
  static const Radius radiusM = Radius.circular(m);
  static const Radius radiusL = Radius.circular(l);
  static const Radius radiusXl = Radius.circular(xl);
  static const Radius radiusSheet = Radius.circular(sheet);
  static const Radius radiusCard = Radius.circular(card);
  static const Radius radiusButton = Radius.circular(button);
  static const Radius radiusIconContainer = Radius.circular(iconContainer);

  static final BorderRadius borderXs = BorderRadius.circular(xs);
  static final BorderRadius borderS = BorderRadius.circular(s);
  static final BorderRadius borderM = BorderRadius.circular(m);
  static final BorderRadius borderL = BorderRadius.circular(l);
  static final BorderRadius borderXl = BorderRadius.circular(xl);
  static final BorderRadius borderSheet = BorderRadius.circular(sheet);
  static final BorderRadius borderCard = BorderRadius.circular(card);
  static final BorderRadius borderButton = BorderRadius.circular(button);
  static final BorderRadius borderIconContainer = BorderRadius.circular(iconContainer);
  static final BorderRadius circular = BorderRadius.circular(rounded);
}

/// AppDuration holds animation durations.
class AppDuration {
  AppDuration._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
}

/// AppSize contains layout sizes, maximum width limits, and icon sizes.
class AppSize {
  AppSize._();

  // Layout thresholds
  static const double maxContentWidth = 1200.0;
  static const double mobileBreakPoint = 600.0;
  static const double tabletBreakPoint = 900.0;

  // Icon sizes
  static const double iconXs = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXl = 48.0;

  // Custom UI elements
  static const double appBarHeight = 56.0;
  static const double buttonHeight = 48.0;
  static const double cardElevation = 0.0;
}
