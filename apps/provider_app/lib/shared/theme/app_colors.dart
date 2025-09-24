import 'package:flutter/material.dart';

/// Homigo app color scheme for consistent theming
/// Using professional teal primary with warm amber accent
class AppColors {
  // Primary Colors - Professional Teal
  static const Color primary = Color(0xFF008080); // Teal - trust and professionalism
  static const Color primaryLight = Color(0xFF4DB6AC); // Light teal
  static const Color primaryDark = Color(0xFF00695C); // Dark teal
  
  // Secondary/Accent Colors - Warm Amber
  static const Color accent = Color(0xFFFFBF00); // Amber - warmth and energy
  static const Color accentLight = Color(0xFFFFD54F); // Light amber
  static const Color accentDark = Color(0xFFFF8F00); // Dark amber
  
  // Legacy secondary for backward compatibility
  static const Color secondary = Color(0xFFFFBF00); // Same as accent
  static const Color secondaryLight = Color(0xFFFFD54F);
  static const Color secondaryDark = Color(0xFFFF8F00);
  
  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFBF00); // Using accent color for warnings
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF008080); // Using primary color for info
  
  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color greyLight = Color(0xFFF5F5F5); // Light grey for backgrounds
  static const Color greyMedium = Color(0xFFE0E0E0);
  static const Color greyDark = Color(0xFF424242);
  
  // Text Colors - Dark Graphite
  static const Color textPrimary = Color(0xFF2C2C2C); // Dark graphite
  static const Color textSecondary = Color(0xFF6C6C6C);
  static const Color textDisabled = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFF2C2C2C); // Dark text on amber
  
  // Background Colors
  static const Color background = Color(0xFFF5F5F5); // Light grey background
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  
  // Border Colors
  static const Color border = Color(0xFFE0E0E0); // Subtle light grey border
  static const Color borderFocused = Color(0xFF008080); // Primary color for focused states
  static const Color divider = Color(0xFFE0E0E0);
}