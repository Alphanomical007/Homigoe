import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:customer_app/features/checkout/presentation/providers/payment_providers.dart';
import 'package:customer_app/core/constants/app_spacing.dart';

/// Transaction history page showing all user payments
class TransactionHistoryPage extends ConsumerWidget {
  const TransactionHistoryPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider);

    if (currentUserId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transaction History')),
        body: const Center(
          child: Text('Please log in to view transaction history'),
        ),
      );
    }

    final transactionsAsync = ref.watch(transactionHistoryProvider(currentUserId));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        elevation: 0,
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    'No Transactions Yet',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Your completed transactions will appear here',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return _buildTransactionTile(context, transaction, colorScheme, textTheme);
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: colorScheme.error,
              ),
              SizedBox(height: AppSpacing.lg),
              Text(
                'Failed to Load Transactions',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.error,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                error.toString(),
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTile(
    BuildContext context,
    transaction,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final statusColor = _getStatusColor(transaction.status, colorScheme);
    final statusIcon = _getStatusIcon(transaction.status);

    return GestureDetector(
      onTap: () => _showTransactionDetails(context, transaction, colorScheme, textTheme),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppSpacing.md),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.md),
                  ),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.metadata?['serviceName'] ?? 'Payment',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        dateFormat.format(transaction.createdAt),
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${transaction.amount.toStringAsFixed(2)}',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: transaction.status.isSuccess ? colorScheme.primary : Colors.grey,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        transaction.status.displayName,
                        style: textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (transaction.paymentMethod.displayName.isNotEmpty) ...[
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    Icons.payment,
                    size: 16,
                    color: colorScheme.outline,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    'via ${transaction.paymentMethod.displayName}',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showTransactionDetails(
    BuildContext context,
    transaction,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              'Transaction Details',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            _detailRow('Transaction ID', transaction.id, textTheme),
            _detailRow('Booking ID', transaction.bookingId, textTheme),
            _detailRow('Amount', '₹${transaction.amount.toStringAsFixed(2)} ${transaction.currency}', textTheme),
            _detailRow('Status', transaction.status.displayName, textTheme),
            _detailRow('Payment Method', transaction.paymentMethod.displayName, textTheme),
            _detailRow('Created', dateFormat.format(transaction.createdAt), textTheme),
            if (transaction.completedAt != null)
              _detailRow('Completed', dateFormat.format(transaction.completedAt!), textTheme),
            if (transaction.metadata?['serviceName'] != null)
              _detailRow('Service', transaction.metadata!['serviceName'].toString(), textTheme),
            SizedBox(height: AppSpacing.lg),
            if (transaction.status.isSuccess)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _downloadReceipt(context, transaction),
                  icon: const Icon(Icons.download),
                  label: const Text('Download Receipt'),
                ),
              ),
            if (transaction.status.isFailure)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry Payment'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(status, ColorScheme colorScheme) {
    if (status.isSuccess) {
      return Colors.green;
    } else if (status.isFailure) {
      return colorScheme.error;
    } else if (status.isPending) {
      return Colors.orange;
    } else {
      return Colors.grey;
    }
  }

  IconData _getStatusIcon(status) {
    if (status.isSuccess) {
      return Icons.check_circle;
    } else if (status.isFailure) {
      return Icons.cancel;
    } else if (status.isPending) {
      return Icons.hourglass_bottom;
    } else {
      return Icons.help;
    }
  }

  void _downloadReceipt(BuildContext context, transaction) {
    // TODO: Implement receipt download
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Downloading receipt...')),
    );
  }
}
