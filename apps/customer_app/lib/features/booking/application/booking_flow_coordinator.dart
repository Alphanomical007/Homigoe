import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../bookings/data/booking_repository.dart';
import '../presentation/pages/booking_flow_page.dart';

final bookingFlowCoordinatorProvider = Provider<BookingFlowCoordinator>((ref) {
  return BookingFlowCoordinator(ref);
});

class BookingFlowCoordinator {
  BookingFlowCoordinator(this._ref);

  final Ref _ref;

  Future<void> startBooking({
    required BuildContext context,
    required BookingRequest request,
    required double amount,
    required String currency,
    required String serviceIconKey,
    String? serviceDescription,
  }) async {
    final repository = _ref.read(bookingRepositoryProvider);
    // final auth = _ref.read(firebaseAuthProvider);
    // final user = auth.currentUser; // TODO: Will be needed for Razorpay payment

    final scheduledAt = DateTime(
      request.date.year,
      request.date.month,
      request.date.day,
    ).add(request.timeOfDay);

    final timeSlot = _formatTimeSlot(request.timeOfDay);

    // late BookingCreationResult result; // TODO: Will be needed for Razorpay payment
    try {
      await _runWithLoading<BookingCreationResult>(
        context,
        () => repository.createBooking(
          BookingSubmission(
            serviceName: request.serviceName,
            serviceDescription: serviceDescription,
            serviceIcon: serviceIconKey,
            amount: amount,
            currency: currency,
            scheduledAt: scheduledAt,
            timeSlot: timeSlot,
            address: request.address,
            instructions: null,
          ),
        ),
      );
    } on StateError catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
      return;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create booking: $error')),
        );
      }
      return;
    }

    if (!context.mounted) return;

    // TODO: Integrate Razorpay payment flow
    // Use PaymentRepository.initiatePayment() with Razorpay adapter
    // Navigate to payment screen or show payment bottom sheet
    final paymentSucceeded = true; // Temporary: replace with actual Razorpay payment flow

    if (!context.mounted) return;

    if (paymentSucceeded == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment received! We\'ll notify you once the provider confirms your booking.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment was not completed. You can retry from the My Bookings screen.'),
        ),
      );
    }
  }

  Future<T> _runWithLoading<T>(
    BuildContext context,
    Future<T> Function() action,
  ) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      return await action();
    } finally {
      if (navigator.canPop()) {
        navigator.pop();
      }
    }
  }

  String _formatTimeSlot(Duration duration) {
    final start = DateTime(0).add(duration);
    final end = start.add(const Duration(hours: 1));
    final formatter = DateFormat('h:mm a');
    return '${formatter.format(start)} - ${formatter.format(end)}';
  }
}
