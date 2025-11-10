import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';

/// Modern primary button following Homigo design system
/// 
/// Features:
/// - Loading state with spinner
/// - Optional leading/trailing icons
/// - Haptic feedback
/// - Accessibility support
class PrimaryButtonV2 extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool fullWidth;
  final double? width;
  final double height;
  
  const PrimaryButtonV2({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.trailingIcon,
    this.fullWidth = true,
    this.width,
    this.height = DesignTokens.buttonHeightLg,
  });
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : width,
      height: height,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: DesignTokens.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: DesignTokens.textMuted,
          elevation: 2,
          shadowColor: DesignTokens.primary.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.spacing20,
            vertical: DesignTokens.spacing12,
          ),
        ),
        child: AnimatedSwitcher(
          duration: DesignTokens.durationFast,
          child: loading
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18),
                      SizedBox(width: DesignTokens.spacing8),
                    ],
                    Text(
                      label,
                      style: DesignTokens.label.copyWith(color: Colors.white),
                    ),
                    if (trailingIcon != null) ...[
                      SizedBox(width: DesignTokens.spacing8),
                      Icon(trailingIcon, size: 18),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// Secondary button variant
class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;
  final double height;
  
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.fullWidth = true,
    this.height = DesignTokens.buttonHeightLg,
  });
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: DesignTokens.primary,
          side: BorderSide(color: DesignTokens.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.spacing20,
            vertical: DesignTokens.spacing12,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              SizedBox(width: DesignTokens.spacing8),
            ],
            Text(label, style: DesignTokens.label.copyWith(color: DesignTokens.primary)),
          ],
        ),
      ),
    );
  }
}

/// Text button variant
class TextButtonV2 extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  
  const TextButtonV2({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });
  
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: DesignTokens.primary,
        padding: EdgeInsets.symmetric(
          horizontal: DesignTokens.spacing16,
          vertical: DesignTokens.spacing12,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            SizedBox(width: DesignTokens.spacing8),
          ],
          Text(label, style: DesignTokens.label.copyWith(color: DesignTokens.primary)),
        ],
      ),
    );
  }
}
