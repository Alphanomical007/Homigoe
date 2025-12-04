import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design_tokens.dart';

/// Cupertino-first design system for Homigoe.
///
/// This theme aligns with Apple's Human Interface Guidelines by delivering:
/// - A light-mode primary experience with subtle frosted surfaces.
/// - Native Cupertino colors for backgrounds, fills, text, and separators.
/// - Typography based on the SF Pro family with graceful fallbacks.
/// - iOS push/pop navigation via [CupertinoPageRoute].
/// - Built-in haptic feedback hooks for every primary interaction.
/// Semantic color palette mapping to DesignTokens.
class HomigoeColors {
  HomigoeColors._();
  static const Color primaryAccent = DesignTokens.primary;
  static const Color background = DesignTokens.background;
  static const Color frostedSurface = DesignTokens.surface;
  static const Color primaryText = DesignTokens.textHigh;
  static const Color secondaryText = DesignTokens.textMedium;
  static const Color fill = DesignTokens.surface;
  static const Color separator = Color(0xFFE5E7EB);
  static const Color destructiveRed = DesignTokens.error;
  static const Color surface = DesignTokens.surface;
}

/// Typography system mapping to DesignTokens.
class HomigoeTypography {
  HomigoeTypography._();
  static const TextStyle largeTitle = DesignTokens.displayLarge;
  static const TextStyle headline = DesignTokens.titleLarge;
  static const TextStyle body = DesignTokens.body;
  static const TextStyle subHeadline = DesignTokens.bodyMedium;
  static const TextStyle footnote = DesignTokens.caption;
  static const TextStyle caption1 = DesignTokens.caption;
  
  static TextTheme get textTheme => const TextTheme(
    displayLarge: DesignTokens.displayLarge,
    titleLarge: DesignTokens.titleLarge,
    bodyLarge: DesignTokens.body,
    bodyMedium: DesignTokens.bodyMedium,
    labelSmall: DesignTokens.caption,
  );
}

class HomigoeTheme {
  HomigoeTheme._();

  /// Light-mode Cupertino theme emphasizing clarity and depth.
  static final CupertinoThemeData light = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: HomigoeColors.primaryAccent,
    primaryContrastingColor: CupertinoColors.white,
    scaffoldBackgroundColor: HomigoeColors.background,
    barBackgroundColor: HomigoeColors.frostedSurface,
  );

  /// Creates a native iOS page transition for navigation flows.
  static CupertinoPageRoute<T> pageRoute<T>({
    required WidgetBuilder builder,
    RouteSettings? settings,
    String? title,
    bool fullscreenDialog = false,
  }) {
    return CupertinoPageRoute<T>(
      builder: builder,
      settings: settings,
      title: title,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Cupertino navigation bar with large/small title interpolation.
  static HomigoeNavigationBar navigationBar({
    required String title,
    Widget? leading,
    Widget? trailing,
    String? previousPageTitle,
    VoidCallback? onTrailingTap,
  }) {
    return HomigoeNavigationBar(
      largeTitle: title,
      leading: leading,
      trailing: trailing,
      previousPageTitle: previousPageTitle,
      onTrailingTap: onTrailingTap,
    );
  }

  /// Bridge ThemeData so existing Material widgets inherit Cupertino tokens.
  static ThemeData get lightTheme {
    final Color primary = HomigoeColors.primaryAccent;
    final Color surface = HomigoeColors.surface;
    final Color background = HomigoeColors.background;
    final Color onPrimary = CupertinoColors.white;
    final Color onSurface = HomigoeColors.primaryText;
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      cupertinoOverrideTheme: light,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.light(
        primary: primary,
        onPrimary: onPrimary,
        secondary: primary,
        onSecondary: onPrimary,
        surface: surface,
        onSurface: onSurface,
        error: HomigoeColors.destructiveRed,
        onError: CupertinoColors.white,
      ),
    );
  }
}

/// Centralized haptic feedback controller.
class HomigoeHaptics {
  HomigoeHaptics._();

  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
  }

  static Future<void> mediumImpact() async {
    await HapticFeedback.mediumImpact();
  }

  static Future<void> heavyImpact() async {
    await HapticFeedback.heavyImpact();
  }

  static Future<void> selectionChanged() async {
    await HapticFeedback.selectionClick();
  }

  static Future<void> vibrate() async {
    await HapticFeedback.vibrate();
  }
}

/// Frosted glass surface effect.
class HomigoeFrostedSurface extends StatelessWidget {
  const HomigoeFrostedSurface({
    super.key,
    required this.child,
    this.opacity = 0.85,
    this.blurSigma = 20.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double opacity;
  final double blurSigma;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final Color resolvedBackground = CupertinoDynamicColor.resolve(
      HomigoeColors.frostedSurface,
      context,
    ).withValues(alpha: opacity);

    final Color borderColor = CupertinoDynamicColor.resolve(
      HomigoeColors.separator,
      context,
    ).withValues(alpha: 0.35);

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: resolvedBackground,
            borderRadius: BorderRadius.zero,
            border: Border.all(color: borderColor, width: 0.6),
          ),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Sliver navigation bar with frosted translucency and automatic haptics.
class HomigoeNavigationBar extends StatelessWidget {
  const HomigoeNavigationBar({
    super.key,
    required this.largeTitle,
    this.leading,
    this.trailing,
    this.previousPageTitle,
    this.onTrailingTap,
  });

  final String largeTitle;
  final Widget? leading;
  final Widget? trailing;
  final String? previousPageTitle;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final Widget? wrappedTrailing = trailing == null
        ? null
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              await HomigoeHaptics.lightImpact();
              onTrailingTap?.call();
            },
            child: trailing,
          );

    return CupertinoSliverNavigationBar(
      largeTitle: Text(largeTitle, style: HomigoeTypography.largeTitle),
      previousPageTitle: previousPageTitle,
      leading: leading,
      trailing: wrappedTrailing,
      border: const Border(
        bottom: BorderSide(color: CupertinoColors.separator, width: 0.4),
      ),
      backgroundColor: CupertinoDynamicColor.resolve(
        HomigoeColors.frostedSurface,
        context,
      ),
    );
  }
}

/// Cupertino primary button with default Homigoe styling and haptics.
class HomigoePrimaryButton extends StatelessWidget {
  const HomigoePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
  });

  final String label;
  final VoidCallback onPressed;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton.filled(
      padding: padding,
      borderRadius: BorderRadius.circular(14),
      onPressed: () async {
        await HomigoeHaptics.lightImpact();
        onPressed();
      },
      child: Text(label, style: HomigoeTypography.headline.copyWith(color: CupertinoColors.white)),
    );
  }
}

/// Cupertino list tile wrapper that automatically applies haptic feedback.
class HomigoeListTile extends StatelessWidget {
  const HomigoeListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color divider = CupertinoDynamicColor.resolve(
      HomigoeColors.separator,
      context,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        await HomigoeHaptics.selectionChanged();
        onTap?.call();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: divider, width: 0.6)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 14),

            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: HomigoeTypography.body),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: HomigoeTypography.caption1.copyWith(
                          color: HomigoeColors.secondaryText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 14),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Provides a frosted modal sheet scaffold aligning with glassmorphic guidance.
class HomigoeModalSheet extends StatelessWidget {
  const HomigoeModalSheet({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HomigoeFrostedSurface(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: SafeArea(top: false, child: child),
    );
  }
}

/// Convenience extension to simplify applying the Homigoe Cupertino theme.
extension HomigoeCupertinoTheme on BuildContext {
  CupertinoThemeData get homigoeTheme => CupertinoTheme.of(this);
  TextStyle get homigoeLargeTitle => HomigoeTypography.largeTitle;
  TextStyle get homigoeBody => HomigoeTypography.body;
  TextStyle get homigoeFootnote => HomigoeTypography.footnote;

  Color get homigoePrimaryText => CupertinoDynamicColor.resolve(
        HomigoeColors.primaryText,
        this,
      );

  Color get homigoeSecondaryText => CupertinoDynamicColor.resolve(
        HomigoeColors.secondaryText,
        this,
      );

  Color get homigoeFill => CupertinoDynamicColor.resolve(
        HomigoeColors.fill,
        this,
      );
}