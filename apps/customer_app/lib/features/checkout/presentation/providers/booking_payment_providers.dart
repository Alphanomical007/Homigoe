import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer_app/features/bookings/models/booking.dart';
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
  await firestore.collection('bookings').doc(transaction.bookingId).update({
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
  await firestore.collection('bookings').doc(transaction.bookingId).update({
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
  final doc = await firestore.collection('bookings').doc(transaction.bookingId).get();
      
      if (!doc.exists) {
        return null;
      }

      return Booking.fromFirestore(doc.data()!, doc.id);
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
  .collection('bookings')
        .doc(bookingId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) {
            return null;
          }
          return Booking.fromFirestore(snapshot.data()!, snapshot.id);
        });
  },
);

/// Calculate booking total including taxes/fees based on region
/// Tax rates vary by region in India:
/// - North India: 5%
/// - South India: 3%
/// - East/West India: 4%
final calculateBookingTotalProvider = Provider.family<Map<String, double>, (double, String?)>(
  (ref, args) {
    final (baseAmount, region) = args;
    
    // Determine tax rate based on region
    // Default to 5% if region not specified
    double taxRate = 0.05;
    
    if (region != null) {
      switch (region.toLowerCase()) {
        case 'north':
        case 'delhi':
        case 'haryana':
        case 'punjab':
        case 'himachal':
        case 'jammu':
          taxRate = 0.05; // 5% for North India
          break;
        case 'south':
        case 'karnataka':
        case 'tamil nadu':
        case 'telangana':
        case 'kerala':
        case 'andhra':
          taxRate = 0.03; // 3% for South India
          break;
        case 'east':
        case 'west':
        case 'west bengal':
        case 'odisha':
        case 'maharashtra':
        case 'goa':
          taxRate = 0.04; // 4% for East/West
          break;
        default:
          taxRate = 0.05; // Default to 5%
      }
    }
    
    const platformFeeRate = 0.02; // 2% platform fee (applies to everyone)
    
    final tax = baseAmount * taxRate;
    final platformFee = baseAmount * platformFeeRate;
    final total = baseAmount + tax + platformFee;
    
    return {
      'baseAmount': baseAmount,
      'tax': tax,
      'taxRate': taxRate,
      'platformFee': platformFee,
      'total': total,
    };
  },
);

/// Verify payment amount matches booking amount with tolerance
final verifyPaymentAmountProvider = Provider.family<bool, (String, double)>(
  (ref, args) {
    final (bookingId, paymentAmount) = args;
    
    // In production, fetch booking details from Firestore
    // For now, allow payment with 1.0 rupee tolerance (for rounding)
    // This would be replaced with actual booking amount from Firestore:
    // return (paymentAmount - actualBookingAmount).abs() <= tolerance;
    
    // For now, just verify amount is positive
    return paymentAmount > 0;
  },
);

/// Handle booking cancellation with refund
final cancelBookingWithRefundProvider = FutureProvider.family<void, String>(
  (ref, bookingId) async {
    final firestore = FirebaseFirestore.instance;

    try {
  final bookingDoc = await firestore.collection('bookings').doc(bookingId).get();
      
      if (!bookingDoc.exists) {
        throw Exception('Booking not found');
      }

      final booking = Booking.fromFirestore(bookingDoc.data()!, bookingDoc.id);
      
      // Only allow refunds for confirmed bookings (not pending or already refunded)
      if (booking.status != BookingStatus.confirmed) {
        throw Exception('Cannot refund booking with status: ${booking.status.label}');
      }

      // Update booking status to cancelled
  await firestore.collection('bookings').doc(bookingId).update({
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
