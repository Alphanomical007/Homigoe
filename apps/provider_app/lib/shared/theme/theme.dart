import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:haptic_feedback/haptic_feedback.dart' as hf;

import '../../core/constants/app_spacing.dart';
import 'design_tokens.dart';
export 'design_tokens.dart';

/// Modern Material 3 (with legacy Cupertino support) design system for the Homigoe provider app.
class HomigoeTheme {
  HomigoeTheme._();


  static final CupertinoThemeData light = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: HomigoeColors.primaryAccent,
    primaryContrastingColor: CupertinoColors.white,
    scaffoldBackgroundColor: HomigoeColors.background,
    barBackgroundColor: HomigoeColors.frostedSurface,
    textTheme: HomigoeTypography.textTheme,
    applyThemeToAll: true, // Ensure theme is applied globally
  );

  static CupertinoPageRoute<T> pageRoute<T>({
    required WidgetBuilder builder,
    RouteSettings? settings,
    String? title,
    bool fullscreenDialog = false,
  }) => CupertinoPageRoute<T>(
        builder: builder,
        settings: settings,
        title: title,
        fullscreenDialog: fullscreenDialog,
      );

  static HomigoeNavigationBar navigationBar({
    required String title,
    Widget? leading,
    Widget? trailing,
    String? previousPageTitle,
    VoidCallback? onTrailingTap,
  }) => HomigoeNavigationBar(
        largeTitle: title,
        leading: leading,
        trailing: trailing,
        previousPageTitle: previousPageTitle,
        onTrailingTap: onTrailingTap,
      );

  /// Bridge ThemeData so existing Material widgets inherit Cupertino tokens.
  static ThemeData get provider => lightTheme;

  static ThemeData get lightTheme {
    final Color primary = HomigoeColors.primaryAccent.color;
    final Color surface = HomigoeColors.surface.color;
    final Color background = HomigoeColors.background.color;
    final Color surfaceVariant = const Color(0xFFF3F6FB);
    final Color onPrimary = CupertinoColors.white;
    final Color onSurface = HomigoeColors.primaryText.color;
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
        shadow: const Color(0x14101828), // Consistent shadow color
      ),
      typography: Typography.material2021(platform: TargetPlatform.iOS),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          // iOS-style transitions where appropriate.
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),

          // Material transitions everywhere else (incl. web defaultTargetPlatform=android).
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: const Color(0x14101828), // Consistent shadow color
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.radiusXl),
        clipBehavior: Clip.antiAlias,
        margin: AppSpacing.cardMargin,
        color: surface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 1,
        titleTextStyle: HomigoeTypography.title3.copyWith(color: onSurface),
        iconTheme: IconThemeData(color: onSurface, size: 22),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        indicatorColor: primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return HomigoeTypography.footnote.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : HomigoeColors.secondaryText.color,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(96, 48),
          elevation: 0,
          backgroundColor: primary,
          foregroundColor: onPrimary,
          shape: RoundedRectangleBorder(borderRadius: AppSpacing.radiusXl),
          textStyle: HomigoeTypography.callout.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(96, 48),
          side: BorderSide(color: primary.withValues(alpha: 0.7), width: 1.2),
          foregroundColor: primary,
          shape: RoundedRectangleBorder(borderRadius: AppSpacing.radiusXl),
          textStyle: HomigoeTypography.callout.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: AppSpacing.radiusLg,
          borderSide: BorderSide(color: primary.withValues(alpha: 0.22)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppSpacing.radiusLg,
          borderSide: BorderSide(color: primary.withValues(alpha: 0.22)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppSpacing.radiusLg,
          borderSide: BorderSide(color: primary, width: 1.4),
        ),
        hintStyle: HomigoeTypography.footnote.copyWith(
          color: HomigoeColors.tertiaryText.color,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        backgroundColor: const Color(0xFF0F172A),
        contentTextStyle: HomigoeTypography.callout.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.radiusLg),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.radiusXl),
        titleTextStyle: HomigoeTypography.title3.copyWith(color: onSurface),
        contentTextStyle: HomigoeTypography.callout.copyWith(
          color: HomigoeColors.secondaryText.color,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: HomigoeTypography.largeTitle,
        displayMedium: HomigoeTypography.title1,
        displaySmall: HomigoeTypography.title2,
        headlineMedium: HomigoeTypography.title3,
        titleLarge: HomigoeTypography.headline,
        bodyLarge: HomigoeTypography.body,
        bodyMedium: HomigoeTypography.callout,
        bodySmall: HomigoeTypography.footnote,
        labelLarge: HomigoeTypography.headline,
        labelMedium: HomigoeTypography.footnote,
        labelSmall: HomigoeTypography.caption2,
      ),
    );
  }
}



class HomigoeColors {
  HomigoeColors._();

  static const CupertinoDynamicColor background = CupertinoDynamicColor.withBrightness(
    color: DesignTokens.background,
    darkColor: CupertinoColors.systemGroupedBackground,
  );
  
  static const CupertinoDynamicColor surface = CupertinoDynamicColor.withBrightness(
    color: DesignTokens.surface,
    darkColor: CupertinoColors.systemBackground,
  );

  static const CupertinoDynamicColor primaryAccent = CupertinoDynamicColor.withBrightness(
    color: DesignTokens.primary,
    darkColor: DesignTokens.primaryLight,
  );

  static const CupertinoDynamicColor primaryText = CupertinoDynamicColor.withBrightness(
    color: DesignTokens.textHigh,
    darkColor: Colors.black87, // Better for Material
  );

  static const CupertinoDynamicColor secondaryText = CupertinoDynamicColor.withBrightness(
    color: DesignTokens.textMedium,
    darkColor: CupertinoColors.secondaryLabel,
  );

  static const CupertinoDynamicColor tertiaryText = CupertinoDynamicColor.withBrightness(
    color: DesignTokens.textMuted,
    darkColor: CupertinoColors.tertiaryLabel,
  );

  static const CupertinoDynamicColor fill = CupertinoColors.systemFill;
  static const CupertinoDynamicColor separator = CupertinoColors.separator;

  static const CupertinoDynamicColor frostedSurface = CupertinoDynamicColor.withBrightness(
    color: Color(0xF2FFFFFF),
    darkColor: Color(0xE61C1C1E),
  );
}

class HomigoeTypography {
  HomigoeTypography._();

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
  }) => TextStyle(
        fontFamily: _fontFamily,
        fontFamilyFallback: _fallbacks,
        fontSize: fontSize,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );

  static final TextStyle largeTitle = _base(
    fontSize: DesignTokens.displayLarge.fontSize ?? 32,
    weight: DesignTokens.displayLarge.fontWeight ?? FontWeight.w700,
    letterSpacing: DesignTokens.displayLarge.letterSpacing ?? -0.5,
    height: DesignTokens.displayLarge.height ?? 1.2,
  );

  static final TextStyle title1 = _base(
    fontSize: DesignTokens.displayMedium.fontSize ?? 28,
    weight: DesignTokens.displayMedium.fontWeight ?? FontWeight.w700,
    letterSpacing: DesignTokens.displayMedium.letterSpacing ?? -0.3,
    height: DesignTokens.displayMedium.height ?? 1.2,
  );

  static final TextStyle title2 = _base(
    fontSize: DesignTokens.titleLarge.fontSize ?? 22,
    weight: DesignTokens.titleLarge.fontWeight ?? FontWeight.w700,
    letterSpacing: DesignTokens.titleLarge.letterSpacing ?? 0,
    height: DesignTokens.titleLarge.height ?? 1.2,
  );

  static final TextStyle title3 = _base(
    fontSize: DesignTokens.titleMedium.fontSize ?? 18,
    weight: DesignTokens.titleMedium.fontWeight ?? FontWeight.w600,
    letterSpacing: DesignTokens.titleMedium.letterSpacing ?? 0,
    height: DesignTokens.titleMedium.height ?? 1.2,
  );

  static final TextStyle headline = _base(
    fontSize: 17,
    weight: FontWeight.w600,
    height: 1.25,
  );

  static final TextStyle body = _base(
    fontSize: 16.0,
    weight: FontWeight.w400,
    height: 1.5,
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
    fontSize: DesignTokens.caption.fontSize ?? 12,
    weight: DesignTokens.caption.fontWeight ?? FontWeight.w400,
    height: DesignTokens.caption.height ?? 1.2,
  );

  static final TextStyle caption2 = _base(
    fontSize: 11,
    weight: FontWeight.w400,
    height: 1.1,
  );

  static CupertinoTextThemeData get textTheme => CupertinoTextThemeData(
        primaryColor: HomigoeColors.primaryAccent,
        textStyle: body,
        tabLabelTextStyle: footnote,
        navLargeTitleTextStyle: largeTitle,
        navTitleTextStyle: title3,
        navActionTextStyle: callout.copyWith(color: HomigoeColors.primaryAccent),
        actionTextStyle: callout.copyWith(color: HomigoeColors.primaryAccent),
        pickerTextStyle: title3,
        dateTimePickerTextStyle: title3,
      );
}

class HomigoeIcons {
  HomigoeIcons._();

  static const IconData chevronRight = CupertinoIcons.chevron_forward;
  static const IconData chevronLeft = CupertinoIcons.chevron_back;
  static const IconData location = CupertinoIcons.map_pin_ellipse;
  static const IconData calendar = CupertinoIcons.calendar_today;
  static const IconData bell = CupertinoIcons.bell;
  static const IconData person = CupertinoIcons.person_crop_circle;
  static const IconData star = CupertinoIcons.star_fill;
  static const IconData checkmark = CupertinoIcons.check_mark;
  static const IconData xmark = CupertinoIcons.xmark;
  static const IconData chat = CupertinoIcons.chat_bubble_2;
  static const IconData briefcase = CupertinoIcons.briefcase_fill;
}

class HomigoeHaptics {
  HomigoeHaptics._();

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

class HomigoeFrostedSurface extends StatelessWidget {
  const HomigoeFrostedSurface({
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
      border: const Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.4)),
      backgroundColor: CupertinoDynamicColor.resolve(HomigoeColors.frostedSurface, context),
    );
  }
}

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
    final Color divider = CupertinoDynamicColor.resolve(HomigoeColors.separator, context);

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
            if (leading != null) ...<Widget>[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: HomigoeTypography.body),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        subtitle!,
                        style: HomigoeTypography.subHeadline.copyWith(
                          color: CupertinoDynamicColor.resolve(HomigoeColors.secondaryText, context),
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

class HomigoeModalSheet extends StatelessWidget {
  const HomigoeModalSheet({super.key, required this.child});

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

extension HomigoeCupertinoTheme on BuildContext {
  CupertinoThemeData get homigoeTheme => CupertinoTheme.of(this);
  TextStyle get homigoeLargeTitle => HomigoeTypography.largeTitle;
  TextStyle get homigoeBody => HomigoeTypography.body;
  TextStyle get homigoeFootnote => HomigoeTypography.footnote;

  Color get homigoePrimaryText => CupertinoDynamicColor.resolve(HomigoeColors.primaryText, this);
  Color get homigoeSecondaryText => CupertinoDynamicColor.resolve(HomigoeColors.secondaryText, this);
  Color get homigoeFill => CupertinoDynamicColor.resolve(HomigoeColors.fill, this);
}
