import 'package:flutter/material.dart';

import '../../shared/theme/design_tokens.dart';

/// Centralized spacing and padding constants following Material Design 8dp grid system.
///
/// Use these constants throughout the app for consistent spacing.
class AppSpacing {
  AppSpacing._();

  // ============================================
  // BASE SPACING VALUES (8dp grid)
  // ============================================

  /// Base grid unit – keep increments on a consistent rhythm
  static const double base = DesignTokens.spacing4;

  /// Ultra tight spacing - 2dp
  static const double xxxs = 2.0;

  /// Extra extra small spacing - 4dp (token alias)
  static const double xxs = base;

  /// Extra small spacing - 4dp
  static const double xs = base;

  /// Small spacing - 8dp
  static const double sm = DesignTokens.spacing8;

  /// Medium spacing - 16dp (most common)
  static const double md = DesignTokens.spacing16;

  /// Large spacing - 24dp
  static const double lg = DesignTokens.spacing24;

  /// Extra large spacing - 32dp
  static const double xl = DesignTokens.spacing32;

  /// Extra extra large spacing - 48dp
  static const double xxl = DesignTokens.spacing48;

  /// Section spacing - 64dp
  static const double xxxl = base * 16;

  // ============================================
  // EDGE INSETS - ALL SIDES
  // ============================================

  /// Padding xs - 4dp all sides
  static const EdgeInsets paddingXs = EdgeInsets.all(xs);

  /// Padding sm - 8dp all sides
  static const EdgeInsets paddingSm = EdgeInsets.all(sm);

  /// Padding md - 16dp all sides (most common)
  static const EdgeInsets paddingMd = EdgeInsets.all(md);

  /// Padding lg - 24dp all sides
  static const EdgeInsets paddingLg = EdgeInsets.all(lg);

  /// Padding xl - 32dp all sides
  static const EdgeInsets paddingXl = EdgeInsets.all(xl);

  /// Padding xxl - 48dp all sides
  static const EdgeInsets paddingXxl = EdgeInsets.all(xxl);

  // ============================================
  // EDGE INSETS - HORIZONTAL
  // ============================================

  /// Horizontal padding sm - 8dp
  static const EdgeInsets horizontalSm = EdgeInsets.symmetric(horizontal: sm);

  /// Horizontal padding md - 16dp
  static const EdgeInsets horizontalMd = EdgeInsets.symmetric(horizontal: md);

  /// Horizontal padding lg - 24dp
  static const EdgeInsets horizontalLg = EdgeInsets.symmetric(horizontal: lg);

  /// Horizontal padding xl - 32dp
  static const EdgeInsets horizontalXl = EdgeInsets.symmetric(horizontal: xl);

  // ============================================
  // EDGE INSETS - VERTICAL
  // ============================================

  /// Vertical padding sm - 8dp
  static const EdgeInsets verticalSm = EdgeInsets.symmetric(vertical: sm);

  /// Vertical padding md - 16dp
  static const EdgeInsets verticalMd = EdgeInsets.symmetric(vertical: md);

  /// Vertical padding lg - 24dp
  static const EdgeInsets verticalLg = EdgeInsets.symmetric(vertical: lg);

  /// Vertical padding xl - 32dp
  static const EdgeInsets verticalXl = EdgeInsets.symmetric(vertical: xl);

  // ============================================
  // COMMON PATTERNS
  // ============================================

  /// Page padding - 16dp horizontal, 24dp vertical
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: lg,
  );

  /// Page padding (roomy) - 24dp horizontal, 32dp vertical
  static const EdgeInsets pagePaddingWide = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: xl,
  );

  /// Section padding - 32dp horizontal, 32dp vertical
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(
    horizontal: xl,
    vertical: xl,
  );

  /// Card padding - 16dp all sides
  static const EdgeInsets cardPadding = EdgeInsets.all(md);

  /// Card margin - 16dp horizontal, 8dp vertical
  static const EdgeInsets cardMargin = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );

  /// Button padding large - 24dp horizontal, 14dp vertical
  static const EdgeInsets buttonLarge = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: 14.0,
  );

  /// Button padding medium - 16dp horizontal, 12dp vertical
  static const EdgeInsets buttonMedium = EdgeInsets.symmetric(
    horizontal: md,
    vertical: 12.0,
  );

  /// List tile padding - 16dp horizontal, 12dp vertical
  static const EdgeInsets listTilePadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: 12.0,
  );

  // ============================================
  // SIZED BOX GAPS
  // ============================================

  /// Gap xs - 4dp
  static const SizedBox gapXs = SizedBox(width: xs, height: xs);

  /// Gap sm - 8dp
  static const SizedBox gapSm = SizedBox(width: sm, height: sm);

  /// Gap md - 16dp
  static const SizedBox gapMd = SizedBox(width: md, height: md);

  /// Gap lg - 24dp
  static const SizedBox gapLg = SizedBox(width: lg, height: lg);

  /// Gap xl - 32dp
  static const SizedBox gapXl = SizedBox(width: xl, height: xl);

  /// Gap xxl - 48dp
  static const SizedBox gapXxl = SizedBox(width: xxl, height: xxl);

  /// Gap xxxl - 64dp
  static const SizedBox gapXxxl = SizedBox(width: xxxl, height: xxxl);

  /// Horizontal gap xs - 4dp width
  static const SizedBox hGapXs = SizedBox(width: xs);

  /// Horizontal gap sm - 8dp width
  static const SizedBox hGapSm = SizedBox(width: sm);

  /// Horizontal gap md - 16dp width
  static const SizedBox hGapMd = SizedBox(width: md);

  /// Horizontal gap lg - 24dp width
  static const SizedBox hGapLg = SizedBox(width: lg);

  /// Horizontal gap xl - 32dp width
  static const SizedBox hGapXl = SizedBox(width: xl);

  /// Horizontal gap xxl - 48dp width
  static const SizedBox hGapXxl = SizedBox(width: xxl);

  /// Vertical gap xs - 4dp height
  static const SizedBox vGapXs = SizedBox(height: xs);

  /// Vertical gap sm - 8dp height
  static const SizedBox vGapSm = SizedBox(height: sm);

  /// Vertical gap md - 16dp height
  static const SizedBox vGapMd = SizedBox(height: md);

  /// Vertical gap lg - 24dp height
  static const SizedBox vGapLg = SizedBox(height: lg);

  /// Vertical gap xl - 32dp height
  static const SizedBox vGapXl = SizedBox(height: xl);

  /// Vertical gap xxl - 48dp height
  static const SizedBox vGapXxl = SizedBox(height: xxl);

  /// Vertical gap xxxl - 64dp height
  static const SizedBox vGapXxxl = SizedBox(height: xxxl);

  // ============================================
  // BORDER RADIUS
  // ============================================

  /// Border radius xs - 4dp
  static const BorderRadius radiusXs = BorderRadius.all(Radius.circular(xs));

  /// Border radius sm - 8dp
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(sm));

  /// Border radius md - 12dp
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(12.0));

  /// Border radius lg - 16dp
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(md));

  /// Border radius xl - 20dp
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(20.0));

  /// Border radius xxl - 28dp (for search bars)
  static const BorderRadius radiusXxl = BorderRadius.all(Radius.circular(28.0));

  /// Border radius xxxl - 32dp (for hero surfaces)
  static const BorderRadius radiusXxxl = BorderRadius.all(
    Radius.circular(32.0),
  );

  /// Border radius full - circular
  static const BorderRadius radiusFull = BorderRadius.all(
    Radius.circular(999.0),
  );
}
