import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';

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
