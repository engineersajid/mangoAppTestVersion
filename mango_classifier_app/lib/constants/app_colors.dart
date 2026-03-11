import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFFF57C00); // Mango orange
  static const Color primaryDark = Color(0xFFE65100); // Darker mango orange
  static const Color secondary = Color(0xFF4CAF50); // Fresh green

  // Background colors
  static const Color backgroundLight = Color(0xFFFAFAFA); // Off-white
  static const Color backgroundDark = Color(0xFF121212); // Near-black

  // Surface colors
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1E1E1E);

  // Text colors
  static const Color textLight = Color(0xFF333333); // Dark gray
  static const Color textDark = Colors.white;
  static const Color textSecondaryLight = Color(0xFF666666);
  static const Color textSecondaryDark = Color(0xFFB3B3B3);

  // Status colors
  static const Color error = Color(0xFFD32F2F); // Error red
  static const Color success = Color(0xFF388E3C); // Success green
  static const Color warning = Color(0xFFF57C00); // Warning orange

  // Interactive elements
  static const Color buttonLight = Color(0xFFF57C00);
  static const Color buttonDark = Color(0xFFFB8C00);
  static const Color disabledLight = Color(0xFFCCCCCC);
  static const Color disabledDark = Color(0xFF4D4D4D);

  // Theme switch specific
  static const Color themeSwitchActiveLight = Color(0xFF4CAF50);
  static const Color themeSwitchActiveDark = Color(0xFF81C784);
  static const Color themeSwitchInactive = Color(0xFF9E9E9E);

  // Confidence indicator colors
  static const Color highConfidence = Color(0xFF4CAF50); // >75%
  static const Color mediumConfidence = Color(0xFFFFC107); // 50-75%
  static const Color lowConfidence = Color(0xFFF44336); // <50%

  // Image overlay
  static const Color imageOverlayLight = Color(0x22000000);
  static const Color imageOverlayDark = Color(0x44FFFFFF);
}
