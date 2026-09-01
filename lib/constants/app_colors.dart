import 'package:flutter/material.dart';

class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // 🔴 Primary Brand Colors
  static const Color primaryRed = Color(
    0xFFD3101B,
  ); // Main Red (Buttons, Active Icons, Logo)
  static const Color lightRed = Color(
    0xFFFDE8E8,
  ); // Soft Pinkish Red (Selected Chips, Light Badges)
  static const Color darkRed = Color(0xFF9B0C13); // Pressed/Hover state Red

  // ⚪ Background Colors
  static const Color backgroundWhite = Color(
    0xFFFFFFFF,
  ); // Pure White Background
  static const Color backgroundOffWhite = Color(
    0xFFFAFAFA,
  ); // Light Greyish Background
  static const Color cardBackground = Color(0xFFFFFFFF); // Card BG

  // 🖤 Text Colors
  static const Color textPrimary = Color(
    0xFF111827,
  ); // Main Headings & Titles (Dark)
  static const Color textSecondary = Color(
    0xFF6B7280,
  ); // Subtitles, Distances, Info Text (Muted Grey)
  static const Color textHint = Color(0xFF9CA3AF); // Placeholder/Hint Text
  static const Color textWhite = Color(0xFFFFFFFF); // White Text on Red Buttons

  // 🌫️ Border & Divider Colors
  static const Color borderGrey = Color(
    0xFFE5E7EB,
  ); // Input Fields & Cards Outline
  static const Color dividerGrey = Color(0xFFF3F4F6); // Light Dividers

  // 🏷️ Status Badges Colors
  // 1. Urgent Badge
  static const Color urgentBg = Color(0xFFFDE8E8);
  static const Color urgentText = Color(0xFFD3101B);

  // 2. Available / Normal Badge (Green)
  static const Color availableBg = Color(0xFFDCFCE7);
  static const Color availableText = Color(0xFF16A34A);

  // 3. Normal Status Badge (Greyish)
  static const Color normalBg = Color(0xFFF3F4F6);
  static const Color normalText = Color(0xFF4B5563);

  // 🔵 Social Login Colors
  static const Color facebookBlue = Color(0xFF1877F2);

  // ☁️ Shadow Color
  static Color shadowColor = Colors.black.withValues(alpha: 0.05);
}
