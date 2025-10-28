import 'package:cloud_firestore/cloud_firestore.dart';

/// Types of booking notifications
enum BookingNotificationType {
  statusUpdate('Status Update'),
  providerMessage('Provider Message'),
  systemAlert('System Alert'),
  paymentConfirmation('Payment Confirmation'),
  reminder('Reminder'),
  rescheduled('Rescheduled'),
  cancelled('Cancelled');

  final String displayName;
  const BookingNotificationType(this.displayName);

  /// Get icon name for notification type
  String get iconName {
    switch (this) {
      case BookingNotificationType.statusUpdate:
        return 'update';
      case BookingNotificationType.providerMessage:
        return 'message';
      case BookingNotificationType.systemAlert:
        return 'alert';
      case BookingNotificationType.paymentConfirmation:
        return 'payment';
      case BookingNotificationType.reminder:
        return 'clock';
      case BookingNotificationType.rescheduled:
        return 'calendar';
      case BookingNotificationType.cancelled:
        return 'cancel';
    }
  }
}

/// Represents a notification for a booking
class BookingNotification {
  final String id;
  final String bookingId;
  final BookingNotificationType type;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;
  final String? actionUrl;
  final Map<String, dynamic>? data;
  final DateTime? dismissedAt;

  BookingNotification({
    required this.id,
    required this.bookingId,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
    this.actionUrl,
    this.data,
    this.dismissedAt,
  });

  /// Create from Firestore document
  factory BookingNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingNotification(
      id: doc.id,
      bookingId: data['bookingId'] as String,
      type: _parseNotificationType(data['type'] as String),
      title: data['title'] as String,
      body: data['body'] as String,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isRead: data['isRead'] as bool? ?? false,
      actionUrl: data['actionUrl'] as String?,
      data: data['data'] as Map<String, dynamic>?,
      dismissedAt: data['dismissedAt'] != null
          ? (data['dismissedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'bookingId': bookingId,
      'type': type.name,
      'title': title,
      'body': body,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'actionUrl': actionUrl,
      'data': data,
      'dismissedAt': dismissedAt != null ? Timestamp.fromDate(dismissedAt!) : null,
    };
  }

  /// Mark notification as read
  BookingNotification markAsRead() {
    return copyWith(isRead: true);
  }

  /// Mark notification as dismissed
  BookingNotification markAsDismissed() {
    return copyWith(dismissedAt: DateTime.now());
  }

  BookingNotification copyWith({
    String? id,
    String? bookingId,
    BookingNotificationType? type,
    String? title,
    String? body,
    DateTime? timestamp,
    bool? isRead,
    String? actionUrl,
    Map<String, dynamic>? data,
    DateTime? dismissedAt,
  }) {
    return BookingNotification(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      actionUrl: actionUrl ?? this.actionUrl,
      data: data ?? this.data,
      dismissedAt: dismissedAt ?? this.dismissedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BookingNotification &&
        other.id == id &&
        other.bookingId == bookingId &&
        other.type == type &&
        other.title == title &&
        other.body == body &&
        other.timestamp == timestamp &&
        other.isRead == isRead &&
        other.actionUrl == actionUrl &&
        other.data == data &&
        other.dismissedAt == dismissedAt;
  }

  @override
  int get hashCode {
    return Object.hash(id, bookingId, type, title, body, timestamp, isRead, actionUrl, data, dismissedAt);
  }

  @override
  String toString() {
    return 'BookingNotification(id: $id, bookingId: $bookingId, type: ${type.displayName}, title: $title, isRead: $isRead)';
  }

  /// Parse notification type from string
  static BookingNotificationType _parseNotificationType(String typeString) {
    switch (typeString) {
      case 'statusUpdate':
        return BookingNotificationType.statusUpdate;
      case 'providerMessage':
        return BookingNotificationType.providerMessage;
      case 'systemAlert':
        return BookingNotificationType.systemAlert;
      case 'paymentConfirmation':
        return BookingNotificationType.paymentConfirmation;
      case 'reminder':
        return BookingNotificationType.reminder;
      case 'rescheduled':
        return BookingNotificationType.rescheduled;
      case 'cancelled':
        return BookingNotificationType.cancelled;
      default:
        return BookingNotificationType.systemAlert;
    }
  }
}
