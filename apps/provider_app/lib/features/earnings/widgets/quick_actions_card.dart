import 'package:flutter/material.dart';
import '../models/earnings_model.dart';
import '../../../shared/theme/design_tokens.dart';

/// Quick actions card for common earnings operations
class QuickActionsCard extends StatelessWidget {
  final EarningsModel earnings;
  final String providerId;

  const QuickActionsCard({
    super.key,
    required this.earnings,
    required this.providerId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: DesignTokens.titleLarge.copyWith(
              color: DesignTokens.textHigh,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.account_balance_wallet,
                  label: 'Withdraw',
                  color: DesignTokens.primary,
                  onTap: () => _showComingSoon(context, 'Withdrawal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.analytics,
                  label: 'Analytics',
                  color: DesignTokens.success,
                  onTap: () => _showComingSoon(context, 'Analytics'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.settings,
                  label: 'Payment',
                  color: DesignTokens.secondary,
                  onTap: () => _showComingSoon(context, 'Payment Settings'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.history,
                  label: 'History',
                  color: DesignTokens.info,
                  onTap: () => _showComingSoon(context, 'Transaction History'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature is not available in this build.'),
        backgroundColor: DesignTokens.primary,
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: DesignTokens.bodySmall.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
