import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/notification_model.dart';

/// Repository for notification operations
class NotificationRepository {
  final FirebaseFirestore _firestore;

  NotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get notifications collection reference for a user
  CollectionReference<Map<String, dynamic>> _userNotificationsCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('notifications');
  }

  /// Listen to unread notifications stream
  Stream<List<HomigoeNotification>> watchUnreadNotifications(String userId) {
    return _userNotificationsCollection(userId)
        .where('readAt', isNull: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => HomigoeNotification.fromFirestore(doc)).toList());
  }

  /// Listen to all notifications (with pagination)
  Stream<List<HomigoeNotification>> watchNotifications(
    String userId, {
    int limit = 50,
  }) {
    return _userNotificationsCollection(userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => HomigoeNotification.fromFirestore(doc)).toList());
  }

  /// Mark notification as read
  Future<void> markAsRead(String userId, String notificationId) async {
    await _userNotificationsCollection(userId).doc(notificationId).update({
      'readAt': Timestamp.now(),
    });
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    final batch = _firestore.batch();
    final unread = await _userNotificationsCollection(userId)
        .where('readAt', isNull: true)
        .get();

    for (final doc in unread.docs) {
      batch.update(doc.reference, {'readAt': Timestamp.now()});
    }

    await batch.commit();
  }

  /// Delete notification
  Future<void> deleteNotification(String userId, String notificationId) async {
    await _userNotificationsCollection(userId).doc(notificationId).delete();
  }

  /// Clear all notifications for a user
  Future<void> clearAllNotifications(String userId) async {
    final batch = _firestore.batch();
    final all = await _userNotificationsCollection(userId).get();

    for (final doc in all.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  /// Send a test notification (for development)
  Future<void> sendTestNotification(
    String userId, {
    required String title,
    required String body,
    required NotificationType type,
  }) async {
    await _userNotificationsCollection(userId).add({
      'userId': userId,
      'title': title,
      'body': body,
      'type': type.value,
      'createdAt': Timestamp.now(),
      'readAt': null,
    });
  }

  /// Get unread count
  Future<int> getUnreadCount(String userId) async {
    final snapshot = await _userNotificationsCollection(userId)
        .where('readAt', isNull: true)
        .count()
        .get();
    return snapshot.count ?? 0;
  }
}

/// Riverpod provider for notification repository
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});
