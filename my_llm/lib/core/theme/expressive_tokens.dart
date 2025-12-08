import 'package:flutter/material.dart';

/// M3 Expressive corner radii (larger than standard M3)
abstract class M3ERadius {
  static const double extraSmall = 8;
  static const double small = 12;
  static const double medium = 20;
  static const double large = 28;
  static const double extraLarge = 36;
  static const double full = 1000; // Pill shape
}

/// M3 Expressive motion (spring-based, more dynamic)
abstract class M3EMotion {
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration long = Duration(milliseconds: 500);
  static const Duration extraLong = Duration(milliseconds: 700);

  // Spring curves for expressive feel
  static const Curve expressiveDecelerate = Curves.easeOutBack;
  static const Curve expressiveAccelerate = Curves.easeInBack;
  static const Curve expressiveStandard = Curves.easeInOutCubicEmphasized;
}

/// M3 Expressive spacing
abstract class M3ESpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// M3 Expressive elevation
abstract class M3EElevation {
  static const double level0 = 0;
  static const double level1 = 1;
  static const double level2 = 3;
  static const double level3 = 6;
  static const double level4 = 8;
  static const double level5 = 12;
}
