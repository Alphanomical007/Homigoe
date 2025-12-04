import 'package:flutter/material.dart';

import '../../shared/theme/design_tokens.dart';

/// Extended color palette with status colors, gradients, and semantic colors.
///
/// Use these tokens alongside `Theme.of(context).colorScheme` to keep the
/// customer app aligned with the refreshed Homigoe visual language.
class AppColors {
  AppColors._();

  // ============================================
  // BRAND COLORS
  // ============================================

  /// Primary brand color - Refined Homigoe blue
  static const Color primary = DesignTokens.primary;

  /// Secondary accent - Energetic aqua
  static const Color secondary = Color(0xFF00B8D9);

  /// Tertiary accent - Warm supporting hue
  static const Color tertiary = Color(0xFFFFB661);

  /// Error color - Functional red
  static const Color error = DesignTokens.error;

  /// Containers to soften primary surfaces
  static const Color primaryContainer = Color(0xFFE8EEFF);
  static const Color onPrimaryContainer = Color(0xFF102072);
  static const Color secondaryContainer = Color(0xFFD7F6FF);
  static const Color onSecondaryContainer = Color(0xFF003B43);
  static const Color tertiaryContainer = Color(0xFFFFF2E3);
  static const Color onTertiaryContainer = Color(0xFF4A2800);
  static const Color errorContainer = Color(0xFFFFE3E3);
  static const Color onErrorContainer = Color(0xFF7F1D1D);

  // ============================================
  // SEMANTIC COLORS
  // ============================================

  /// Warning color - Amber
  static const Color warning = DesignTokens.warning;

  /// Success color - Green
  static const Color success = DesignTokens.success;

  /// Info color - Sky blue
  static const Color info = DesignTokens.info;

  /// Containers for semantic feedback surfaces
  static const Color warningContainer = Color(0xFFFFF4E0);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color infoContainer = Color(0xFFE0F2FF);

  // ============================================
  // STATUS COLORS (for bookings, jobs)
  // ============================================

  /// Status: Pending/Waiting - Amber
  static const Color statusPending = warning;

  /// Status: Active/In Progress - Primary blue
  static const Color statusActive = primary;

  /// Status: Completed/Success - Green
  static const Color statusCompleted = success;

  /// Status: Cancelled/Failed - Red
  static const Color statusCancelled = error;

  /// Status: On Hold - Orange
  static const Color statusOnHold = warning;

  /// Status: Scheduled - Indigo
  static const Color statusScheduled = Color(0xFF6366F1);

  // ============================================
  // RATING COLORS
  // ============================================

  /// Star rating filled - Amber
  static const Color ratingStarFilled = Color(0xFFFBBF24);

  /// Star rating empty - Light gray
  static const Color ratingStarEmpty = Color(0xFFE4E7EC);

  // ============================================
  // GRADIENT DEFINITIONS
  // ============================================

  /// Primary gradient - Blue gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2B5BFF), Color(0xFF1E3BC8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Secondary gradient - Aqua gradient
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFF00B8D9), Color(0xFF0081A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Success gradient - Green gradient
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF0F7A36)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Shimmer gradient - For loading states
  static const LinearGradient shimmerGradient = LinearGradient(
    colors: [Color(0xFFF4F6FB), Color(0xFFFDFEFF), Color(0xFFF4F6FB)],
    stops: [0.1, 0.3, 0.4],
    begin: Alignment(-1.0, -0.3),
    end: Alignment(1.0, 0.3),
  );

  // ============================================
  // UTILITY COLORS
  // ============================================

  /// Semi-transparent overlay for modals
  static const Color overlay = Color(0xCC101828);

  /// Shimmer base color
  static const Color shimmerBase = Color(0xFFE4E7F2);

  /// Shimmer highlight color
  static const Color shimmerHighlight = Color(0xFFF7F9FF);

  /// Shadow tint for elevated elements
  static const Color shadow = Color(0x14101828);

  // ============================================
  // LEGACY COMPATIBILITY COLORS
  // (Added for backward compatibility with old imports)
  // ============================================

  /// Background color - Light neutral
  static const Color background = DesignTokens.background;

  /// Surface/Card background - White
  static const Color surface = DesignTokens.surface;
  static const Color cardBackground = Color(0xFFFFFFFF);

  /// Text colors
  static const Color textPrimary = DesignTokens.textHigh;
  static const Color textSecondary = DesignTokens.textMedium;
  static const Color textDisabled = DesignTokens.textDisabled;
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFF0F172A);

  /// Neutral colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF98A2B3);
  static const Color greyLight = Color(0xFFEFF2F9);
  static const Color greyMedium = Color(0xFFD0D5DD);
  static const Color greyDark = Color(0xFF1F2937);

  /// Border colors
  static const Color border = Color(0xFFE4E7EC);
  static const Color borderFocused = primary;
  static const Color divider = Color(0xFFE9EEF5);

  /// Accent color (legacy - use warning for amber color)
  static const Color accent = Color(0xFFF4B400);
  static const Color accentLight = Color(0xFFFFE08A);
  static const Color accentDark = Color(0xFFC47F00);

  /// Primary variants (legacy compatibility)
  static const Color primaryLight = Color(0xFFADC6FF);
  static const Color primaryDark = Color(0xFF1E3BC8);
}
