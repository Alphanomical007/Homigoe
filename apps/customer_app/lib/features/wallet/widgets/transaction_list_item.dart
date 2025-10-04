import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../data/models/wallet_model.dart';

/// Transaction list item widget for displaying wallet transactions
/// 
/// Features:
/// - Clean card design
/// - Color-coded transaction types (credit/debit)
/// - Formatted amount and date
/// - Transaction description and reference info
class TransactionListItem extends StatelessWidget {
  /// The wallet transaction to display
  final WalletTransaction transaction;
  
  /// Optional callback when the transaction is tapped
  final VoidCallback? onTap;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final transactionColor = isCredit ? AppColors.success : AppColors.textPrimary;
    final amountPrefix = isCredit ? '+' : '-';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Transaction icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: transactionColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getTransactionIcon(),
                color: transactionColor,
                size: 24,
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Transaction details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  Text(
                    transaction.description,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Date and reference info
                  Row(
                    children: [
                      Text(
                        _formatDate(transaction.createdAt),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (transaction.referenceType != null) ...[
                        Text(
                          ' • ',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          _getReadableReferenceType(),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$amountPrefix\$${transaction.amountInDollars.toStringAsFixed(2)}',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: transactionColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Balance: \$${(transaction.balanceAfter / 100).toStringAsFixed(2)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Get appropriate icon for the transaction type
  IconData _getTransactionIcon() {
    switch (transaction.referenceType) {
      case 'booking':
        return transaction.isCredit ? Icons.receipt_outlined : Icons.payment_outlined;
      case 'refund':
        return Icons.replay_outlined;
      case 'add_money':
        return Icons.add_circle_outline;
      case 'bonus':
        return Icons.card_giftcard_outlined;
      case 'penalty':
        return Icons.remove_circle_outline;
      default:
        return transaction.isCredit 
            ? Icons.arrow_circle_down_outlined 
            : Icons.arrow_circle_up_outlined;
    }
  }

  /// Get readable reference type
  String _getReadableReferenceType() {
    switch (transaction.referenceType) {
      case 'booking':
        return 'Booking Payment';
      case 'refund':
        return 'Refund';
      case 'add_money':
        return 'Added Money';
      case 'bonus':
        return 'Bonus';
      case 'penalty':
        return 'Penalty';
      default:
        return transaction.type == 'credit' ? 'Credit' : 'Debit';
    }
  }

  /// Format transaction date
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final transactionDate = DateTime(date.year, date.month, date.day);
    
    if (transactionDate == today) {
      return 'Today, ${_formatTime(date)}';
    } else if (transactionDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, ${_formatTime(date)}';
    } else if (date.isAfter(today.subtract(const Duration(days: 7)))) {
      return '${_getDayName(date.weekday)}, ${_formatTime(date)}';
    } else {
      return '${_getMonthName(date.month)} ${date.day}, ${_formatTime(date)}';
    }
  }

  /// Format time as HH:MM
  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Get day name from weekday number
  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  /// Get month name from month number
  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}

/// Compact transaction list item for smaller spaces
class CompactTransactionListItem extends StatelessWidget {
  final WalletTransaction transaction;
  final VoidCallback? onTap;

  const CompactTransactionListItem({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final transactionColor = isCredit ? AppColors.success : AppColors.textPrimary;
    final amountPrefix = isCredit ? '+' : '-';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            // Small icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: transactionColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCredit ? Icons.add : Icons.remove,
                color: transactionColor,
                size: 16,
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${_getMonthName(transaction.createdAt.month)} ${transaction.createdAt.day}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            
            // Amount
            Text(
              '$amountPrefix\$${transaction.amountInDollars.toStringAsFixed(2)}',
              style: AppTextStyles.bodySmall.copyWith(
                color: transactionColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Get month name from month number
  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}