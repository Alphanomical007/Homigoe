import 'package:flutter/material.dart';

import '../../shared/theme/design_tokens.dart';

/// Extended color palette with status colors, gradients, and semantic colors.
///
/// Use these in addition to Theme.of(context).colorScheme for special cases.
class AppColors {
  AppColors._();

  // ============================================
  // BRAND COLORS (from existing theme)
  // ============================================

  /// Primary brand color - Vibrant blue
  static const Color primary = DesignTokens.primary;

  /// Secondary brand color - Complementary teal
  static const Color secondary = Color(0xFF00BCD4);

  /// Tertiary accent color - Green
  static const Color tertiary = Color(0xFF4CAF50);

  /// Error color - Red
  static const Color error = DesignTokens.error;

  // ============================================
  // SEMANTIC COLORS
  // ============================================

  /// Warning color - Orange
  static const Color warning = DesignTokens.warning;

  /// Success color - Green
  static const Color success = DesignTokens.success;

  /// Info color - Light blue
  static const Color info = DesignTokens.info;

  // ============================================
  // STATUS COLORS (for bookings, jobs)
  // ============================================

  /// Status: Pending/Waiting - Amber
  static const Color statusPending = warning;

  /// Status: Active/In Progress - Blue
  static const Color statusActive = primary;

  /// Status: Completed/Success - Green
  static const Color statusCompleted = success;

  /// Status: Cancelled/Failed - Red
  static const Color statusCancelled = error;

  /// Status: On Hold - Orange
  static const Color statusOnHold = warning;

  /// Status: Scheduled - Purple
  static const Color statusScheduled = Color(0xFF9C27B0);

  // ============================================
  // RATING COLORS
  // ============================================

  /// Star rating filled - Amber
  static const Color ratingStarFilled = Color(0xFFFFC107);

  /// Star rating empty - Light gray
  static const Color ratingStarEmpty = Color(0xFFE0E0E0);

  // ============================================
  // GRADIENT DEFINITIONS
  // ============================================

  /// Primary gradient - Blue gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Secondary gradient - Teal gradient
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Success gradient - Green gradient
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF4CAF50), Color(0xFF388E3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Shimmer gradient - For loading states
  static const LinearGradient shimmerGradient = LinearGradient(
    colors: [Color(0xFFEBEBF4), Color(0xFFF4F4F4), Color(0xFFEBEBF4)],
    stops: [0.1, 0.3, 0.4],
    begin: Alignment(-1.0, -0.3),
    end: Alignment(1.0, 0.3),
  );

  // ============================================
  // UTILITY COLORS
  // ============================================

  /// Semi-transparent overlay for modals
  static const Color overlay = Color(0x80000000);

  /// Shimmer base color
  static const Color shimmerBase = Color(0xFFE0E0E0);

  /// Shimmer highlight color
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // ============================================
  // LEGACY COMPATIBILITY COLORS
  // (Added for backward compatibility with old imports)
  // ============================================

  /// Background color - Light grey
  static const Color background = DesignTokens.background;

  /// Surface/Card background - White
  static const Color surface = DesignTokens.surface;
  static const Color cardBackground = Color(0xFFFFFFFF);

  /// Text colors
  static const Color textPrimary =
      DesignTokens.textHigh; // Dark graphite equivalent
  static const Color textSecondary = DesignTokens.textMedium;
  static const Color textDisabled = DesignTokens.textDisabled;
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFF2C2C2C);

  /// Neutral colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color greyLight = Color(0xFFF5F5F5);
  static const Color greyMedium = Color(0xFFE0E0E0);
  static const Color greyDark = Color(0xFF424242);

  /// Border colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderFocused = Color(
    0xFF2196F3,
  ); // Updated to match new primary
  static const Color divider = Color(0xFFE0E0E0);

  /// Accent color (legacy - use warning for amber color)
  static const Color accent = Color(0xFFFFBF00);
  static const Color accentLight = Color(0xFFFFD54F);
  static const Color accentDark = Color(0xFFFF8F00);

  /// Primary variants (legacy compatibility)
  static const Color primaryLight = Color(0xFF64B5F6);
  static const Color primaryDark = Color(0xFF1976D2);
}
