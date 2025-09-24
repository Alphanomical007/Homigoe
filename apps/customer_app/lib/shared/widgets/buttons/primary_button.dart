import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_dimensions.dart';

/// Primary button widget with consistent styling
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final Widget? icon;
  final Widget? trailingIcon;
  final double? width;
  final double? height;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.trailingIcon,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final bool disabled = !isEnabled || isLoading || onPressed == null;
    final style = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (disabled) return AppColors.primary.withValues(alpha: 0.6);
        if (states.contains(WidgetState.pressed)) return AppColors.primaryDark;
        if (states.contains(WidgetState.hovered)) return AppColors.primaryLight;
        return AppColors.primary;
      }),
      foregroundColor: WidgetStateProperty.all(AppColors.textOnPrimary),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) return const Color(0xFFFFFFFF).withValues(alpha: 0.06);
        return const Color(0xFFFFFFFF).withValues(alpha: 0.02);
      }),
      elevation: WidgetStateProperty.resolveWith((states) {
        if (disabled) return 0;
        if (states.contains(WidgetState.pressed)) return 1;
        if (states.contains(WidgetState.hovered)) return 4;
        return 3;
      }),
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
      shadowColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.3)),
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          icon!,
          const SizedBox(width: AppDimensions.paddingSmall),
        ],
        Flexible(
          child: Text(
            text,
            style: AppTextStyles.buttonMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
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