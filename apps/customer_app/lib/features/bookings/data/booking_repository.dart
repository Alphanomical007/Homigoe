import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../auth/presentation/auth_providers.dart';
import '../models/booking.dart';
import '../../checkout/domain/models/checkout_models.dart';

/// Input payload used when creating a booking and payment intent.
class BookingSubmission {
  const BookingSubmission({
    required this.serviceId,
    required this.serviceName,
    this.serviceDescription,
    required this.serviceIcon,
    required this.amount,
    required this.currency,
    required this.scheduledAt,
    required this.timeSlot,
    required this.address,
    this.instructions,
    this.preferredProviderId,
    this.serviceCategory,
    this.recurrence,
    this.latitude,
    this.longitude,
  });

  final String serviceId;
  final String serviceName;
  final String? serviceDescription;
  final String serviceIcon;
  final double amount;
  final String currency;
  final DateTime scheduledAt;
  final String timeSlot;
  final String address;
  final String? instructions;
  final String? preferredProviderId;
  final String? serviceCategory;
  final String? recurrence;
  final double? latitude;
  final double? longitude;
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
  BookingRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Persists a booking document in Firestore and returns the newly created
  /// booking so the app can initiate a Razorpay payment flow.
  Future<BookingCreationResult> createBooking(
    BookingSubmission submission,
  ) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to place a booking.');
    }

    final bookingsCollection = _firestore.collection('bookings');
    final docRef = bookingsCollection.doc();
    
    try {
    final DateTime now = DateTime.now();

    final String? rawDisplayName = user.displayName;
    final String? normalizedDisplayName = rawDisplayName?.trim();
    final String displayName = (normalizedDisplayName?.isNotEmpty ?? false)
        ? normalizedDisplayName!
        : (user.email ?? 'Customer');

    final String? rawPhoneNumber = user.phoneNumber;
    final String? normalizedPhoneNumber = rawPhoneNumber?.trim();
    final String? phoneNumber = (normalizedPhoneNumber?.isNotEmpty ?? false)
        ? normalizedPhoneNumber
        : null;

    final Map<String, dynamic> bookingData = <String, dynamic>{
      'id': docRef.id,
      'customerId': user.uid,
      'customerEmail': user.email,
      'customerName': displayName,
      'customerPhone': phoneNumber,
      'customerPhoto': user.photoURL,
      'serviceId': submission.serviceId,
      'serviceName': submission.serviceName,
      'service': submission.serviceName,
      'serviceDescription': submission.serviceDescription,
      'serviceIcon': submission.serviceIcon,
      'serviceCategory': submission.serviceCategory,
      'serviceCategoryKey': _normalizeServiceKey(
        submission.serviceCategory,
        fallback: submission.serviceName,
      ),
      if (submission.preferredProviderId != null &&
          submission.preferredProviderId!.isNotEmpty)
        'preferredProviderId': submission.preferredProviderId,
      if (submission.recurrence != null) 'recurrence': submission.recurrence,
      'status': BookingStatus.paymentProcessing.firestoreValue,
      'payment': <String, dynamic>{'status': 'processing'},
      'scheduledAt': Timestamp.fromDate(submission.scheduledAt),
      'scheduledDate': Timestamp.fromDate(submission.scheduledAt),
      'timeSlot': submission.timeSlot,
      'address': submission.address,
      if (submission.latitude != null && submission.longitude != null)
        'location': GeoPoint(submission.latitude!, submission.longitude!),
      'instructions': submission.instructions,
      'currency': submission.currency,
      'totalAmount': submission.amount,
      'amount': submission.amount,
      'price': submission.amount,

      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    };

    // Intelligent Dispatch Change:
    // We do NOT assign a provider here anymore.
    // The Cloud Function `onOrderCreated` will handle finding providers.
    // We set status to 'started' (or keep 'paymentProcessing' until paid).
    // Once paid -> 'pending' (Searching).
    
    // If preferredProviderId is set, we might want to hint that in metadata?
    if (submission.preferredProviderId != null) {
       bookingData['preferredProviderId'] = submission.preferredProviderId;
    }
    
    // Initialize dispatch metadata
    bookingData['dispatch_metadata'] = {
      'current_wave': 0,
      'next_wave_at': null,
    };

      await docRef.set(bookingData);



      return BookingCreationResult(
        bookingId: docRef.id,
        amount: submission.amount,
        currency: submission.currency,
      );
    } catch (error, stackTrace) {
      log('Failed to create booking', error: error, stackTrace: stackTrace);
      await docRef
          .update(<String, dynamic>{
            'status': BookingStatus.paymentFailed.firestoreValue,
            'payment': {'status': 'failed', 'error': error.toString()},
            'updatedAt': FieldValue.serverTimestamp(),
          })
          .catchError((dynamic _) {
            // Ignore secondary errors (e.g. missing document if set failed).
          });
      rethrow;
    }
  }

  /// Marks a booking as having a payment confirmation in-flight. The webhook
  /// will later flip it to `confirmed` / `payment_failed`.
  Future<void> markPaymentProcessing(String bookingId) async {
    await _firestore
        .collection('bookings')
        .doc(bookingId)
        .update(<String, dynamic>{
          'status': BookingStatus.paymentProcessing.firestoreValue,
          'payment.status': 'processing',
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  /// Updates the booking status to `pending` after successful payment,
  /// making it visible to providers.
  Future<void> markBookingAsPaid(String bookingId) async {
    final docRef = _firestore.collection('bookings').doc(bookingId);

    await docRef.update(<String, dynamic>{
      'status': BookingStatus.pending.firestoreValue,
      'payment.status': 'completed',
      'payment.paidAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

  }

  /// Cancels a booking on behalf of the signed-in customer.
  Future<void> cancelBooking(String bookingId, {String? reason}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to cancel a booking.');
    }

    final Timestamp now = Timestamp.fromDate(DateTime.now());

    await _firestore.collection('bookings').doc(bookingId).update(<String, dynamic>{
      'status': BookingStatus.cancelled.firestoreValue,
      'updatedAt': now,
      'cancelledBy': user.uid,
      if (reason != null && reason.trim().isNotEmpty) 'cancelReason': reason.trim(),
      'statusHistory': FieldValue.arrayUnion(<Map<String, dynamic>>[
        <String, dynamic>{
          'status': BookingStatus.cancelled.firestoreValue,
          'timestamp': now,
          'actor': user.uid,
          'note': reason ?? 'Cancelled by customer',
        },
      ]),
    });
  }

  /// Reschedules a booking and marks it as pending so the provider can reconfirm.
  Future<void> rescheduleBooking(
    String bookingId,
    DateTime newScheduledAt,
    String newTimeSlot,
  ) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to reschedule a booking.');
    }

    final Timestamp scheduledTs = Timestamp.fromDate(newScheduledAt);
    final Timestamp now = Timestamp.fromDate(DateTime.now());

    await _firestore.collection('bookings').doc(bookingId).update(<String, dynamic>{
      'scheduledAt': scheduledTs,
      'scheduledDate': scheduledTs,
      'timeSlot': newTimeSlot,
      // Mark as pending so assignment/payment can be reconfirmed after change.
      'status': BookingStatus.pending.firestoreValue,
      'updatedAt': now,
      'statusHistory': FieldValue.arrayUnion(<Map<String, dynamic>>[
        <String, dynamic>{
          'status': BookingStatus.rescheduled.firestoreValue,
          'timestamp': now,
          'actor': user.uid,
          'note': 'Customer rescheduled via app',
        },
      ]),
    });
  }












  String _normalizeServiceKey(String? raw, {required String fallback}) {
    final String source = raw?.trim().isNotEmpty == true
        ? raw!.trim()
        : fallback;
    if (source.isEmpty) {
      return '';
    }
    final String sanitized = source
        .replaceAll('_', '-')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]+'), '-');
    final String collapsed = sanitized.replaceAll(RegExp(r'-{2,}'), '-');
    return collapsed.replaceAll(RegExp(r'^-+|-+$'), '');
  }

  /// Records a payment failure so the customer can attempt the charge again.
  Future<void> recordPaymentFailure(String bookingId, String message) async {
    await _firestore
        .collection('bookings')
        .doc(bookingId)
        .update(<String, dynamic>{
          'status': BookingStatus.paymentFailed.firestoreValue,
          'payment.status': 'failed',
          'payment.error': message,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  /// Real-time stream of the authenticated customer's bookings ordered by
  /// schedule.
  Stream<List<Booking>> watchBookingsForUser(String userId) {


    if (userId.isEmpty) {
      debugPrint('⚠️ BookingRepository: Empty userId provided');
      return const Stream<List<Booking>>.empty();
    }

    debugPrint('🔍 BookingRepository: Watching bookings for user: $userId');
    return _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: userId)
        .orderBy('scheduledDate', descending: false)
        .snapshots()
        .map(
          (query) {
            debugPrint('✅ BookingRepository: Received ${query.docs.length} bookings for user $userId');
            final bookings = query.docs
                .map((doc) {
                  try {
                    return Booking.fromFirestore(doc.data(), doc.id);
                  } catch (e, stack) {
                    debugPrint('❌ BookingRepository: Error parsing booking ${doc.id}: $e');
                    debugPrint('Stack: $stack');
                    return null;
                  }
                })
                .whereType<Booking>()
                .toList(growable: false);
            debugPrint('📦 BookingRepository: Returning ${bookings.length} parsed bookings');
            return bookings;
          },
        );
  }

  Stream<List<Booking>> watchBookingsForCurrentUser() {


    final user = _auth.currentUser;
    if (user == null) {
      return const Stream<List<Booking>>.empty();
    }
    return watchBookingsForUser(user.uid);
  }

  /// Real-time stream of a single booking
  Stream<Booking?> watchBooking(String bookingId) {


    return _firestore
        .collection('bookings')
        .doc(bookingId)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return null;
          try {
            return Booking.fromFirestore(doc.data()!, doc.id);
          } catch (e) {
            debugPrint('Error parsing booking $bookingId: $e');
            return null;
          }
        });
  }

  /// Get a single booking (future)
  Future<Booking?> getBooking(String bookingId) async {
    final doc = await _firestore.collection('bookings').doc(bookingId).get();
    if (!doc.exists) return null;
    try {
      return Booking.fromFirestore(doc.data()!, doc.id);
    } catch (e) {
      debugPrint('Error parsing booking $bookingId: $e');
      return null;
    }
  }
  /// Creates multiple bookings in parallel.
  Future<List<BookingCreationResult>> createBatchBookings(
    List<BookingSubmission> submissions,
  ) async {
    // For now, we execute them in parallel using Future.wait.
    // In a production environment, you might want to use a batch write
    // or a Cloud Function to ensure atomicity.
    final List<Future<BookingCreationResult>> futures = submissions
        .map((submission) => createBooking(submission))
        .toList();
    
    return Future.wait(futures);
  }

  /// Returns available time slots for a specific date.
  /// Currently generates standard slots, but can be extended to check Firestore availability.
  Future<List<TimeSlot>> getAvailableTimeSlots(DateTime date) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    final List<TimeSlot> allSlots = [
      const TimeSlot(
        id: 'slot_1',
        label: '08:00 AM - 10:00 AM',
        startTime: '08:00',
        endTime: '10:00',
        isAvailable: true,
      ),
      const TimeSlot(
        id: 'slot_2',
        label: '10:00 AM - 12:00 PM',
        startTime: '10:00',
        endTime: '12:00',
        isAvailable: true,
      ),
      const TimeSlot(
        id: 'slot_3',
        label: '12:00 PM - 02:00 PM',
        startTime: '12:00',
        endTime: '14:00',
        isAvailable: true,
      ),
      const TimeSlot(
        id: 'slot_4',
        label: '02:00 PM - 04:00 PM',
        startTime: '14:00',
        endTime: '16:00',
        isAvailable: true,
      ),
      const TimeSlot(
        id: 'slot_5',
        label: '04:00 PM - 06:00 PM',
        startTime: '16:00',
        endTime: '18:00',
        isAvailable: true,
      ),
      const TimeSlot(
        id: 'slot_6',
        label: '06:00 PM - 08:00 PM',
        startTime: '18:00',
        endTime: '20:00',
        isAvailable: true,
      ),
    ];

    // Filter past slots if date is today
    if (DateUtils.isSameDay(date, DateTime.now())) {
      final now = DateTime.now();
      return allSlots.map((slot) {
        final parts = slot.startTime.split(':');
        final slotHour = int.parse(parts[0]);
        final slotMinute = int.parse(parts[1]);
        final slotTime = DateTime(date.year, date.month, date.day, slotHour, slotMinute);
        
        // If slot start time is in the past, mark unavailable
        if (slotTime.isBefore(now)) {
           // We could remove it or mark isAvailable=false. 
           // let's mark unavailable if we want to show it disabled
           return TimeSlot(
             id: slot.id,
             label: slot.label,
             startTime: slot.startTime,
             endTime: slot.endTime,
             isAvailable: false,
           );
        }
        return slot;
      }).toList();
    }

    return allSlots;
  }
}



final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository();
});

final userBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final repository = ref.watch(bookingRepositoryProvider);
  final appUser = ref.watch(currentUserProvider);
  if (appUser == null) {
    return const Stream<List<Booking>>.empty();
  }
  return repository.watchBookingsForUser(appUser.uid);
});

final bookingStreamProvider = StreamProvider.family<Booking?, String>((ref, bookingId) {
  final repository = ref.watch(bookingRepositoryProvider);
  return repository.watchBooking(bookingId);
});

final activeOngoingBookingProvider = Provider<Booking?>((ref) {
  final bookingsAsync = ref.watch(userBookingsProvider);
  final bookings = bookingsAsync.valueOrNull;
  if (bookings == null || bookings.isEmpty) return null;

  bool isOngoing(Booking b) {
    return b.status == BookingStatus.inProgress ||
      b.status == BookingStatus.enRoute ||
        b.status == BookingStatus.confirmed ||
        b.status == BookingStatus.searching ||
        b.status == BookingStatus.pending ||
        b.status == BookingStatus.paymentProcessing ||
        b.status == BookingStatus.rescheduled;
  }

  int priority(BookingStatus status) {
    switch (status) {
      case BookingStatus.inProgress:
        return 0;
      case BookingStatus.enRoute:
        return 1;
      case BookingStatus.confirmed:
        return 2;
      case BookingStatus.searching:
        return 3;
      case BookingStatus.pending:
        return 4;
      case BookingStatus.paymentProcessing:
        return 5;
      case BookingStatus.rescheduled:
        return 6;
      case BookingStatus.completed:
      case BookingStatus.cancelled:
      case BookingStatus.paymentFailed:
        return 99;
    }
  }

  final ongoing = bookings.where(isOngoing).toList(growable: false);
  if (ongoing.isEmpty) return null;

  final sorted = [...ongoing]
    ..sort((a, b) {
      final p = priority(a.status).compareTo(priority(b.status));
      if (p != 0) return p;
      return b.scheduledDate.compareTo(a.scheduledDate);
    });

  return sorted.first;
});
