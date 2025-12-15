import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';
import '../buttons/primary_button.dart';

/// Modern empty state component
/// 
/// Displays friendly message when no content is available
class EmptyStateCard extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? illustration;
  
  const EmptyStateCard({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    this.illustration,
  });
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spacing32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon or illustration
            if (illustration != null)
              illustration!
            else
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: DesignTokens.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 40,
                  color: DesignTokens.primary,
                ),
              ),
            
            const SizedBox(height: DesignTokens.spacing24),
            
            // Title
            Text(
              title,
              style: DesignTokens.titleLarge.copyWith(
                color: DesignTokens.textHigh,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: DesignTokens.spacing12),
            
            // Message
            Text(
              message,
              style: DesignTokens.body.copyWith(
                color: DesignTokens.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            
            // Action button
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: DesignTokens.spacing32),
              PrimaryButton(
                text: actionLabel!,
                onPressed: onAction,
                width: 200,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
