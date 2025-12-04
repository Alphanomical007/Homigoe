import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

/// A custom primary button widget that follows the Homigoe design system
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

  const PrimaryButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isLoading = false,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 50.0,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          disabledBackgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.6),
          disabledForegroundColor: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.7),
          elevation: 2,
          shadowColor: Theme.of(context).primaryColor.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              )
            : Text(
                title,
                style: AppTextStyles.labelLarge.copyWith(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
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
    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 50.0,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).primaryColor,
          side: BorderSide(
            color: isLoading 
                ? Theme.of(context).primaryColor.withValues(alpha: 0.6)
                : Theme.of(context).primaryColor,
            width: 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor,
                  ),
                ),
              )
            : Text(
                title,
                style: AppTextStyles.labelLarge.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}
