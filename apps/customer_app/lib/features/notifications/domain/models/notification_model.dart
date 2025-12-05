import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a notification in the Homigoe system
class HomigoeNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String? imageUrl;
  final Map<String, dynamic>? data;
  final NotificationType type;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? relatedEntityId;

  HomigoeNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.imageUrl,
    this.data,
    required this.type,
    required this.createdAt,
    this.readAt,
    this.relatedEntityId,
  });

  bool get isRead => readAt != null;

  /// Create a copy with modifications
  HomigoeNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    String? imageUrl,
    Map<String, dynamic>? data,
    NotificationType? type,
    DateTime? createdAt,
    DateTime? readAt,
    String? relatedEntityId,
  }) {
    return HomigoeNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      imageUrl: imageUrl ?? this.imageUrl,
      data: data ?? this.data,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      relatedEntityId: relatedEntityId ?? this.relatedEntityId,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'data': data,
      'type': type.value,
      'createdAt': Timestamp.fromDate(createdAt),
      'readAt': readAt != null ? Timestamp.fromDate(readAt!) : null,
      'relatedEntityId': relatedEntityId,
    };
  }

  /// Create from Firestore document
  factory HomigoeNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HomigoeNotification(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      imageUrl: data['imageUrl'],
      data: data['data'],
      type: NotificationType.fromValue(data['type'] ?? 'general'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      readAt: (data['readAt'] as Timestamp?)?.toDate(),
      relatedEntityId: data['relatedEntityId'],
    );
  }

  @override
  String toString() => 'HomigoeNotification(id: $id, type: $type, title: $title, isRead: $isRead)';
}

/// Types of notifications in the system
enum NotificationType {
  bookingConfirmed('booking_confirmed'),
  bookingCancelled('booking_cancelled'),
  providerAccepted('provider_accepted'),
  providerOnWay('provider_on_way'),
  providerArrived('provider_arrived'),
  jobCompleted('job_completed'),
  paymentReceived('payment_received'),
  paymentFailed('payment_failed'),
  reviewReceived('review_received'),
  promotionalOffer('promotional_offer'),
  serviceAnnouncement('service_announcement'),
  general('general');

  final String value;
  const NotificationType(this.value);

  factory NotificationType.fromValue(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => NotificationType.general,
    );
  }

  /// Get user-friendly display name
  String get displayName {
    switch (this) {
      case NotificationType.bookingConfirmed:
        return 'Booking Confirmed';
      case NotificationType.bookingCancelled:
        return 'Booking Cancelled';
      case NotificationType.providerAccepted:
        return 'Provider Accepted';
      case NotificationType.providerOnWay:
        return 'Provider On Way';
      case NotificationType.providerArrived:
        return 'Provider Arrived';
      case NotificationType.jobCompleted:
        return 'Job Completed';
      case NotificationType.paymentReceived:
        return 'Payment Received';
      case NotificationType.paymentFailed:
        return 'Payment Failed';
      case NotificationType.reviewReceived:
        return 'New Review';
      case NotificationType.promotionalOffer:
        return 'Special Offer';
      case NotificationType.serviceAnnouncement:
        return 'New Announcement';
      case NotificationType.general:
        return 'Notification';
    }
  }

  /// Get appropriate icon for notification type
  String get iconData {
    switch (this) {
      case NotificationType.bookingConfirmed:
      case NotificationType.bookingCancelled:
        return '📅';
      case NotificationType.providerAccepted:
      case NotificationType.providerOnWay:
      case NotificationType.providerArrived:
        return '📍';
      case NotificationType.jobCompleted:
        return '✅';
      case NotificationType.paymentReceived:
      case NotificationType.paymentFailed:
        return '💳';
      case NotificationType.reviewReceived:
        return '⭐';
      case NotificationType.promotionalOffer:
        return '🎁';
      case NotificationType.serviceAnnouncement:
        return '📢';
      case NotificationType.general:
        return '🔔';
    }
  }
}

/// Sample notifications for UI previews and local testing
class SampleNotifications {
  static List<HomigoeNotification> generateSampleNotifications(String userId) {
    final now = DateTime.now();
    return [
      HomigoeNotification(
        id: 'sample_1',
        userId: userId,
        title: 'Booking Confirmed',
        body: 'Your home cleaning service has been confirmed for tomorrow at 10:00 AM',
        type: NotificationType.bookingConfirmed,
        createdAt: now.subtract(const Duration(hours: 2)),
        readAt: now.subtract(const Duration(hours: 1)),
        relatedEntityId: 'booking_123',
      ),
      HomigoeNotification(
        id: 'sample_2',
        userId: userId,
        title: 'Provider On Way',
        body: 'John is on their way - arrives in 15 minutes',
        type: NotificationType.providerOnWay,
        createdAt: now.subtract(const Duration(minutes: 20)),
        imageUrl: 'https://via.placeholder.com/100',
        relatedEntityId: 'booking_123',
      ),
      HomigoeNotification(
        id: 'sample_3',
        userId: userId,
        title: 'Job Completed',
        body: 'Your home cleaning service has been completed. Please rate your experience.',
        type: NotificationType.jobCompleted,
        createdAt: now.subtract(const Duration(minutes: 5)),
        relatedEntityId: 'booking_123',
      ),
      HomigoeNotification(
        id: 'sample_4',
        userId: userId,
        title: 'Special Offer: 20% Off',
        body: 'Get 20% off on your next plumbing service! Use code SAVE20',
        type: NotificationType.promotionalOffer,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      HomigoeNotification(
        id: 'sample_5',
        userId: userId,
        title: 'New Announcement',
        body: 'We now offer same-day emergency services in your area',
        type: NotificationType.serviceAnnouncement,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }
}
