import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';
import '../buttons/primary_button_v2.dart';

/// Modern empty state component
/// 
/// Displays friendly message when no content is available
class EmptyStateCardV2 extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? illustration;
  
  const EmptyStateCardV2({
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
        padding: EdgeInsets.all(DesignTokens.spacing32),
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
                  color: DesignTokens.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 40,
                  color: DesignTokens.primary,
                ),
              ),
            
            SizedBox(height: DesignTokens.spacing24),
            
            // Title
            Text(
              title,
              style: DesignTokens.titleLarge.copyWith(
                color: DesignTokens.textHigh,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: DesignTokens.spacing12),
            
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
              SizedBox(height: DesignTokens.spacing32),
              PrimaryButtonV2(
                label: actionLabel!,
                onPressed: onAction,
                fullWidth: false,
                width: 200,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
