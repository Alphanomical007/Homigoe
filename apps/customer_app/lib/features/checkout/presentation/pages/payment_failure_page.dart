import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:customer_app/features/checkout/presentation/providers/payment_providers.dart';
import 'package:customer_app/core/constants/app_spacing.dart';

/// Payment failure page shown after failed payment
/// Displays error details and retry options
class PaymentFailurePage extends ConsumerWidget {
  final String transactionId;
  final String? errorMessage;

  const PaymentFailurePage({
    Key? key,
    required this.transactionId,
    this.errorMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionAsync = ref.watch(getTransactionProvider(transactionId));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Failed'),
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
                // Error Animation/Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: colorScheme.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cancel,
                    size: 80,
                    color: colorScheme.error,
                  ),
                ),
                SizedBox(height: AppSpacing.xl),

                // Error Message
                Text(
                  'Payment Failed',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  errorMessage ?? 'Your payment could not be processed',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                if (transaction.failureReason != null) ...[
                  SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colorScheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.md),
                      border: Border.all(color: colorScheme.error.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      'Reason: ${transaction.failureReason}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                SizedBox(height: AppSpacing.xl),

                // Error Details Card
                _buildErrorDetailsCard(transaction, colorScheme, textTheme),
                SizedBox(height: AppSpacing.xl),

                // Troubleshooting Tips
                _buildTroubleshootingCard(colorScheme, textTheme),
                SizedBox(height: AppSpacing.xl),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => _retryPayment(context),
                    child: const Text('Try Again'),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.tonal(
                    onPressed: () => _contactSupport(context),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.help_outline),
                        SizedBox(width: AppSpacing.sm),
                        Text('Contact Support'),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.tonal(
                    onPressed: () => _goBack(context),
                    child: const Text('Go Back'),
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
                'Loading transaction details...',
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        error: (error, stack) => _buildErrorState(context, error.toString()),
      ),
    );
  }

  Widget _buildErrorDetailsCard(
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
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transaction Details',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          _detailRow('Transaction ID', transaction.id, textTheme),
          _detailRow('Booking ID', transaction.bookingId, textTheme),
          _detailRow('Amount', '₹${transaction.amount.toStringAsFixed(2)} ${transaction.currency}', textTheme),
          _detailRow('Payment Method', transaction.paymentMethod.displayName, textTheme),
          _detailRow('Timestamp', dateFormat.format(transaction.createdAt), textTheme),
          _detailRow('Status', transaction.status.displayName, textTheme),
        ],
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

  Widget _buildTroubleshootingCard(ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        border: Border.all(
          color: Colors.amber.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.amber[700],
                size: 20,
              ),
              SizedBox(width: AppSpacing.md),
              Text(
                'Troubleshooting Tips',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.amber[900],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          _troubleshootingItem('Verify your payment details are correct', textTheme),
          _troubleshootingItem('Check your internet connection', textTheme),
          _troubleshootingItem('Ensure your card/account has sufficient funds', textTheme),
          _troubleshootingItem('Try using a different payment method', textTheme),
          _troubleshootingItem('Clear your app cache and try again', textTheme),
        ],
      ),
    );
  }

  Widget _troubleshootingItem(String text, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '•',
              style: textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.grey[700],
              ),
            ),
          ),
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
              'Error Loading Details',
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

  void _retryPayment(BuildContext context) {
    // Navigate back to checkout to retry
    Navigator.of(context).popUntil((route) => route.settings.name == '/checkout');
  }

  void _contactSupport(BuildContext context) {
    // TODO: Implement contact support functionality
    // Could open email, call, or in-app support chat
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening support chat...')),
    );
  }

  void _goBack(BuildContext context) {
    Navigator.of(context).pop();
  }
}
