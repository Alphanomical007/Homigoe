import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

/// A custom primary button widget that follows the Homigo design system
/// 
/// Features:
/// - Consistent styling with theme colors
/// - Loading state with CircularProgressIndicator
/// - Proper accessibility support
/// - Responsive design
class PrimaryButton extends StatelessWidget {
  /// The text to display on the button
  final String title;
  
  /// Callback function when the button is pressed
  final VoidCallback? onPressed;
  
  /// Whether the button is in loading state
  /// When true, shows a CircularProgressIndicator instead of title
  final bool isLoading;
  
  /// Optional width for the button
  /// If null, the button will take the available width
  final double? width;
  
  /// Optional height for the button
  /// Defaults to 50.0 if not specified
  final double? height;

  /// Optional leading icon
  final Widget? leadingIcon;

  /// Optional trailing icon
  final Widget? trailingIcon;

  /// Enable/disable the button without changing appearance API
  final bool isEnabled;

  const PrimaryButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isLoading = false,
    this.width,
    this.height,
    this.leadingIcon,
    this.trailingIcon,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color baseBg = AppColors.primary;
    final Color onBase = AppColors.textOnPrimary;
    final bool disabled = isLoading || !isEnabled || onPressed == null;

    ButtonStyle style = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (disabled) return baseBg.withValues(alpha: 0.6);
        if (states.contains(WidgetState.pressed)) return AppColors.primaryDark;
        if (states.contains(WidgetState.hovered)) return AppColors.primaryLight;
        return baseBg;
      }),
      foregroundColor: WidgetStateProperty.all(onBase),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return const Color(0xFFFFFFFF).withValues(alpha: 0.06);
        }
        return const Color(0xFFFFFFFF).withValues(alpha: 0.02);
      }),
      elevation: WidgetStateProperty.resolveWith((states) {
        if (disabled) return 0;
        if (states.contains(WidgetState.pressed)) return 1;
        if (states.contains(WidgetState.hovered)) return 4;
        return 3;
      }),
      shadowColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.35)),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusXLarge),
        ),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLarge,
          vertical: AppDimensions.paddingMedium,
        ),
      ),
      minimumSize: WidgetStateProperty.all(
        Size(width ?? double.infinity, height ?? AppDimensions.buttonHeightLarge),
      ),
    );

    Widget label = Text(
      title,
      style: AppTextStyles.buttonMedium.copyWith(color: onBase),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[
          leadingIcon!,
          const SizedBox(width: AppDimensions.paddingSmall),
        ],
        Flexible(child: label),
        if (trailingIcon != null) ...[
          const SizedBox(width: AppDimensions.paddingSmall),
          trailingIcon!,
        ],
      ],
    );

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? AppDimensions.buttonHeightLarge,
      child: ElevatedButton(
        onPressed: disabled ? null : onPressed,
        style: style,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: isLoading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              : SizedBox(key: const ValueKey('content'), child: content),
        ),
      ),
    );
  }
}

/// A secondary button variant with outlined style
class SecondaryButton extends StatelessWidget {
  /// The text to display on the button
  final String title;
  
  /// Callback function when the button is pressed
  final VoidCallback? onPressed;
  
  /// Whether the button is in loading state
  final bool isLoading;
  
  /// Optional width for the button
  final double? width;
  
  /// Optional height for the button
  final double? height;

  const SecondaryButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isLoading = false,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final Color outline = AppColors.primary;
    final bool disabled = isLoading || onPressed == null;

    final style = OutlinedButton.styleFrom(
      foregroundColor: outline,
      side: BorderSide(color: disabled ? outline.withValues(alpha: 0.5) : outline, width: 1.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusXLarge),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
        vertical: AppDimensions.paddingMedium,
      ),
    ).copyWith(
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return outline.withValues(alpha: 0.06);
        }
        return outline.withValues(alpha: 0.03);
      }),
      minimumSize: WidgetStateProperty.all(
        Size(width ?? double.infinity, height ?? AppDimensions.buttonHeightLarge),
      ),
    );

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? AppDimensions.buttonHeightLarge,
      child: OutlinedButton(
        onPressed: disabled ? null : onPressed,
        style: style,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: isLoading
              ? SizedBox(
                  key: const ValueKey('loading'),
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(outline),
                  ),
                )
              : Text(
                  key: const ValueKey('content'),
                  title,
                  style: AppTextStyles.buttonMedium.copyWith(color: outline),
                  textAlign: TextAlign.center,
                ),
        ),
      ),
    );
  }
}