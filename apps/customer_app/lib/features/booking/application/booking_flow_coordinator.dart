import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../bookings/data/booking_repository.dart';
import '../../cart/domain/models/cart_item.dart';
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
            serviceId: request.serviceId,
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
            latitude: request.coordinate?.latitude,
            longitude: request.coordinate?.longitude,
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
      await repository.markBookingAsPaid(result.bookingId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Payment received! We\'ll notify you once the provider confirms your booking.',
            ),
          ),
        );
      }
    } else {
      await repository.recordPaymentFailure(
        result.bookingId,
        paymentResponse.message ?? 'Payment failed',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Payment was not completed. You can retry from the My Bookings screen.',
            ),
          ),
        );
      }
    }
  }

  Future<void> startCartCheckout({
    required BuildContext context,
    required List<CartItem> items,
    required double totalAmount,
    required String currency,
    String? defaultAddress,
  }) async {
    final repository = _ref.read(bookingRepositoryProvider);
    final auth = _ref.read(firebaseAuthProvider);
    final user = auth.currentUser;

    // Use provided address or fetch from user profile if available
    // For now, we use a default that prompts user to set their address
    final address = defaultAddress ?? 'Please set your address in profile';

    // 1. Create all bookings (Pending Payment)
    final List<BookingSubmission> submissions = items.map((item) {
      final timeOfDay = item.time;
      final scheduledAt = DateTime(
        item.date.year,
        item.date.month,
        item.date.day,
        timeOfDay.hour,
        timeOfDay.minute,
      );

      return BookingSubmission(
        serviceId: item.service.id,
        serviceName: item.service.name,
        serviceDescription: item.service.description,
        serviceIcon: 'assets/icons/services/cleaning.png', // Fallback
        serviceCategory: item.service.parentServiceId,
        amount: item.totalPrice,
        currency: currency,
        scheduledAt: scheduledAt,
        timeSlot: _formatTimeOfDay(timeOfDay),
        address: address,
        instructions: null,
        recurrence: item.recurrence,
      );
    }).toList();

    List<BookingCreationResult> results;
    try {
      results = await _runWithLoading<List<BookingCreationResult>>(
        context,
        () => repository.createBatchBookings(submissions),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create bookings: $error')),
        );
      }
      return;
    }

    if (!context.mounted) return;

    // 2. Initiate One Total Payment
    if (results.isEmpty) return;
    
    final String masterBookingId = results.first.bookingId;
    final String allBookingIds = results.map((r) => r.bookingId).join(',');

    final paymentRepository = _ref.read(paymentRepositoryProvider);
    final paymentRequest = PaymentRequest(
      bookingId: masterBookingId,
      amount: totalAmount,
      currency: currency,
      paymentMethod: PaymentMethod.razorpay,
      description: 'Cart Checkout (${items.length} items)',
      customerInfo: {
        if (user?.email != null) 'email': user!.email,
        if (user?.displayName != null) 'name': user!.displayName,
      },
      metadata: {
        'cart_checkout': 'true',
        'booking_ids': allBookingIds,
        'item_count': items.length.toString(),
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
      // Mark all bookings as paid
      for (final result in results) {
        await repository.markBookingAsPaid(result.bookingId);
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment of $currency $totalAmount received! Bookings confirmed.'),
          ),
        );
      }
    } else {
      // Record failure for all bookings
      for (final result in results) {
         await repository.recordPaymentFailure(
           result.bookingId, 
           paymentResponse.message ?? 'Payment failed',
         );
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment not completed. Please try again.'),
          ),
        );
      }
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

  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final end = start.add(const Duration(hours: 1));
    final formatter = DateFormat('h:mm a');
    return '${formatter.format(start)} - ${formatter.format(end)}';
  }
}
