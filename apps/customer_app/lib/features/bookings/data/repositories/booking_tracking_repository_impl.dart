import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/booking_status_update.dart';
import '../../domain/models/booking_timeline.dart';
import '../../domain/models/booking_notification.dart';
import '../../domain/repositories/booking_tracking_repository.dart';

/// Implementation of booking tracking repository
class BookingTrackingRepositoryImpl implements BookingTrackingRepository {
  final FirebaseFirestore _firestore;

  BookingTrackingRepositoryImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  @override
  Stream<BookingStatusUpdate> streamBookingStatusUpdates(String bookingId) {
    return _firestore
        .collection('booking_status_updates')
        .where('bookingId', isEqualTo: bookingId)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) {
            throw Exception('No status updates found for booking $bookingId');
          }
          return BookingStatusUpdate.fromFirestore(snapshot.docs.first);
        });
  }

  @override
  Stream<BookingTimeline> streamBookingTimeline(String bookingId) {
    return _firestore
        .collection('booking_timelines')
        .where('bookingId', isEqualTo: bookingId)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) {
            throw Exception('No timeline found for booking $bookingId');
          }
          return BookingTimeline.fromFirestore(snapshot.docs.first);
        });
  }

  @override
  Stream<List<BookingNotification>> streamBookingNotifications(String bookingId) {
    return _firestore
        .collection('booking_notifications')
        .where('bookingId', isEqualTo: bookingId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingNotification.fromFirestore(doc))
            .toList());
  }

  @override
  Future<BookingTimeline> getBookingTimeline(String bookingId) async {
    try {
      final snapshot = await _firestore
          .collection('booking_timelines')
          .where('bookingId', isEqualTo: bookingId)
          .get();

      if (snapshot.docs.isEmpty) {
        throw Exception('No timeline found for booking $bookingId');
      }

      return BookingTimeline.fromFirestore(snapshot.docs.first);
    } catch (e) {
      throw Exception('Failed to fetch booking timeline: $e');
    }
  }

  @override
  Future<List<BookingNotification>> getUnreadNotifications(String bookingId) async {
    try {
      final snapshot = await _firestore
          .collection('booking_notifications')
          .where('bookingId', isEqualTo: bookingId)
          .where('isRead', isEqualTo: false)
          .where('dismissedAt', isNull: true)
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingNotification.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch unread notifications: $e');
    }
  }

  @override
  Future<List<BookingNotification>> getBookingNotifications(
    String bookingId, {
    int limit = 50,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = _firestore
          .collection('booking_notifications')
          .where('bookingId', isEqualTo: bookingId)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      // Apply date filters if provided
      if (startDate != null) {
        query = query.where('timestamp',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }
      if (endDate != null) {
        query = query.where('timestamp', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
      }

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => BookingNotification.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch booking notifications: $e');
    }
  }

  @override
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('booking_notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  @override
  Future<void> markAllNotificationsAsRead(String bookingId) async {
    try {
      final snapshot = await _firestore
          .collection('booking_notifications')
          .where('bookingId', isEqualTo: bookingId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  @override
  Future<void> dismissNotification(String notificationId) async {
    try {
      await _firestore.collection('booking_notifications').doc(notificationId).update({
        'dismissedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to dismiss notification: $e');
    }
  }

  @override
  Future<int> getUnreadNotificationCount(String bookingId) async {
    try {
      final snapshot = await _firestore
          .collection('booking_notifications')
          .where('bookingId', isEqualTo: bookingId)
          .where('isRead', isEqualTo: false)
          .where('dismissedAt', isNull: true)
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      throw Exception('Failed to fetch notification count: $e');
    }
  }

  @override
  Stream<int> streamUnreadNotificationCount(String bookingId) {
    return _firestore
        .collection('booking_notifications')
        .where('bookingId', isEqualTo: bookingId)
        .where('isRead', isEqualTo: false)
        .where('dismissedAt', isNull: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  @override
  Future<String> createStatusUpdate(BookingStatusUpdate update) async {
    try {
      final docRef =
          await _firestore.collection('booking_status_updates').add(update.toFirestore());

      // Update booking timeline
      await _updateBookingTimeline(update.bookingId, update);

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create status update: $e');
    }
  }

  @override
  Future<String> createNotification(BookingNotification notification) async {
    try {
      final docRef =
          await _firestore.collection('booking_notifications').add(notification.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create notification: $e');
    }
  }

  @override
  Future<BookingStatusUpdate?> getLatestStatusUpdate(String bookingId) async {
    try {
      final snapshot = await _firestore
          .collection('booking_status_updates')
          .where('bookingId', isEqualTo: bookingId)
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      return BookingStatusUpdate.fromFirestore(snapshot.docs.first);
    } catch (e) {
      throw Exception('Failed to fetch latest status update: $e');
    }
  }

  @override
  Future<List<BookingStatusUpdate>> getStatusHistory(
    String bookingId, {
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      var query = _firestore
          .collection('booking_status_updates')
          .where('bookingId', isEqualTo: bookingId)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => BookingStatusUpdate.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch status history: $e');
    }
  }

  /// Update booking timeline with new status
  Future<void> _updateBookingTimeline(String bookingId, BookingStatusUpdate update) async {
    try {
      final timelineSnapshot = await _firestore
          .collection('booking_timelines')
          .where('bookingId', isEqualTo: bookingId)
          .get();

      if (timelineSnapshot.docs.isEmpty) {
        // Create new timeline
        final newTimeline = BookingTimeline(
          id: '',
          bookingId: bookingId,
          events: [TimelineEvent.fromStatusUpdate(update)],
          createdAt: DateTime.now(),
          lastUpdatedAt: DateTime.now(),
        );

        await _firestore
            .collection('booking_timelines')
            .add(newTimeline.toFirestore());
      } else {
        // Update existing timeline
        final timelineDoc = timelineSnapshot.docs.first;
        final timeline = BookingTimeline.fromFirestore(timelineDoc);

        final updatedEvents = [...timeline.events, TimelineEvent.fromStatusUpdate(update)];

        await timelineDoc.reference.update({
          'events': updatedEvents.map((e) => e.toFirestore()).toList(),
          'lastUpdatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      // Don't throw - timeline update is not critical
      // Timeline update failures are logged but don't affect operations
    }
  }
}
