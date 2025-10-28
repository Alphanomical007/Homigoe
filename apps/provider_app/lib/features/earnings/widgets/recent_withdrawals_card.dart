import 'package:flutter/material.dart';
import '../models/earnings_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';

/// Recent withdrawals card showing latest withdrawal requests
class RecentWithdrawalsCard extends StatelessWidget {
  final List<WithdrawalRequest> withdrawals;

  const RecentWithdrawalsCard({
    super.key,
    required this.withdrawals,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Withdrawals',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          if (withdrawals.isEmpty) ...[
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppColors.textSecondary,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No withdrawals yet',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            ...withdrawals.take(3).map((withdrawal) => _WithdrawalItem(
              withdrawal: withdrawal,
            )),
          ],
        ],
      ),
    );
  }
}

class _WithdrawalItem extends StatelessWidget {
  final WithdrawalRequest withdrawal;

  const _WithdrawalItem({
    required this.withdrawal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.greyLight.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor().withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getStatusIcon(),
              color: _getStatusColor(),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  withdrawal.formattedAmount,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _formatDate(withdrawal.requestDate),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor().withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              withdrawal.status.displayName,
              style: AppTextStyles.bodySmall.copyWith(
                color: _getStatusColor(),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (withdrawal.status) {
      case WithdrawalStatus.completed:
        return AppColors.success;
      case WithdrawalStatus.processing:
        return AppColors.accent;
      case WithdrawalStatus.failed:
      case WithdrawalStatus.cancelled:
        return AppColors.error;
      case WithdrawalStatus.pending:
        return AppColors.warning;
    }
  }

  IconData _getStatusIcon() {
    switch (withdrawal.status) {
      case WithdrawalStatus.completed:
        return Icons.check_circle;
      case WithdrawalStatus.processing:
        return Icons.hourglass_empty;
      case WithdrawalStatus.failed:
        return Icons.error;
      case WithdrawalStatus.cancelled:
        return Icons.cancel;
      case WithdrawalStatus.pending:
        return Icons.access_time;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
