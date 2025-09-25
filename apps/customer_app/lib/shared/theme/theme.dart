import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
  show
    ColorScheme,
    CupertinoPageTransitionsBuilder,
    PageTransitionsTheme,
    TargetPlatform,
    TextTheme,
    ThemeData,
    Typography,
    VisualDensity;
import 'package:flutter/services.dart';
import 'package:haptic_feedback/haptic_feedback.dart' as hf;

/// Cupertino-first design system for Homigo.
///
/// This theme aligns with Apple's Human Interface Guidelines by delivering:
/// - A light-mode primary experience with subtle frosted surfaces.
/// - Native Cupertino colors for backgrounds, fills, text, and separators.
/// - Typography based on the SF Pro family with graceful fallbacks.
/// - iOS push/pop navigation via [CupertinoPageRoute].
/// - Built-in haptic feedback hooks for every primary interaction.
class HomigoTheme {
  HomigoTheme._();

  /// Light-mode Cupertino theme emphasizing clarity and depth.
  static final CupertinoThemeData light = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: HomigoColors.primaryAccent,
    primaryContrastingColor: CupertinoColors.white,
    scaffoldBackgroundColor: HomigoColors.background,
    barBackgroundColor: HomigoColors.frostedSurface,
    textTheme: HomigoTypography.textTheme,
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
  static HomigoNavigationBar navigationBar({
    required String title,
    Widget? leading,
    Widget? trailing,
    String? previousPageTitle,
    VoidCallback? onTrailingTap,
  }) {
    return HomigoNavigationBar(
      largeTitle: title,
      leading: leading,
      trailing: trailing,
      previousPageTitle: previousPageTitle,
      onTrailingTap: onTrailingTap,
    );
  }

  /// Bridge ThemeData so existing Material widgets inherit Cupertino tokens.
  static ThemeData get lightTheme {
    final Color primary = HomigoColors.primaryAccent.color;
    final Color surface = HomigoColors.surface.color;
    final Color background = HomigoColors.background.color;
    final Color onPrimary = CupertinoColors.white;
    final Color onSurface = HomigoColors.primaryText.color;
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
        error: CupertinoColors.systemRed.color,
        onError: CupertinoColors.white,
      ),
      typography: Typography.material2021(platform: TargetPlatform.iOS),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      textTheme: TextTheme(
        displayLarge: HomigoTypography.largeTitle,
        displayMedium: HomigoTypography.title1,
        displaySmall: HomigoTypography.title2,
        headlineMedium: HomigoTypography.title3,
        titleLarge: HomigoTypography.headline,
        bodyLarge: HomigoTypography.body,
        bodyMedium: HomigoTypography.callout,
        bodySmall: HomigoTypography.footnote,
        labelLarge: HomigoTypography.headline,
        labelMedium: HomigoTypography.footnote,
        labelSmall: HomigoTypography.caption2,
      ),
    );
  }
}

/// Shared Cupertino color palette for the Homigo brand.
class HomigoColors {
  HomigoColors._();

  static const CupertinoDynamicColor background = CupertinoColors.systemGroupedBackground;
  static const CupertinoDynamicColor surface = CupertinoColors.systemBackground;
  static const CupertinoDynamicColor primaryAccent = CupertinoColors.activeBlue;
  static const CupertinoDynamicColor primaryText = CupertinoColors.label;
  static const CupertinoDynamicColor secondaryText = CupertinoColors.secondaryLabel;
  static const CupertinoDynamicColor tertiaryText = CupertinoColors.tertiaryLabel;
  static const CupertinoDynamicColor fill = CupertinoColors.systemFill;
  static const CupertinoDynamicColor separator = CupertinoColors.separator;
  static const CupertinoDynamicColor quaternarySystemFill = CupertinoColors.quaternarySystemFill;

  /// Slightly translucent surface for glassmorphism moments.
  static const CupertinoDynamicColor frostedSurface = CupertinoDynamicColor.withBrightness(
    color: Color(0xF2FFFFFF),
    darkColor: Color(0xE61C1C1E),
  );
}

/// Typography tokens modeled after SF Pro text styles.
class HomigoTypography {
  HomigoTypography._();

  static const String _fontFamily = 'SF Pro';
  static const List<String> _fallbacks = <String>[
    'SF Pro Display',
    'SF Pro Text',
    'Inter',
    'Helvetica Neue',
    'Helvetica',
    'Arial',
  ];

  static TextStyle _base({
    required double fontSize,
    required FontWeight weight,
    double letterSpacing = 0,
    double height = 1.2,
    Color color = CupertinoColors.label,
  }) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fallbacks,
      fontSize: fontSize,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      height: height,
      color: color,
    );
  }

  static final TextStyle largeTitle = _base(
    fontSize: 34,
    weight: FontWeight.w700,
    letterSpacing: -0.4,
    height: 1.05,
  );

  static final TextStyle title1 = _base(
    fontSize: 28,
    weight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.07,
  );

  static final TextStyle title2 = _base(
    fontSize: 22,
    weight: FontWeight.w600,
  );

  static final TextStyle title3 = _base(
    fontSize: 20,
    weight: FontWeight.w600,
  );

  static final TextStyle headline = _base(
    fontSize: 17,
    weight: FontWeight.w600,
    height: 1.25,
  );

  static final TextStyle body = _base(
    fontSize: 17,
    weight: FontWeight.w400,
    height: 1.28,
  );

  static final TextStyle callout = _base(
    fontSize: 16,
    weight: FontWeight.w400,
    height: 1.3,
  );

  static final TextStyle subHeadline = _base(
    fontSize: 15,
    weight: FontWeight.w400,
    height: 1.3,
  );

  static final TextStyle footnote = _base(
    fontSize: 13,
    weight: FontWeight.w400,
    height: 1.2,
  );

  static final TextStyle caption1 = _base(
    fontSize: 12,
    weight: FontWeight.w400,
    height: 1.2,
  );

  static final TextStyle caption2 = _base(
    fontSize: 11,
    weight: FontWeight.w400,
    height: 1.1,
  );

  static CupertinoTextThemeData get textTheme {
    return CupertinoTextThemeData(
      primaryColor: HomigoColors.primaryAccent,
      textStyle: body,
      tabLabelTextStyle: footnote,
      navLargeTitleTextStyle: largeTitle,
      navTitleTextStyle: title3,
      navActionTextStyle: callout.copyWith(color: HomigoColors.primaryAccent),
      actionTextStyle: callout.copyWith(color: HomigoColors.primaryAccent),
      pickerTextStyle: title3,
      dateTimePickerTextStyle: title3,
    );
  }
}

/// Cupertino icon catalog that mirrors SF Symbols most used in Homigo.
class HomigoIcons {
  HomigoIcons._();

  static const IconData chevronRight = CupertinoIcons.chevron_forward;
  static const IconData chevronLeft = CupertinoIcons.chevron_back;
  static const IconData location = CupertinoIcons.map_pin_ellipse;
  static const IconData calendar = CupertinoIcons.calendar_today;
  static const IconData bell = CupertinoIcons.bell;
  static const IconData person = CupertinoIcons.person_crop_circle;
  static const IconData star = CupertinoIcons.star_fill;
  static const IconData checkmark = CupertinoIcons.checkmark;
  static const IconData xmark = CupertinoIcons.xmark;
  static const IconData chat = CupertinoIcons.chat_bubble_2;
}

/// Centralized haptic feedback helpers using the `haptic_feedback` package.
class HomigoHaptics {
  HomigoHaptics._();

  static Future<void> lightImpact() async {
    try {
      await hf.Haptics.vibrate(hf.HapticsType.light);
    } catch (_) {
      await HapticFeedback.lightImpact();
    }
  }

  static Future<void> selectionChanged() async {
    try {
      await hf.Haptics.vibrate(hf.HapticsType.selection);
    } catch (_) {
      await HapticFeedback.selectionClick();
    }
  }

  static Future<void> toggleChanged(bool value) async {
    try {
      await hf.Haptics.vibrate(value ? hf.HapticsType.soft : hf.HapticsType.light);
    } catch (_) {
      await HapticFeedback.selectionClick();
    }
  }
}

/// Simplifies applying glassmorphism to modal surfaces and navigation bars.
class HomigoFrostedSurface extends StatelessWidget {
  const HomigoFrostedSurface({
    super.key,
    required this.child,
    this.blurSigma = 24,
    this.opacity = 0.88,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double blurSigma;
  final double opacity;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final Color resolvedBackground = CupertinoDynamicColor.resolve(
      HomigoColors.frostedSurface,
      context,
    ).withValues(alpha: opacity);

    final Color borderColor = CupertinoDynamicColor.resolve(
      HomigoColors.separator,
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
class HomigoNavigationBar extends StatelessWidget {
  const HomigoNavigationBar({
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
              await HomigoHaptics.lightImpact();
              onTrailingTap?.call();
            },
            child: trailing,
          );

    return CupertinoSliverNavigationBar(
      largeTitle: Text(largeTitle, style: HomigoTypography.largeTitle),
      previousPageTitle: previousPageTitle,
      leading: leading,
      trailing: wrappedTrailing,
      border: const Border(
        bottom: BorderSide(color: CupertinoColors.separator, width: 0.4),
      ),
      backgroundColor: CupertinoDynamicColor.resolve(
        HomigoColors.frostedSurface,
        context,
      ),
    );
  }
}

/// Cupertino primary button with default Homigo styling and haptics.
class HomigoPrimaryButton extends StatelessWidget {
  const HomigoPrimaryButton({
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
        await HomigoHaptics.lightImpact();
        onPressed();
      },
      child: Text(label, style: HomigoTypography.headline.copyWith(color: CupertinoColors.white)),
    );
  }
}

/// Cupertino list tile wrapper that automatically applies haptic feedback.
class HomigoListTile extends StatelessWidget {
  const HomigoListTile({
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
      HomigoColors.separator,
      context,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        await HomigoHaptics.selectionChanged();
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
                  Text(title, style: HomigoTypography.body),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        subtitle!,
                        style: HomigoTypography.subHeadline.copyWith(
                          color: CupertinoDynamicColor.resolve(
                            HomigoColors.secondaryText,
                            context,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 12),
              IconTheme(
                data: const IconThemeData(size: 18, color: CupertinoColors.systemGrey2),
                child: trailing!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Provides a frosted modal sheet scaffold aligning with glassmorphic guidance.
class HomigoModalSheet extends StatelessWidget {
  const HomigoModalSheet({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HomigoFrostedSurface(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: SafeArea(top: false, child: child),
    );
  }
}

/// Convenience extension to simplify applying the Homigo Cupertino theme.
extension HomigoCupertinoTheme on BuildContext {
  CupertinoThemeData get homigoTheme => CupertinoTheme.of(this);
  TextStyle get homigoLargeTitle => HomigoTypography.largeTitle;
  TextStyle get homigoBody => HomigoTypography.body;
  TextStyle get homigoFootnote => HomigoTypography.footnote;

  Color get homigoPrimaryText => CupertinoDynamicColor.resolve(
        HomigoColors.primaryText,
        this,
      );

  Color get homigoSecondaryText => CupertinoDynamicColor.resolve(
        HomigoColors.secondaryText,
        this,
      );

  Color get homigoFill => CupertinoDynamicColor.resolve(
        HomigoColors.fill,
        this,
      );
}