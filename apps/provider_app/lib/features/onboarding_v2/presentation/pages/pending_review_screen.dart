import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Screen shown while partner application is under review
class PendingReviewScreen extends StatelessWidget {
  const PendingReviewScreen({
    super.key,
    this.onClose,
    this.closeLabel = 'Close',
  });

  final VoidCallback? onClose;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.hourglass_empty,
                  size: 60,
                  color: DesignTokens.primary,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Application Under Review',
                style: DesignTokens.displayMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Thank you for completing your application! Our team is currently reviewing your submission.',
                style: DesignTokens.body.copyWith(
                  color: DesignTokens.textHigh,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              _buildInfoCard(
                context,
                icon: Icons.access_time,
                title: 'Review Time',
                description: 'Typically takes 1-3 business days',
              ),
              const SizedBox(height: 16),
              _buildInfoCard(
                context,
                icon: Icons.email_outlined,
                title: 'Notification',
                description: 'We\'ll email you once your application is approved',
              ),
              const SizedBox(height: 16),
              _buildInfoCard(
                context,
                icon: Icons.verified_user_outlined,
                title: 'What\'s Next',
                description: 'Once approved, you can start accepting jobs immediately',
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: onClose ?? () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  side: BorderSide(color: DesignTokens.borderSubtle),
                ),
                child: Text(
                  closeLabel,
                  style: DesignTokens.label.copyWith(
                    color: DesignTokens.textHigh,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: DesignTokens.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: DesignTokens.primary,
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: DesignTokens.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: DesignTokens.caption.copyWith(
                    color: DesignTokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
