import 'package:cloud_firestore/cloud_firestore.dart';

/// Snapshot of the provider notification inbox metadata (unread counts, last item).
class NotificationInboxSummary {
  const NotificationInboxSummary({
    required this.unreadCount,
    this.lastNotificationId,
    this.lastNotificationTitle,
    this.lastNotificationAt,
    this.updatedAt,
  });

  final int unreadCount;
  final String? lastNotificationId;
  final String? lastNotificationTitle;
  final DateTime? lastNotificationAt;
  final DateTime? updatedAt;

  bool get hasUnread => unreadCount > 0;

  static const NotificationInboxSummary empty = NotificationInboxSummary(unreadCount: 0);

  factory NotificationInboxSummary.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final Map<String, dynamic>? data = snapshot.data();
    if (data == null) {
      return empty;
    }

    final Map<String, dynamic>? lastRaw =
        data['lastNotification'] as Map<String, dynamic>?;

    return NotificationInboxSummary(
      unreadCount: (data['unreadCount'] as num?)?.toInt() ?? 0,
      lastNotificationId: lastRaw != null ? lastRaw['notificationId'] as String? : null,
      lastNotificationTitle: lastRaw != null ? lastRaw['title'] as String? : null,
      lastNotificationAt: _parseDate(lastRaw?['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  NotificationInboxSummary copyWith({
    int? unreadCount,
    String? lastNotificationId,
    String? lastNotificationTitle,
    DateTime? lastNotificationAt,
    DateTime? updatedAt,
  }) {
    return NotificationInboxSummary(
      unreadCount: unreadCount ?? this.unreadCount,
      lastNotificationId: lastNotificationId ?? this.lastNotificationId,
      lastNotificationTitle: lastNotificationTitle ?? this.lastNotificationTitle,
      lastNotificationAt: lastNotificationAt ?? this.lastNotificationAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
