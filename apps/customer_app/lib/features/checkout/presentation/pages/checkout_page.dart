import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/checkout/domain/models/payment_request.dart';
import 'package:customer_app/features/checkout/domain/models/transaction.dart';
import 'package:customer_app/features/checkout/presentation/providers/payment_providers.dart';
import 'package:customer_app/core/constants/app_spacing.dart';

/// Checkout page for processing payments
/// Allows user to select payment method and complete payment
// ignore: use_super_parameters
class CheckoutPage extends ConsumerStatefulWidget {
  final String bookingId;
  final double amount;
  final String serviceName;
  final String? description;
  final String? providerName;
  final Map<String, dynamic>? bookingDetails;

  const CheckoutPage({
    super.key,
    required this.bookingId,
    required this.amount,
    required this.serviceName,
    this.description,
    this.providerName,
    this.bookingDetails,
  });

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedMethod = ref.watch(selectedPaymentMethodProvider);
    final isProcessing = ref.watch(isProcessingPaymentProvider);
    final paymentError = ref.watch(paymentErrorProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Booking Details Card
            _buildBookingDetailsCard(colorScheme, textTheme),
            SizedBox(height: AppSpacing.xl),

            // Payment Method Selection
            Text(
              'Payment Method',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            _buildPaymentMethodSelector(selectedMethod, colorScheme),
            SizedBox(height: AppSpacing.xl),

            // Customer Information
            Text(
              'Customer Information',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            _buildCustomerInfoForm(textTheme),
            SizedBox(height: AppSpacing.xl),

            // Order Summary
            _buildOrderSummary(colorScheme, textTheme),
            SizedBox(height: AppSpacing.xl),

            // Error Message
            if (paymentError != null)
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colorScheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                  border: Border.all(color: colorScheme.error),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: colorScheme.error,
                      size: 20,
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        paymentError,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (paymentError != null) SizedBox(height: AppSpacing.lg),

            // Pay Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: isProcessing ? null : () => _processPayment(context, ref, selectedMethod),
                icon: isProcessing
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colorScheme.onPrimary,
                          ),
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.lock),
                label: Text(
                  isProcessing ? 'Processing...' : 'Pay ₹${widget.amount.toStringAsFixed(2)}',
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.md),

            // Secure Payment Notice
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user,
                  size: 16,
                  color: colorScheme.outline,
                ),
                SizedBox(width: AppSpacing.sm),
                Text(
                  'Secure payment powered by Razorpay & Stripe',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingDetailsCard(ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.md),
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
          SizedBox(height: AppSpacing.md),
          _detailRow('Service', widget.serviceName, textTheme),
          if (widget.providerName != null)
            _detailRow('Provider', widget.providerName!, textTheme),
          if (widget.description != null)
            _detailRow('Description', widget.description!, textTheme),
          _detailRow('Booking ID', widget.bookingId, textTheme),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '₹${widget.amount.toStringAsFixed(2)}',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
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

  Widget _buildPaymentMethodSelector(PaymentMethod selectedMethod, ColorScheme colorScheme) {
    return Column(
      children: [
        _paymentMethodCard(
          method: PaymentMethod.razorpay,
          label: 'Razorpay',
          description: 'UPI, Cards, Wallets & NetBanking\nAvailable in India & International',
          icon: Icons.payment,
          isSelected: selectedMethod == PaymentMethod.razorpay,
          onTap: () => ref.read(selectedPaymentMethodProvider.notifier).state = PaymentMethod.razorpay,
          colorScheme: colorScheme,
        ),
        SizedBox(height: AppSpacing.md),
        _paymentMethodCard(
          method: PaymentMethod.stripe,
          label: 'Stripe',
          description: 'Credit & Debit Cards\nInternational payments',
          icon: Icons.credit_card,
          isSelected: selectedMethod == PaymentMethod.stripe,
          onTap: () => ref.read(selectedPaymentMethodProvider.notifier).state = PaymentMethod.stripe,
          colorScheme: colorScheme,
        ),
      ],
    );
  }

  Widget _paymentMethodCard({
    required PaymentMethod method,
    required String label,
    required String description,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required ColorScheme colorScheme,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer.withValues(alpha: 0.5)
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppSpacing.md),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected ? colorScheme.primary : colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppSpacing.md),
              ),
              child: Icon(
                icon,
                color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.md),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: colorScheme.primary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerInfoForm(TextTheme textTheme) {
    return Column(
      children: [
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Full Name',
            hintText: 'Enter your full name',
            prefixIcon: const Icon(Icons.person_outline),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.md),
            ),
          ),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(height: AppSpacing.md),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Email Address',
            hintText: 'your.email@example.com',
            prefixIcon: const Icon(Icons.email_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.md),
            ),
          ),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(height: AppSpacing.md),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Phone Number',
            hintText: '+91 98765 43210',
            prefixIcon: const Icon(Icons.phone_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.md),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummary(ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: textTheme.bodyMedium),
              Text(
                '₹${widget.amount.toStringAsFixed(2)}',
                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(
              color: colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '₹${widget.amount.toStringAsFixed(2)}',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment(BuildContext context, WidgetRef ref, PaymentMethod method) async {
    // Validate customer info
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all customer information')),
      );
      return;
    }

    // Create payment request
    final paymentRequest = PaymentRequest(
      bookingId: widget.bookingId,
      amount: widget.amount,
      currency: 'INR',
      paymentMethod: method,
      description: '${widget.serviceName} - ${widget.bookingId}',
      customerInfo: {
        'name': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
      },
      metadata: {
        'bookingId': widget.bookingId,
        'serviceName': widget.serviceName,
        'providerName': widget.providerName,
        ...?widget.bookingDetails,
      },
    );

    // Initiate payment
    final paymentAsync = ref.watch(initiatePaymentProvider(paymentRequest));

    paymentAsync.when(
      data: (response) {
        if (response.success) {
          // Navigate to success page
          Navigator.of(context).pushReplacementNamed(
            '/payment_success',
            arguments: response.transactionId,
          );
        } else {
          // Error is already displayed via paymentErrorProvider
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.message ?? 'Payment failed')),
          );
        }
      },
      loading: () {
        // Loading state is shown by isProcessingPaymentProvider
      },
      error: (error, stackTrace) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${error.toString()}')),
        );
      },
    );
  }
}
