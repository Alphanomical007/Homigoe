import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../models/booking.dart';

/// Input payload used when creating a booking and payment intent.
class BookingSubmission {
  const BookingSubmission({
    required this.serviceName,
    this.serviceDescription,
    required this.serviceIcon,
    required this.amount,
    required this.currency,
    required this.scheduledAt,
    required this.timeSlot,
    required this.address,
    this.instructions,
  });

  final String serviceName;
  final String? serviceDescription;
  final String serviceIcon;
  final double amount;
  final String currency;
  final DateTime scheduledAt;
  final String timeSlot;
  final String address;
  final String? instructions;
}

/// Result returned after a booking is persisted and a payment intent created.
class BookingCreationResult {
  const BookingCreationResult({
    required this.bookingId,
    required this.amount,
    required this.currency,
    this.paymentReference,
  });

  final String bookingId;
  final double amount;
  final String currency;
  final String? paymentReference;
}

class BookingRepository {
  BookingRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Persists a booking document in Firestore and returns the newly created
  /// booking so the app can initiate a Razorpay payment flow.
  Future<BookingCreationResult> createBooking(BookingSubmission submission) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to place a booking.');
    }

    final bookingsCollection = _firestore.collection('jobs');
    final docRef = bookingsCollection.doc();
    final now = DateTime.now();

    final bookingData = <String, dynamic>{
      'id': docRef.id,
      'customerId': user.uid,
      'customerEmail': user.email,
      'serviceName': submission.serviceName,
      'serviceDescription': submission.serviceDescription,
      'serviceIcon': submission.serviceIcon,
      'status': BookingStatus.pending.firestoreValue,
      'scheduledAt': Timestamp.fromDate(submission.scheduledAt),
      'timeSlot': submission.timeSlot,
      'address': submission.address,
      'instructions': submission.instructions,
      'currency': submission.currency,
      'totalAmount': submission.amount,
      'payment': {
        'status': 'pending',
      },
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    };

    try {
      await docRef.set(bookingData);

      return BookingCreationResult(
        bookingId: docRef.id,
        amount: submission.amount,
        currency: submission.currency,
      );
    } catch (error, stackTrace) {
      log('Failed to create booking', error: error, stackTrace: stackTrace);
      await docRef.update(<String, dynamic>{
        'status': BookingStatus.paymentFailed.firestoreValue,
        'payment': {
          'status': 'failed',
          'error': error.toString(),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }).catchError((dynamic _) {
        // Ignore secondary errors (e.g. missing document if set failed).
      });
      rethrow;
    }
  }

  /// Marks a booking as having a payment confirmation in-flight. The webhook
  /// will later flip it to `confirmed` / `payment_failed`.
  Future<void> markPaymentProcessing(String bookingId) async {
    await _firestore.collection('jobs').doc(bookingId).update(<String, dynamic>{
      'status': BookingStatus.paymentProcessing.firestoreValue,
      'payment.status': 'processing',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Records a payment failure so the customer can attempt the charge again.
  Future<void> recordPaymentFailure(String bookingId, String message) async {
    await _firestore.collection('jobs').doc(bookingId).update(<String, dynamic>{
      'status': BookingStatus.paymentFailed.firestoreValue,
      'payment.status': 'failed',
      'payment.error': message,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Real-time stream of the authenticated customer's bookings ordered by
  /// schedule.
  Stream<List<Booking>> watchBookingsForUser(String userId) {
    return _firestore
        .collection('jobs')
        .where('customerId', isEqualTo: userId)
        .orderBy('scheduledAt', descending: false)
        .snapshots()
        .map((query) => query.docs
            .map((doc) => Booking.fromFirestore(doc))
            .toList(growable: false));
  }

  Stream<List<Booking>> watchBookingsForCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Stream<List<Booking>>.empty();
    }
    return watchBookingsForUser(user.uid);
  }
}

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository();
});

final userBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final repository = ref.watch(bookingRepositoryProvider);
  final auth = ref.watch(firebaseAuthProvider);
  final user = auth.currentUser;
  if (user == null) {
    return const Stream<List<Booking>>.empty();
  }
  return repository.watchBookingsForUser(user.uid);
});
