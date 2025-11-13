import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../main.dart' show kDemoMode;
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
      'payment': <String, dynamic>{'status': 'pending'},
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

      final String? assignedProviderId = bookingData['providerId'] as String?;
      if (assignedProviderId != null && assignedProviderId.isNotEmpty) {
        await _notifyProviderOfBooking(
          providerId: assignedProviderId,
          bookingId: docRef.id,
          submission: submission,
          customerId: user.uid,
          customerName: displayName,
          providerName: bookingData['providerName'] as String?,
        );
      }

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

  Future<Map<String, dynamic>?> _computeInitialProviderAssignment(
    BookingSubmission submission,
  ) async {
    try {
      DocumentSnapshot<Map<String, dynamic>>? providerDoc;

      final String desiredServiceKey = _normalizeServiceKey(
        submission.serviceCategory ?? submission.serviceIcon,
        fallback: submission.serviceName,
      );

      final String? preferredProviderId = submission.preferredProviderId;
      if (preferredProviderId != null && preferredProviderId.isNotEmpty) {
        final DocumentSnapshot<Map<String, dynamic>> preferred =
            await _firestore
                .collection('providers')
                .doc(preferredProviderId)
                .get();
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
      final String providerName =
          (data['name'] as String?) ??
          (data['displayName'] as String?) ??
          (data['businessName'] as String?) ??
          'Your service pro';
      final String? providerPhone =
          (data['phone'] as String?) ?? (data['phoneNumber'] as String?);
      final String? providerPhoto =
          (data['profileImageUrl'] as String?) ??
          (data['photoUrl'] as String?) ??
          (data['logoUrl'] as String?);
      final double? providerRating =
          (data['rating'] as num?)?.toDouble() ??
          (data['avgRating'] as num?)?.toDouble();
      final Set<String> providerServiceKeys = _collectProviderServiceKeys(data);
      final List<String> providerServiceKeyList = providerServiceKeys.toList()
        ..sort();
      final List<String> providerServices = List<String>.from(
        _extractServiceLabels(data['services']),
      )..sort();

      final Map<String, dynamic> assignment = <String, dynamic>{
        'providerId': providerId,
        'providerName': providerName,
        if (providerPhone != null && providerPhone.isNotEmpty)
          'providerPhone': providerPhone,
        if (providerPhoto != null && providerPhoto.isNotEmpty)
          'providerPhoto': providerPhoto,
        if (providerRating != null) 'providerRating': providerRating,
        if (providerServices.isNotEmpty) 'providerServices': providerServices,
        if (providerServiceKeyList.isNotEmpty)
          'providerServiceKeys': providerServiceKeyList,
        'providerAssignedAt': FieldValue.serverTimestamp(),
        'providerMatchStrategy': preferredProviderId != null
            ? 'preferred'
            : 'auto',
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
    BookingSubmission submission,
  ) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection('providers')
          .limit(50)
          .get();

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

        final bool matchesService =
            desiredServiceKey.isEmpty ||
            serviceKeys.contains(desiredServiceKey) ||
            serviceKeys.isEmpty;
        if (!matchesService) {
          continue;
        }

        final bool isOnline =
            (data['isOnline'] as bool?) ??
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
      log(
        'Provider auto-selection failed',
        error: error,
        stackTrace: stackTrace,
      );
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
          for (final String candidateKey in <String>[
            'key',
            'id',
            'name',
            'title',
            'label',
            'category',
          ]) {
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
          .map(
            (MapEntry<dynamic, dynamic> entry) => entry.key.toString().trim(),
          )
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
      return normalized == 'true' ||
          normalized == 'yes' ||
          normalized == 'enabled';
    }
    return value != null;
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

  Future<void> _notifyProviderOfBooking({
    required String providerId,
    required String bookingId,
    required BookingSubmission submission,
    required String customerId,
    required String customerName,
    String? providerName,
  }) async {
    if (kDemoMode) {
      return;
    }

    final String trimmedCustomerName = customerName.trim().isEmpty
        ? 'Customer'
        : customerName.trim();
    final String trimmedSlot = submission.timeSlot.trim();
    final String fallbackSlot =
        DateFormat('EEE, d MMM • h:mm a').format(submission.scheduledAt);
    final String scheduleLabel = trimmedSlot.isNotEmpty ? trimmedSlot : fallbackSlot;
    final String serviceName = submission.serviceName;
    final String notificationTitle = 'New booking: $serviceName';
    final String notificationBody =
        '$trimmedCustomerName scheduled $serviceName for $scheduleLabel';

    final Map<String, dynamic> metadata = <String, dynamic>{
      'bookingId': bookingId,
      'orderId': bookingId,
      'serviceName': serviceName,
      'serviceCategory': submission.serviceCategory,
      'customerId': customerId,
      'customerName': trimmedCustomerName,
      'scheduledAt': Timestamp.fromDate(submission.scheduledAt),
      'timeSlot': submission.timeSlot,
      'address': submission.address,
      if (providerName != null && providerName.isNotEmpty)
        'providerName': providerName,
      'status': 'pending',
      'deepLink': 'homigo://provider/jobs/$bookingId',
    };
    metadata.removeWhere((String key, dynamic value) => value == null);

    final Map<String, bool> channels = <String, bool>{'in_app': true};

    final WriteBatch batch = _firestore.batch();
    final DocumentReference<Map<String, dynamic>> notificationRef =
        _firestore.collection('notifications').doc();
    final DocumentReference<Map<String, dynamic>> feedDocRef =
        _firestore.collection('notificationFeeds').doc(providerId);
    final DocumentReference<Map<String, dynamic>> feedItemRef =
        feedDocRef.collection('items').doc(notificationRef.id);
    final DocumentReference<Map<String, dynamic>> inboxRef =
        _firestore.collection('notificationInbox').doc(providerId);

    final FieldValue serverTimestamp = FieldValue.serverTimestamp();

    final Map<String, dynamic> notificationPayload = <String, dynamic>{
      'id': notificationRef.id,
      'userId': providerId,
      'type': 'job_alert',
      'title': notificationTitle,
      'body': notificationBody,
      'metadata': metadata,
      'channels': channels,
      'isRead': false,
      'createdAt': serverTimestamp,
      'updatedAt': serverTimestamp,
    };

    batch.set(notificationRef, notificationPayload);

    batch.set(feedItemRef, <String, dynamic>{
      'notificationId': notificationRef.id,
      'type': 'job_alert',
      'title': notificationTitle,
      'body': notificationBody,
      'metadata': metadata,
      'channels': channels,
      'isRead': false,
      'createdAt': serverTimestamp,
    });

    batch.set(
      feedDocRef,
      <String, dynamic>{
        'userId': providerId,
        'latestNotificationId': notificationRef.id,
        'latestNotificationTitle': notificationTitle,
        'latestNotificationType': 'job_alert',
        'lastSyncedAt': serverTimestamp,
        'updatedAt': serverTimestamp,
      },
      SetOptions(merge: true),
    );

    batch.set(
      inboxRef,
      <String, dynamic>{
        'userId': providerId,
        'unreadCount': FieldValue.increment(1),
        'lastNotification': <String, dynamic>{
          'notificationId': notificationRef.id,
          'title': notificationTitle,
          'type': 'job_alert',
          'createdAt': serverTimestamp,
        },
        'updatedAt': serverTimestamp,
      },
      SetOptions(merge: true),
    );

    try {
      await batch.commit();
    } catch (error, stackTrace) {
      log(
        'Failed to notify provider $providerId about booking $bookingId',
        error: error,
        stackTrace: stackTrace,
      );
    }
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
    if (kDemoMode) {
      final String demoUserId = userId.isEmpty ? 'demo-user-123' : userId;
      return Stream<List<Booking>>.value(_buildDemoBookings(demoUserId));
    }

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
                    return Booking.fromFirestore(doc);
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
    if (kDemoMode) {
      final String demoUserId = _auth.currentUser?.uid ?? 'demo-user-123';
      return watchBookingsForUser(demoUserId);
    }

    final user = _auth.currentUser;
    if (user == null) {
      return const Stream<List<Booking>>.empty();
    }
    return watchBookingsForUser(user.uid);
  }
}

List<Booking> _buildDemoBookings(String userId) {
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);

  final DateTime upcomingMorning = today.add(
    const Duration(days: 2, hours: 10),
  );
  final DateTime upcomingEvening = today.add(
    const Duration(days: 5, hours: 17),
  );
  final DateTime pastMorning = today
      .subtract(const Duration(days: 6))
      .add(const Duration(hours: 9));

  return <Booking>[
    Booking(
      id: 'demo-booking-001',
      userId: userId,
      serviceName: 'Premium Home Cleaning',
      serviceDescription:
          'Deep cleaning for a 2BHK apartment with eco-friendly supplies.',
      serviceIcon: 'cleaning_services',
      serviceCategory: 'Home Care',
      serviceCategoryKey: 'home-care',
      scheduledDate: upcomingMorning,
      timeSlot: '10:00 AM - 12:00 PM',
      address: 'Apt 4B, 221 Palm Street, Kolkata',
      currency: 'INR',
      price: 2499.0,
      status: BookingStatus.confirmed,
      providerId: 'demo-provider-001',
      providerName: 'Anika Sharma',
      providerPhoto: null,
      providerRating: 4.8,
      providerPhone: '+91 98765 43210',
      providerMatchStrategy: 'auto',
      providerServices: const <String>[
        'Deep cleaning',
        'Kitchen sanitizing',
        'Dusting',
      ],
      providerServiceKeys: const <String>[
        'deep-cleaning',
        'kitchen-sanitizing',
        'dusting',
      ],
      providerMatchedServiceKey: 'home-cleaning',
      providerAssignedAt: upcomingMorning.subtract(const Duration(days: 1)),
      preferredProviderId: null,
      instructions:
          'Focus on kitchen and balcony. Use hypoallergenic products only.',
      paymentIntentId: 'demo-payment-001',
      paymentStatus: 'paid',
      otp: '482910',
      createdAt: today.subtract(const Duration(days: 3)),
      updatedAt: now,
    ),
    Booking(
      id: 'demo-booking-002',
      userId: userId,
      serviceName: 'Split AC Service',
      serviceDescription:
          'Filter cleaning, gas top-up and full performance check.',
      serviceIcon: 'ac_unit',
      serviceCategory: 'Appliance Care',
      serviceCategoryKey: 'appliance-care',
      scheduledDate: upcomingEvening,
      timeSlot: '05:00 PM - 07:00 PM',
      address: 'Apt 4B, 221 Palm Street, Kolkata',
      currency: 'INR',
      price: 1899.0,
      status: BookingStatus.pending,
      providerId: 'demo-provider-002',
      providerName: 'Rahul Bose',
      providerPhoto: null,
      providerRating: 4.6,
      providerPhone: '+91 91234 56780',
      providerMatchStrategy: 'preferred',
      providerServices: const <String>['Split AC repair', 'Gas refill'],
      providerServiceKeys: const <String>['split-ac-repair', 'gas-refill'],
      providerMatchedServiceKey: 'ac-service',
      providerAssignedAt: upcomingEvening.subtract(const Duration(days: 2)),
      preferredProviderId: 'demo-provider-002',
      instructions: 'Service both bedroom ACs. Guardian will be present.',
      paymentIntentId: 'demo-payment-002',
      paymentStatus: 'processing',
      otp: '735902',
      createdAt: today.subtract(const Duration(days: 1)),
      updatedAt: today,
    ),
    Booking(
      id: 'demo-booking-003',
      userId: userId,
      serviceName: 'Full Home Painting',
      serviceDescription: 'Interior repainting with low-odour premium paints.',
      serviceIcon: 'format_paint',
      serviceCategory: 'Home Care',
      serviceCategoryKey: 'home-care',
      scheduledDate: pastMorning,
      timeSlot: '09:00 AM - 04:00 PM',
      address: 'Apt 4B, 221 Palm Street, Kolkata',
      currency: 'INR',
      price: 15499.0,
      status: BookingStatus.completed,
      providerId: 'demo-provider-003',
      providerName: 'ColorCrafters Studio',
      providerPhoto: null,
      providerRating: 4.9,
      providerPhone: '+91 90000 12345',
      providerMatchStrategy: 'auto',
      providerServices: const <String>['Interior painting', 'Texture finish'],
      providerServiceKeys: const <String>[
        'interior-painting',
        'texture-finish',
      ],
      providerMatchedServiceKey: 'full-home-painting',
      providerAssignedAt: pastMorning.subtract(const Duration(days: 5)),
      preferredProviderId: null,
      instructions: 'Cleared furniture already. Please cover flooring.',
      paymentIntentId: 'demo-payment-003',
      paymentStatus: 'paid',
      otp: null,
      createdAt: pastMorning.subtract(const Duration(days: 10)),
      updatedAt: pastMorning.subtract(const Duration(days: 1)),
    ),
  ];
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
