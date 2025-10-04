import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import '../../../bookings/data/booking_repository.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

/// Bottom sheet that collects card details and confirms the Stripe payment
/// intent associated with a booking.
class BookingPaymentSheet extends StatefulWidget {
  const BookingPaymentSheet({
    super.key,
    required this.amount,
    required this.currency,
    required this.clientSecret,
    required this.bookingId,
    required this.repository,
    this.customerEmail,
    this.customerName,
  });

  final double amount;
  final String currency;
  final String clientSecret;
  final String bookingId;
  final BookingRepository repository;
  final String? customerEmail;
  final String? customerName;

  static Future<bool?> show(
    BuildContext context, {
    required BookingRepository repository,
    required double amount,
    required String currency,
    required String clientSecret,
    required String bookingId,
    String? customerEmail,
    String? customerName,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return BookingPaymentSheet(
          amount: amount,
          currency: currency,
          clientSecret: clientSecret,
          bookingId: bookingId,
          repository: repository,
          customerEmail: customerEmail,
          customerName: customerName,
        );
      },
    );
  }

  @override
  State<BookingPaymentSheet> createState() => _BookingPaymentSheetState();
}

class _BookingPaymentSheetState extends State<BookingPaymentSheet> {
  CardFieldInputDetails? _card;
  bool _isProcessing = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
  final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Secure payment',
                    style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _isProcessing ? null : () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Complete your booking by paying ${widget.currency.toUpperCase()} ${widget.amount.toStringAsFixed(2)}.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            CardField(
              onCardChanged: (details) => setState(() => _card = details),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                style: AppTextStyles.bodySmall.copyWith(color: Colors.red),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _handlePay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text('Pay & confirm', style: AppTextStyles.buttonLarge),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePay() async {
    if (!(_card?.complete ?? false)) {
      setState(() => _error = 'Enter complete card details to continue.');
      return;
    }

    setState(() {
      _error = null;
      _isProcessing = true;
    });

    try {
      await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: widget.clientSecret,
  data: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              email: widget.customerEmail,
              name: widget.customerName,
            ),
          ),
        ),
      );
      await widget.repository.markPaymentProcessing(widget.bookingId);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on StripeException catch (error) {
      await widget.repository.recordPaymentFailure(
        widget.bookingId,
        error.error.localizedMessage ?? error.error.message ?? error.toString(),
      );
      setState(() {
        _error = error.error.localizedMessage ?? 'Payment failed. Please try again.';
        _isProcessing = false;
      });
    } catch (error) {
      await widget.repository.recordPaymentFailure(widget.bookingId, error.toString());
      setState(() {
        _error = 'Something went wrong when processing the payment.';
        _isProcessing = false;
      });
    }
  }
}
