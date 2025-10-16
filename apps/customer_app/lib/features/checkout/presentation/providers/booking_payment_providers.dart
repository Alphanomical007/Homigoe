import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer_app/features/bookings/models/booking.dart';
import 'package:customer_app/features/bookings/data/booking_repository.dart';
import 'package:customer_app/features/checkout/presentation/providers/payment_providers.dart';

/// Integration between payment system and booking system
/// Handles updating booking status after successful/failed payments

/// Update booking status after successful payment
final updateBookingAfterPaymentProvider = FutureProvider.family<void, String>(
  (ref, transactionId) async {
    final transaction = await ref.watch(getTransactionProvider(transactionId).future);
    
    if (transaction == null) {
      throw Exception('Transaction not found: $transactionId');
    }

    if (!transaction.status.isSuccess) {
      throw Exception('Cannot update booking for non-successful transaction');
    }

    final firestore = FirebaseFirestore.instance;

    // Update booking status to confirmed
    try {
      await firestore.collection('jobs').doc(transaction.bookingId).update({
        'status': BookingStatus.confirmed.firestoreValue,
        'payment': {
          'gatewayId': transaction.paymentGatewayId,
          'status': 'success',
          'transactionId': transaction.id,
          'paidAt': FieldValue.serverTimestamp(),
          'amount': transaction.amount,
          'currency': transaction.currency,
          'method': transaction.paymentMethod.name,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Log successful booking confirmation
      await firestore.collection('booking_confirmations').add({
        'bookingId': transaction.bookingId,
        'transactionId': transaction.id,
        'amount': transaction.amount,
        'currency': transaction.currency,
        'paymentMethod': transaction.paymentMethod.name,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update booking: $e');
    }
  },
);

/// Handle payment failure - mark booking as payment failed
final handlePaymentFailureProvider = FutureProvider.family<void, String>(
  (ref, transactionId) async {
    final transaction = await ref.watch(getTransactionProvider(transactionId).future);
    
    if (transaction == null) {
      throw Exception('Transaction not found: $transactionId');
    }

    if (!transaction.status.isFailure) {
      throw Exception('Cannot handle failure for non-failed transaction');
    }

    final firestore = FirebaseFirestore.instance;

    try {
      await firestore.collection('jobs').doc(transaction.bookingId).update({
        'status': BookingStatus.paymentFailed.firestoreValue,
        'payment': {
          'status': 'failed',
          'transactionId': transaction.id,
          'failedAt': FieldValue.serverTimestamp(),
          'failureReason': transaction.failureReason,
          'amount': transaction.amount,
          'currency': transaction.currency,
          'method': transaction.paymentMethod.name,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Log failed payment attempt
      await firestore.collection('payment_failures').add({
        'bookingId': transaction.bookingId,
        'transactionId': transaction.id,
        'amount': transaction.amount,
        'currency': transaction.currency,
        'paymentMethod': transaction.paymentMethod.name,
        'failureReason': transaction.failureReason,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to record payment failure: $e');
    }
  },
);

/// Get booking details from transaction
final getBookingFromTransactionProvider = FutureProvider.family<Booking?, String>(
  (ref, transactionId) async {
    final transaction = await ref.watch(getTransactionProvider(transactionId).future);
    
    if (transaction == null) {
      return null;
    }

    final firestore = FirebaseFirestore.instance;
    
    try {
      final doc = await firestore.collection('jobs').doc(transaction.bookingId).get();
      
      if (!doc.exists) {
        return null;
      }

      return Booking.fromFirestore(doc);
    } catch (e) {
      // Return null if booking not found
      return null;
    }
  },
);

/// Stream to listen for booking status updates
/// Useful for real-time UI updates after payment
final bookingStatusStreamProvider = StreamProvider.family<Booking?, String>(
  (ref, bookingId) {
    final firestore = FirebaseFirestore.instance;
    
    return firestore
        .collection('jobs')
        .doc(bookingId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) {
            return null;
          }
          return Booking.fromFirestore(snapshot);
        });
  },
);

/// Calculate booking total including taxes/fees
final calculateBookingTotalProvider = Provider.family<double, double>(
  (ref, baseAmount) {
    // TODO: Implement tax calculation based on region
    // For now, just return base amount
    const taxRate = 0.0; // 0% for demo, update as needed
    const platformFeeRate = 0.02; // 2% platform fee
    
    final tax = baseAmount * taxRate;
    final platformFee = baseAmount * platformFeeRate;
    
    return baseAmount + tax + platformFee;
  },
);

/// Verify payment amount matches booking amount
final verifyPaymentAmountProvider = Provider.family<bool, (String, double)>(
  (ref, args) {
    // Verify amount with 1 unit tolerance (for rounding)
    // In production, fetch actual booking amount and verify
    return true; // TODO: Implement proper verification
  },
);

/// Handle booking cancellation with refund
final cancelBookingWithRefundProvider = FutureProvider.family<void, String>(
  (ref, bookingId) async {
    final firestore = FirebaseFirestore.instance;

    try {
      final bookingDoc = await firestore.collection('jobs').doc(bookingId).get();
      
      if (!bookingDoc.exists) {
        throw Exception('Booking not found');
      }

      final booking = Booking.fromFirestore(bookingDoc);
      
      // Only allow refunds for confirmed bookings (not pending or already refunded)
      if (booking.status != BookingStatus.confirmed) {
        throw Exception('Cannot refund booking with status: ${booking.status.label}');
      }

      // Update booking status to cancelled
      await firestore.collection('jobs').doc(bookingId).update({
        'status': BookingStatus.cancelled.firestoreValue,
        'refund': {
          'status': 'pending',
          'amount': booking.price,
          'currency': booking.currency,
          'requestedAt': FieldValue.serverTimestamp(),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Log refund request
      await firestore.collection('refund_requests').add({
        'bookingId': bookingId,
        'customerId': booking.userId,
        'amount': booking.price,
        'currency': booking.currency,
        'serviceName': booking.serviceName,
        'status': 'pending',
        'requestedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to process refund: $e');
    }
  },
);
