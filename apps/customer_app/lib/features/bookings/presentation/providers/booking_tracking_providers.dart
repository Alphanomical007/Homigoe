import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/booking_status_update.dart';
import '../../domain/models/booking_timeline.dart';
import '../../domain/models/booking_notification.dart';
import '../../domain/repositories/booking_tracking_repository.dart';
import '../../data/repositories/booking_tracking_repository_impl.dart';

// Repository provider
final bookingTrackingRepositoryProvider = Provider<BookingTrackingRepository>((ref) {
  return BookingTrackingRepositoryImpl(firestore: FirebaseFirestore.instance);
});

// Stream providers for real-time data

/// Stream of booking status updates for a specific booking
final bookingStatusUpdatesProvider =
    StreamProvider.family<BookingStatusUpdate, String>((ref, bookingId) {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.streamBookingStatusUpdates(bookingId);
});

/// Stream of complete booking timeline
final bookingTimelineProvider = StreamProvider.family<BookingTimeline, String>((ref, bookingId) {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.streamBookingTimeline(bookingId);
});

/// Stream of booking notifications
final bookingNotificationsProvider =
    StreamProvider.family<List<BookingNotification>, String>((ref, bookingId) {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.streamBookingNotifications(bookingId);
});

/// Stream of unread notification count
final unreadNotificationCountProvider =
    StreamProvider.family<int, String>((ref, bookingId) {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.streamUnreadNotificationCount(bookingId);
});

// Future providers for single fetches

/// Get booking timeline data
final bookingTimelineDataProvider =
    FutureProvider.family<BookingTimeline, String>((ref, bookingId) async {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.getBookingTimeline(bookingId);
});

/// Get all unread notifications
final unreadNotificationsProvider =
    FutureProvider.family<List<BookingNotification>, String>((ref, bookingId) async {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.getUnreadNotifications(bookingId);
});

/// Get all notifications for a booking
final allNotificationsProvider = FutureProvider.family<List<BookingNotification>, String>(
    (ref, bookingId) async {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.getBookingNotifications(bookingId);
});

/// Get latest status update
final latestStatusUpdateProvider =
    FutureProvider.family<BookingStatusUpdate?, String>((ref, bookingId) async {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.getLatestStatusUpdate(bookingId);
});

/// Get status history
final statusHistoryProvider = FutureProvider.family<List<BookingStatusUpdate>, String>(
    (ref, bookingId) async {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  return repository.getStatusHistory(bookingId);
});

// State providers for user actions

/// State for marking notifications as read
final markNotificationAsReadProvider = FutureProvider.family<void, String>((ref, notificationId) async {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  await repository.markNotificationAsRead(notificationId);
  // Invalidate related providers to refresh data
  ref.invalidate(unreadNotificationsProvider);
});

/// State for dismissing notifications
final dismissNotificationProvider = FutureProvider.family<void, String>((ref, notificationId) async {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  await repository.dismissNotification(notificationId);
  // Invalidate related providers to refresh data
  ref.invalidate(bookingNotificationsProvider);
});

/// State for marking all notifications as read
final markAllNotificationsAsReadProvider =
    FutureProvider.family<void, String>((ref, bookingId) async {
  final repository = ref.watch(bookingTrackingRepositoryProvider);
  await repository.markAllNotificationsAsRead(bookingId);
  // Invalidate related providers
  ref.invalidate(unreadNotificationsProvider);
  ref.invalidate(bookingNotificationsProvider);
});

// Computed providers

/// Get current booking status
final currentBookingStatusProvider = Provider.family<BookingStatusType?, String>((ref, bookingId) {
  final timeline = ref.watch(bookingTimelineProvider(bookingId));
  return timeline.whenData((data) => data.currentStatus).value;
});

/// Get unread notification count
final unreadCountProvider = Provider.family<int, String>((ref, bookingId) {
  final count = ref.watch(unreadNotificationCountProvider(bookingId));
  return count.whenData((data) => data).value ?? 0;
});

/// Get sorted timeline events
final sortedTimelineEventsProvider = Provider.family<List<TimelineEvent>, String>((ref, bookingId) {
  final timeline = ref.watch(bookingTimelineProvider(bookingId));
  return timeline.whenData((data) => data.sortedEvents).value ?? [];
});

/// Get unread notifications list
final unreadNotificationListProvider = Provider.family<List<BookingNotification>, String>((ref, bookingId) {
  final notifications = ref.watch(bookingNotificationsProvider(bookingId));
  return notifications.whenData((data) => data.where((n) => !n.isRead).toList()).value ?? [];
});

/// Get if there are any unread notifications
final hasUnreadNotificationsProvider = Provider.family<bool, String>((ref, bookingId) {
  final count = ref.watch(unreadCountProvider(bookingId));
  return count > 0;
});

/// Get estimated completion time
final estimatedCompletionProvider = Provider.family<DateTime?, String>((ref, bookingId) {
  final timeline = ref.watch(bookingTimelineProvider(bookingId));
  return timeline.whenData((data) => data.estimatedCompletionTime).value;
});
