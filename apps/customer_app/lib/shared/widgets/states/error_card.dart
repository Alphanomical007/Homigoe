import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';
import '../../../core/constants/app_colors.dart';
import '../buttons/primary_button.dart';

/// Modern error card with retry functionality
class ErrorCard extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback? onRetry;
  final IconData icon;

  const ErrorCard({
    super.key,
    required this.title,
    required this.description,
    this.onRetry,
    this.icon = Icons.error_outline,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(DesignTokens.spacing16),
      elevation: 2,
      shadowColor: DesignTokens.error.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        side: BorderSide(
          color: DesignTokens.error.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.spacing20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon + Title row
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(DesignTokens.spacing8),
                  decoration: BoxDecoration(
                    color: DesignTokens.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: DesignTokens.error,
                    size: 24,
                  ),
                ),
                SizedBox(width: DesignTokens.spacing12),
                Expanded(
                  child: Text(
                    title,
                    style: DesignTokens.titleMedium.copyWith(
                      color: DesignTokens.error,
                    ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: DesignTokens.spacing12),
            
            // Description
            Text(
              description,
              style: DesignTokens.body.copyWith(
                color: DesignTokens.textMedium,
              ),
            ),
            
            // Retry button
            if (onRetry != null) ...[
              SizedBox(height: DesignTokens.spacing20),
              PrimaryButton(
                text: 'Try Again',
                onPressed: onRetry,
                icon: Icon(Icons.refresh, color: AppColors.textOnPrimary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Success card variant
class SuccessCard extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback? onAction;
  final String? actionLabel;
  
  const SuccessCard({
    super.key,
    required this.title,
    required this.description,
    this.onAction,
    this.actionLabel,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(DesignTokens.spacing16),
      elevation: 2,
      shadowColor: DesignTokens.success.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        side: BorderSide(
          color: DesignTokens.success.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.spacing20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon + Title row
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(DesignTokens.spacing8),
                  decoration: BoxDecoration(
                    color: DesignTokens.success.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: DesignTokens.success,
                    size: 24,
                  ),
                ),
                SizedBox(width: DesignTokens.spacing12),
                Expanded(
                  child: Text(
                    title,
                    style: DesignTokens.titleMedium.copyWith(
                      color: DesignTokens.success,
                    ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: DesignTokens.spacing12),
            
            // Description
            Text(
              description,
              style: DesignTokens.body.copyWith(
                color: DesignTokens.textMedium,
              ),
            ),
            
            // Action button
            if (onAction != null && actionLabel != null) ...[
              SizedBox(height: DesignTokens.spacing20),
              PrimaryButton(
                text: actionLabel!,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
