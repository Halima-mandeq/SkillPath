import 'package:flutter/material.dart';

class AppSizes {
  // Border Radii
  static const double radiusSm = 6.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 12.0;

  static BorderRadius get borderSm => BorderRadius.circular(radiusSm);
  static BorderRadius get borderMd => BorderRadius.circular(radiusMd);
  static BorderRadius get borderLg => BorderRadius.circular(radiusLg);

  // Spacing & Margins
  static const double spXS = 4.0;
  static const double spSm = 8.0;
  static const double spMd = 16.0;
  static const double spLg = 24.0;
  static const double spXL = 32.0;

  // Pre-configured padding sets
  static const EdgeInsets padSm = EdgeInsets.all(spSm);
  static const EdgeInsets padMd = EdgeInsets.all(spMd);
  static const EdgeInsets padLg = EdgeInsets.all(spLg);

  static const EdgeInsets padSymH = EdgeInsets.symmetric(horizontal: spMd);
  static const EdgeInsets padSymV = EdgeInsets.symmetric(vertical: spMd);
  static const EdgeInsets padSymHSm = EdgeInsets.symmetric(horizontal: spSm);
  static const EdgeInsets padSymVSm = EdgeInsets.symmetric(vertical: spSm);
}
