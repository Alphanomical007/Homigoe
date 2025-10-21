import 'package:flutter/material.dart';

/// Legacy payment sheet stub retained for backward compatibility.
///
/// The Razorpay integration now handles the payment UI, so this widget simply
/// informs the caller that card-based payments are unavailable.
class BookingPaymentSheet extends StatelessWidget {
  const BookingPaymentSheet({super.key});

  static Future<bool?> show(
    BuildContext context, {
    required double amount,
    required String currency,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const BookingPaymentSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Card payments are currently unavailable',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'This flow now uses Razorpay. Please update any legacy references to call the new Razorpay payment integration.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }
}
