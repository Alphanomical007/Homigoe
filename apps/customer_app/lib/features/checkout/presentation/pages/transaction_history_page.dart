import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/core/providers/firebase_providers.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:universal_io/io.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../shared/utils/format_utils.dart';
import 'package:customer_app/features/checkout/presentation/providers/payment_providers.dart';
import 'package:customer_app/core/constants/app_spacing.dart';
import '../../domain/models/transaction.dart';

/// Transaction history page showing all user payments
class TransactionHistoryPage extends ConsumerWidget {
  const TransactionHistoryPage({super.key});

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
                        FormatUtils.formatDetailedDateTime(transaction.createdAt),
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
            _detailRow('Created', FormatUtils.formatDetailedDateTime(transaction.createdAt), textTheme),
            if (transaction.completedAt != null)
              _detailRow('Completed', FormatUtils.formatDetailedDateTime(transaction.completedAt!), textTheme),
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

  Color _getStatusColor(TransactionStatus status, ColorScheme colorScheme) {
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

  IconData _getStatusIcon(TransactionStatus status) {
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

  void _downloadReceipt(BuildContext context, Transaction transaction) async {
    try {
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Generating receipt...'),
          duration: Duration(seconds: 2),
        ),
      );

      // Generate receipt filename
      final fileName = 'Receipt_${transaction.id}_${DateTime.now().millisecondsSinceEpoch}.txt';
      
      // Get application documents directory
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);

      // Generate receipt content
      final receiptContent = '''
╔═══════════════════════════════════════════════════════════════╗
║                    PAYMENT RECEIPT                            ║
║                   Homigoe Services Booking                     ║
╚═══════════════════════════════════════════════════════════════╝

TRANSACTION INFORMATION
─────────────────────────────────────────────────────────────────
Transaction ID:         ${transaction.id}
Date & Time:            ${DateFormat('dd MMM yyyy, hh:mm:ss a').format(transaction.completedAt ?? DateTime.now())}
Payment Method:         ${transaction.paymentMethod.displayName}
Status:                 ${transaction.status.displayName}

PAYMENT DETAILS
─────────────────────────────────────────────────────────────────
Amount:                 ₹${transaction.amount.toStringAsFixed(2)}
Currency:               ${transaction.currency}

PAYMENT GATEWAY DETAILS
─────────────────────────────────────────────────────────────────
Gateway ID:             ${transaction.paymentGatewayId ?? 'N/A'}
Reference:              ${transaction.id}

ORDER DETAILS
─────────────────────────────────────────────────────────────────
${transaction.metadata?['bookingId'] != null ? 'Booking ID:             ${transaction.metadata!['bookingId']}\n' : ''}${transaction.metadata?['serviceName'] != null ? 'Service:                ${transaction.metadata!['serviceName']}\n' : ''}${transaction.metadata?['providerName'] != null ? 'Provider:               ${transaction.metadata!['providerName']}\n' : ''}${transaction.metadata?['bookingDate'] != null ? 'Booking Date:           ${transaction.metadata!['bookingDate']}\n' : ''}
VERIFICATION & SECURITY
─────────────────────────────────────────────────────────────────
✓ Payment verified and secured
✓ Transaction confirmed with payment gateway
✓ PCI DSS Compliant - Your data is secure
✓ Keep this receipt for your records

REFUND POLICY
─────────────────────────────────────────────────────────────────
Full refunds available within 7 days of booking cancellation.
Partial refunds may apply based on service terms.
For refund inquiries, contact support@homigoe.com

NEED HELP?
─────────────────────────────────────────────────────────────────
Email:                  support@homigoe.com
Phone:                  +91-9876543210
Available:              24/7 Customer Support
Website:                www.homigoe.com

═══════════════════════════════════════════════════════════════════
Thank you for using Homigoe!
Generated on: ${DateFormat('dd MMM yyyy, hh:mm:ss a').format(DateTime.now())}
═══════════════════════════════════════════════════════════════════
''';

      // Write receipt to file
      await file.writeAsString(receiptContent);

      if (!context.mounted) return;

      // Share receipt text
      // ignore: deprecated_member_use
        final receiptShareText =
          'Here is my Homigoe payment receipt for booking ${transaction.bookingId}. Amount: ₹${transaction.amount.toStringAsFixed(2)}';
      // ignore: deprecated_member_use
      await Share.share(
        receiptShareText,
      );

      // Show success message
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Receipt downloaded successfully'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download receipt: $e'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
