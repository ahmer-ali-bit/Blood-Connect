import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand Colors
  // Extracted from the supplied BloodConnect reference artwork.
  static const Color primaryRed = Color(0xFFD20B12);
  static const Color darkRed = Color(0xFFA7070C);
  static const Color primaryNavy = Color(0xFF062D69);

  // Backgrounds & Surfaces
  static const Color backgroundWhite = Color(
    0xFFFFFFFF,
  ); // Cards, Bottom Nav, Containers
  // Deliberately blue-tinted so the brand theme is visible behind white cards.
  static const Color backgroundOffWhite = Color(0xFFE7F0FC);

  // Tints & Highlights
  static const Color lightRed = Color(0xFFFFECEC);
  static const Color lightNavy = Color(0xFFD8E7FA);

  // Text Colors
  static const Color textPrimary = Color(0xFF062D69);
  static const Color textSecondary = Color(0xFF536A8A);
  static const Color navigationInactive = Color(0xFFB7C9E5);

  // Borders & Dividers
  static const Color borderGrey = Color(0xFFDCE5EF);

  // Status Colors
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);

  // Specific Badges
  static const Color urgentBg = Color(0xFFFEE2E2);
  static const Color urgentText = Color(0xFFEF4444);
  static const Color availableBg = Color(0xFFD1FAE5);
  static const Color availableText = Color(0xFF059669);
}
