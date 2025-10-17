import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:customer_app/features/checkout/presentation/providers/payment_providers.dart';
import 'package:customer_app/core/constants/app_spacing.dart';
import 'package:customer_app/features/checkout/presentation/services/receipt_service.dart';

/// Payment success page shown after successful payment
/// Displays receipt, transaction details, and options to continue
class PaymentSuccessPage extends ConsumerWidget {
  final String transactionId;

  const PaymentSuccessPage({
    super.key,
    required this.transactionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionAsync = ref.watch(getTransactionProvider(transactionId));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Successful'),
        elevation: 0,
        automaticallyImplyLeading: false, // Hide back button
      ),
      body: transactionAsync.when(
        data: (transaction) {
          if (transaction == null) {
            return _buildErrorState(context, 'Transaction not found');
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Success Animation/Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    size: 80,
                    color: colorScheme.primary,
                  ),
                ),
                SizedBox(height: AppSpacing.xl),

                // Success Message
                Text(
                  'Payment Successful!',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'Your payment has been processed successfully',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.xl),

                // Receipt Card
                _buildReceiptCard(transaction, colorScheme, textTheme),
                SizedBox(height: AppSpacing.xl),

                // Transaction Details Card
                _buildTransactionDetailsCard(transaction, colorScheme, textTheme),
                SizedBox(height: AppSpacing.xl),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _shareReceipt(context, transaction),
                    icon: const Icon(Icons.share),
                    label: const Text('Share Receipt'),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.tonal(
                    onPressed: () => _downloadReceipt(context, transaction),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.download),
                        SizedBox(width: AppSpacing.sm),
                        Text('Download Receipt'),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.xl),

                // Continue Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => _continueShopping(context),
                    child: const Text('Continue Shopping'),
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
              ],
            ),
          );
        },
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: AppSpacing.md),
              Text(
                'Loading receipt...',
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        error: (error, stack) => _buildErrorState(context, error.toString()),
      ),
    );
  }

  Widget _buildReceiptCard(
    transaction,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Receipt',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          _receiptRow('Transaction ID', transaction.id, textTheme),
          _receiptRow('Payment Method', transaction.paymentMethod.displayName, textTheme),
          _receiptRow(
            'Amount',
            '₹${transaction.amount.toStringAsFixed(2)} ${transaction.currency}',
            textTheme,
          ),
          _receiptRow(
            'Date & Time',
            dateFormat.format(transaction.completedAt ?? DateTime.now()),
            textTheme,
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.md),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified,
                    color: colorScheme.primary,
                    size: 20,
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Payment verified and secured',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value, TextTheme textTheme) {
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

  Widget _buildTransactionDetailsCard(
    transaction,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Details',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          if (transaction.metadata != null) ...[
            if (transaction.metadata!['bookingId'] != null)
              _receiptRow(
                'Booking ID',
                transaction.metadata!['bookingId'].toString(),
                textTheme,
              ),
            if (transaction.metadata!['serviceName'] != null)
              _receiptRow(
                'Service',
                transaction.metadata!['serviceName'].toString(),
                textTheme,
              ),
            if (transaction.metadata!['providerName'] != null)
              _receiptRow(
                'Provider',
                transaction.metadata!['providerName'].toString(),
                textTheme,
              ),
          ],
          _receiptRow('Status', transaction.status.displayName, textTheme),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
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
              'Unable to Load Receipt',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.error,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              error,
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  void _shareReceipt(BuildContext context, transaction) {
    try {
      ReceiptService.shareReceiptViaWhatsApp(transaction);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt shared successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share: ${e.toString()}')),
      );
    }
  }

  void _downloadReceipt(BuildContext context, transaction) {
    try {
      ReceiptService.downloadReceipt(transaction).then((path) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Receipt saved to: $path')),
        );
      }).catchError((error) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $error')),
        );
      });
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download: ${e.toString()}')),
      );
    }
  }

  void _continueShopping(BuildContext context) {
    // Navigate back to home or bookings
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
  }
}
