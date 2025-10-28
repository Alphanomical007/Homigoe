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
    this.preferredProviderId,
    this.serviceCategory,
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
  final String? preferredProviderId;
  final String? serviceCategory;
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

    final bookingsCollection = _firestore.collection('bookings');
    final docRef = bookingsCollection.doc();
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
      'status': BookingStatus.pending.firestoreValue,
      'scheduledAt': Timestamp.fromDate(submission.scheduledAt),
      'scheduledDate': Timestamp.fromDate(submission.scheduledAt),
      'timeSlot': submission.timeSlot,
      'address': submission.address,
      'instructions': submission.instructions,
      'currency': submission.currency,
      'totalAmount': submission.amount,
      'price': submission.amount,
      'payment': <String, dynamic>{
        'status': 'pending',
      },
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    };

    try {
      final Map<String, dynamic>? providerAssignment =
          await _computeInitialProviderAssignment(submission);
      if (providerAssignment != null) {
        bookingData.addAll(providerAssignment);
      }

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
    await _firestore.collection('bookings').doc(bookingId).update(<String, dynamic>{
      'status': BookingStatus.paymentProcessing.firestoreValue,
      'payment.status': 'processing',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>?> _computeInitialProviderAssignment(
      BookingSubmission submission) async {
    try {
      DocumentSnapshot<Map<String, dynamic>>? providerDoc;

      final String desiredServiceKey = _normalizeServiceKey(
        submission.serviceCategory ?? submission.serviceIcon,
        fallback: submission.serviceName,
      );

      final String? preferredProviderId = submission.preferredProviderId;
      if (preferredProviderId != null && preferredProviderId.isNotEmpty) {
        final DocumentSnapshot<Map<String, dynamic>> preferred =
            await _firestore.collection('providers').doc(preferredProviderId).get();
        if (preferred.exists && preferred.data() != null) {
          providerDoc = preferred;
        }
      }

      providerDoc ??= await _findAutoProvider(submission);

      if (providerDoc == null || !providerDoc.exists) {
        return null;
      }

      final Map<String, dynamic>? rawData = providerDoc.data();
      if (rawData == null) {
        return null;
      }
      final Map<String, dynamic> data = rawData;
      final String providerId = providerDoc.id;
      final String providerName = (data['name'] as String?) ??
          (data['displayName'] as String?) ??
          (data['businessName'] as String?) ??
          'Your service pro';
      final String? providerPhone = (data['phone'] as String?) ?? (data['phoneNumber'] as String?);
      final String? providerPhoto =
          (data['profileImageUrl'] as String?) ?? (data['photoUrl'] as String?) ?? (data['logoUrl'] as String?);
      final double? providerRating = (data['rating'] as num?)?.toDouble() ??
          (data['avgRating'] as num?)?.toDouble();
      final Set<String> providerServiceKeys = _collectProviderServiceKeys(data);
      final List<String> providerServiceKeyList = providerServiceKeys.toList()..sort();
      final List<String> providerServices = List<String>.from(_extractServiceLabels(data['services']))
        ..sort();

      final Map<String, dynamic> assignment = <String, dynamic>{
        'providerId': providerId,
        'providerName': providerName,
        if (providerPhone != null && providerPhone.isNotEmpty) 'providerPhone': providerPhone,
        if (providerPhoto != null && providerPhoto.isNotEmpty) 'providerPhoto': providerPhoto,
        if (providerRating != null) 'providerRating': providerRating,
  if (providerServices.isNotEmpty) 'providerServices': providerServices,
  if (providerServiceKeyList.isNotEmpty) 'providerServiceKeys': providerServiceKeyList,
        'providerAssignedAt': FieldValue.serverTimestamp(),
        'providerMatchStrategy': preferredProviderId != null ? 'preferred' : 'auto',
      };

      if (desiredServiceKey.isNotEmpty) {
        assignment['providerMatchedServiceKey'] = desiredServiceKey;
      }

      return assignment;
    } catch (error, stackTrace) {
      log(
        'Failed to build initial provider assignment',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _findAutoProvider(
      BookingSubmission submission) async {
    try {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
          await _firestore.collection('providers').limit(50).get();

      if (snapshot.docs.isEmpty) {
        return null;
      }

      final String desiredServiceKey = _normalizeServiceKey(
        submission.serviceCategory ?? submission.serviceIcon,
        fallback: submission.serviceName,
      );

      DocumentSnapshot<Map<String, dynamic>>? onlineMatch;
      DocumentSnapshot<Map<String, dynamic>>? anyMatch;

      for (final DocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
        final Map<String, dynamic>? rawData = doc.data();
        if (rawData == null) {
          continue;
        }
        final Map<String, dynamic> data = rawData;
        final Set<String> serviceKeys = _collectProviderServiceKeys(data);

    final bool matchesService = desiredServiceKey.isEmpty ||
      serviceKeys.contains(desiredServiceKey) ||
      serviceKeys.isEmpty;
        if (!matchesService) {
          continue;
        }

        final bool isOnline = (data['isOnline'] as bool?) ??
            ((data['status'] as String?)?.toLowerCase() == 'active');

        anyMatch ??= doc;
        if (isOnline) {
          onlineMatch ??= doc;
          if (onlineMatch == doc) {
            break;
          }
        }
      }

      return onlineMatch ?? anyMatch ?? snapshot.docs.first;
    } catch (error, stackTrace) {
      log('Provider auto-selection failed', error: error, stackTrace: stackTrace);
      return null;
    }
  }

  Iterable<String> _extractServiceKeys(dynamic servicesField) {
    return _extractServiceLabels(servicesField)
        .map((String value) => _normalizeServiceKey(value, fallback: value))
        .where((String value) => value.isNotEmpty);
  }

  List<String> _extractServiceLabels(dynamic servicesField) {
    if (servicesField is Iterable) {
      final Set<String> labels = <String>{};
      for (final dynamic item in servicesField) {
        if (item is String) {
          final String trimmed = item.trim();
          if (trimmed.isNotEmpty) {
            labels.add(trimmed);
          }
          continue;
        }
        if (item is Map) {
          if (item.length == 1) {
            final MapEntry<dynamic, dynamic> entry = item.entries.first;
            if (_isTruthy(entry.value)) {
              final String key = entry.key.toString().trim();
              if (key.isNotEmpty) {
                labels.add(key);
              }
              continue;
            }
          }
          for (final String candidateKey in <String>['key', 'id', 'name', 'title', 'label', 'category']) {
            final dynamic value = item[candidateKey];
            if (value is String) {
              final String trimmed = value.trim();
              if (trimmed.isNotEmpty) {
                labels.add(trimmed);
                break;
              }
            }
          }
          continue;
        }
      }
      return labels.toList(growable: false);
    }
    if (servicesField is Map) {
      return servicesField.entries
          .where((MapEntry<dynamic, dynamic> entry) => _isTruthy(entry.value))
          .map((MapEntry<dynamic, dynamic> entry) => entry.key.toString().trim())
          .where((String key) => key.isNotEmpty)
          .toList(growable: false);
    }
    if (servicesField is String) {
      final String trimmed = servicesField.trim();
      if (trimmed.isEmpty) {
        return const <String>[];
      }
      return <String>[trimmed];
    }
    return const <String>[];
  }

  Set<String> _collectProviderServiceKeys(Map<String, dynamic> data) {
    final Set<String> keys = <String>{};

    void add(dynamic source) {
      keys.addAll(_extractServiceKeys(source));
    }

    add(data['services']);
    add(data['serviceCategories']);
    add(data['servicesOffered']);
    add(data['serviceTags']);
    add(data['categories']);
    add(data['tags']);
    add(data['primaryServices']);
    add(data['primaryService']);
  add(data['primaryServiceName']);
  add(data['primaryServiceKey']);
  add(data['serviceName']);
    add(data['serviceCategory']);
    add(data['serviceCategoryKey']);
    add(data['primaryCategory']);

    return keys..removeWhere((String value) => value.isEmpty);
  }

  bool _isTruthy(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final String normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == 'yes' || normalized == 'enabled';
    }
    return value != null;
  }

  String _normalizeServiceKey(String? raw, {required String fallback}) {
    final String source = raw?.trim().isNotEmpty == true ? raw!.trim() : fallback;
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
    await _firestore.collection('bookings').doc(bookingId).update(<String, dynamic>{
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
    .collection('bookings')
        .where('customerId', isEqualTo: userId)
    .orderBy('scheduledDate', descending: false)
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
