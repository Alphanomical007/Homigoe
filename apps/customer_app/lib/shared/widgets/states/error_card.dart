import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';
import '../cards/modern_card.dart';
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
    return ModernCard(
      padding: const EdgeInsets.all(DesignTokens.spacing20),
      margin: const EdgeInsets.only(bottom: DesignTokens.spacing16),
      // ignore: deprecated_member_use
      borderColor: DesignTokens.error.withValues(alpha: 0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon + Title row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(DesignTokens.spacing8),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: DesignTokens.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: DesignTokens.error,
                  size: 24,
                ),
              ),
              const SizedBox(width: DesignTokens.spacing12),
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
          
          const SizedBox(height: DesignTokens.spacing12),
          
          // Description
          Text(
            description,
            style: DesignTokens.body.copyWith(
              color: DesignTokens.textMedium,
            ),
          ),
          
          // Retry button
          if (onRetry != null) ...[
            const SizedBox(height: DesignTokens.spacing20),
            PrimaryButton(
              text: 'Try Again',
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, color: Colors.white),
            ),
          ],
        ],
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
    return ModernCard(
      padding: const EdgeInsets.all(DesignTokens.spacing20),
      margin: const EdgeInsets.only(bottom: DesignTokens.spacing16),
      // ignore: deprecated_member_use
      borderColor: DesignTokens.success.withValues(alpha: 0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon + Title row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(DesignTokens.spacing8),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: DesignTokens.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: DesignTokens.success,
                  size: 24,
                ),
              ),
              const SizedBox(width: DesignTokens.spacing12),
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
          
          const SizedBox(height: DesignTokens.spacing12),
          
          // Description
          Text(
            description,
            style: DesignTokens.body.copyWith(
              color: DesignTokens.textMedium,
            ),
          ),
          
          // Action button
          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: DesignTokens.spacing20),
            PrimaryButton(
              text: actionLabel!,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
