import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_status_update.dart';
import '../models/booking_timeline.dart';
import '../models/booking_notification.dart';

/// Abstract repository for booking tracking operations
abstract class BookingTrackingRepository {
  /// Stream of real-time booking status updates for a specific booking
  Stream<BookingStatusUpdate> streamBookingStatusUpdates(String bookingId);

  /// Stream of complete booking timeline (all events)
  Stream<BookingTimeline> streamBookingTimeline(String bookingId);

  /// Stream of booking notifications
  Stream<List<BookingNotification>> streamBookingNotifications(String bookingId);

  /// Get booking timeline for a specific booking
  Future<BookingTimeline> getBookingTimeline(String bookingId);

  /// Get all unread notifications for a booking
  Future<List<BookingNotification>> getUnreadNotifications(String bookingId);

  /// Get all notifications for a booking with optional filtering
  Future<List<BookingNotification>> getBookingNotifications(
    String bookingId, {
    int limit = 50,
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Mark a notification as read
  Future<void> markNotificationAsRead(String notificationId);

  /// Mark all notifications as read
  Future<void> markAllNotificationsAsRead(String bookingId);

  /// Dismiss a notification
  Future<void> dismissNotification(String notificationId);

  /// Get notification count (unread)
  Future<int> getUnreadNotificationCount(String bookingId);

  /// Subscribe to notification count changes
  Stream<int> streamUnreadNotificationCount(String bookingId);

  /// Create a status update (admin/provider operation)
  Future<String> createStatusUpdate(BookingStatusUpdate update);

  /// Create a notification (system operation)
  Future<String> createNotification(BookingNotification notification);

  /// Get latest status update
  Future<BookingStatusUpdate?> getLatestStatusUpdate(String bookingId);

  /// Get status history (paginated)
  Future<List<BookingStatusUpdate>> getStatusHistory(
    String bookingId, {
    int limit = 20,
    DocumentSnapshot? startAfter,
  });
}
