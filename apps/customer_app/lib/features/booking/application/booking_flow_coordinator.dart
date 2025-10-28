import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../bookings/data/booking_repository.dart';
import '../presentation/pages/booking_flow_page.dart';
import '../../checkout/domain/models/payment_request.dart';
import '../../checkout/domain/models/transaction.dart';
import '../../checkout/presentation/providers/payment_providers.dart'
  show paymentRepositoryProvider;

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
    String? serviceCategory,
    String? preferredProviderId,
  }) async {
    final repository = _ref.read(bookingRepositoryProvider);
    final auth = _ref.read(firebaseAuthProvider);
    final user = auth.currentUser;

    final scheduledAt = DateTime(
      request.date.year,
      request.date.month,
      request.date.day,
    ).add(request.timeOfDay);

    final timeSlot = _formatTimeSlot(request.timeOfDay);

    late BookingCreationResult result;
    try {
      result = await _runWithLoading<BookingCreationResult>(
        context,
        () => repository.createBooking(
          BookingSubmission(
            serviceName: request.serviceName,
            serviceDescription: serviceDescription,
            serviceIcon: serviceIconKey,
            serviceCategory: serviceCategory,
            preferredProviderId: preferredProviderId,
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

    final paymentRepository = _ref.read(paymentRepositoryProvider);
    final paymentRequest = PaymentRequest(
      bookingId: result.bookingId,
      amount: result.amount,
      currency: result.currency,
      paymentMethod: PaymentMethod.razorpay,
      description: request.serviceName,
      customerInfo: {
        if (user?.email != null) 'email': user!.email,
        if (user?.displayName != null) 'name': user!.displayName,
      },
      metadata: {
        'serviceName': request.serviceName,
      },
    );

    late PaymentResponse paymentResponse;
    try {
      paymentResponse = await paymentRepository.initiatePayment(paymentRequest);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed to start: $error')),
      );
      return;
    }

    if (!context.mounted) return;

    if (paymentResponse.success) {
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
