import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/payment_config.dart';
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
    required this.clientSecret,
    required this.amount,
    required this.currency,
  });

  final String bookingId;
  final String clientSecret;
  final double amount;
  final String currency;
}

class BookingRepository {
  BookingRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  FirebaseFunctions? functions,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;

  /// Persists a booking document in Firestore and prepares a Stripe payment
  /// intent via Cloud Functions. Returns the client secret so the app can
  /// confirm the payment on-device.
  Future<BookingCreationResult> createBooking(BookingSubmission submission) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to place a booking.');
    }
    if (!PaymentConfig.isStripeConfigured) {
      throw StateError(
        'Stripe publishable key missing. Provide a STRIPE_PUBLISHABLE_KEY via --dart-define to enable payments.',
      );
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

      final callable = _functions.httpsCallable('createPaymentIntentForJob');
      final result = await callable.call(<String, dynamic>{
        'jobId': docRef.id,
        'amount': (submission.amount * 100).round(),
        'currency': submission.currency,
        'customerEmail': user.email,
        'metadata': <String, dynamic>{
          'serviceName': submission.serviceName,
          'customerId': user.uid,
        },
      });

      final Map<String, dynamic> data;
      final dynamic raw = result.data;
      if (raw is Map<String, dynamic>) {
        data = raw;
      } else if (raw is Map) {
        data = raw.cast<String, dynamic>();
      } else {
        throw StateError('Unexpected response from payment intent function.');
      }

      final clientSecret = data['clientSecret'] as String?;
      final intentId = data['paymentIntentId'] as String?;
      if (clientSecret == null || intentId == null) {
        throw StateError('Missing client secret or intent identifier from function response.');
      }

      await docRef.update(<String, dynamic>{
        'payment': {
          'intentId': intentId,
          'status': 'pending',
          'clientSecret': clientSecret,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return BookingCreationResult(
        bookingId: docRef.id,
        clientSecret: clientSecret,
        amount: submission.amount,
        currency: submission.currency,
      );
    } catch (error, stackTrace) {
      log('Failed to create booking', error: error, stackTrace: stackTrace);
      await docRef.update(<String, dynamic>{
        'status': BookingStatus.paymentFailed.firestoreValue,
        'payment.status': 'failed',
        'payment.error': error.toString(),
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
