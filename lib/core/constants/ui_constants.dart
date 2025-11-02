import 'package:flutter/widgets.dart';

/// Centralized UI constants for spacing, radii, and sizes to avoid magic numbers
class UiConstants {
  // Radii
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 20;

  // Icon sizes
  static const double iconSizeSm = 16;
  static const double iconSizeMd = 20;
  static const double iconSizeLg = 24;

  // Component sizes
  static const double inputHeight = 50;

  // Slider
  static const int sliderDivisions = 100;

  // Spacing
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingXl = 24;

  // Charts (responsive defaults)
  /// Occupy ~92% of screen width for charts that should take majority of view
  static const double chartWidthRatio = 0.92;

  /// Cap chart width on very large screens
  static const double chartMaxWidth = 1080;

  /// Default aspect ratio for the portfolio chart (keeps visual parity with prior 370x230)
  static const double portfolioChartAspect = 370 / 230;
}

/// Common gaps to use as vertical/horizontal spacers
class Gaps {
  static const gap4 = SizedBox(height: 4);
  static const gap8 = SizedBox(height: 8);
  static const gap12 = SizedBox(height: 12);
  static const gap16 = SizedBox(height: 16);
  static const gap24 = SizedBox(height: 24);

  static const gapW4 = SizedBox(width: 4);
  static const gapW8 = SizedBox(width: 8);
  static const gapW12 = SizedBox(width: 12);
  static const gapW16 = SizedBox(width: 16);
}
