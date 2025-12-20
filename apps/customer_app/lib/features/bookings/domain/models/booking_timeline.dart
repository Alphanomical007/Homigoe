import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking_status_update.dart';

/// Represents a single event in the booking timeline
class TimelineEvent {
  final String id;
  final BookingStatusType status;
  final DateTime timestamp;
  final String title;
  final String description;
  final String? iconUrl;
  final bool isCompleted;

  TimelineEvent({
    required this.id,
    required this.status,
    required this.timestamp,
    required this.title,
    required this.description,
    this.iconUrl,
    required this.isCompleted,
  });

  /// Create from booking status update
  factory TimelineEvent.fromStatusUpdate(BookingStatusUpdate update) {
    return TimelineEvent(
      id: update.id,
      status: update.status,
      timestamp: update.timestamp,
      title: update.status.displayName,
      description: update.message ?? 'Status updated to ${update.status.displayName}',
      iconUrl: null,
      isCompleted: update.status != BookingStatusType.pending,
    );
  }

  /// Create from Firestore document
  factory TimelineEvent.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TimelineEvent(
      id: doc.id,
      status: _parseStatus(data['status'] as String),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      title: data['title'] as String,
      description: data['description'] as String,
      iconUrl: data['iconUrl'] as String?,
      isCompleted: data['isCompleted'] as bool? ?? false,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'status': status.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'title': title,
      'description': description,
      'iconUrl': iconUrl,
      'isCompleted': isCompleted,
    };
  }

  TimelineEvent copyWith({
    String? id,
    BookingStatusType? status,
    DateTime? timestamp,
    String? title,
    String? description,
    String? iconUrl,
    bool? isCompleted,
  }) {
    return TimelineEvent(
      id: id ?? this.id,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      title: title ?? this.title,
      description: description ?? this.description,
      iconUrl: iconUrl ?? this.iconUrl,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimelineEvent &&
        other.id == id &&
        other.status == status &&
        other.timestamp == timestamp &&
        other.title == title &&
        other.description == description &&
        other.iconUrl == iconUrl &&
        other.isCompleted == isCompleted;
  }

  @override
  int get hashCode {
    return Object.hash(id, status, timestamp, title, description, iconUrl, isCompleted);
  }

  @override
  String toString() {
    return 'TimelineEvent(id: $id, status: ${status.displayName}, timestamp: $timestamp, title: $title, isCompleted: $isCompleted)';
  }

  static BookingStatusType _parseStatus(String statusString) {
    switch (statusString) {
      case 'pending':
        return BookingStatusType.pending;
      case 'searching':
      case 'SEARCHING':
        return BookingStatusType.searching;
      case 'confirmed':
        return BookingStatusType.confirmed;
      case 'inProgress':
        return BookingStatusType.inProgress;
      case 'completed':
        return BookingStatusType.completed;
      case 'cancelled':
        return BookingStatusType.cancelled;
      default:
        return BookingStatusType.pending;
    }
  }
}

/// Represents complete booking timeline
class BookingTimeline {
  final String id;
  final String bookingId;
  final List<TimelineEvent> events;
  final DateTime createdAt;
  final DateTime? lastUpdatedAt;

  BookingTimeline({
    required this.id,
    required this.bookingId,
    required this.events,
    required this.createdAt,
    this.lastUpdatedAt,
  });

  /// Get current status from latest event
  BookingStatusType get currentStatus {
    if (events.isEmpty) return BookingStatusType.pending;
    return events.last.status;
  }

  /// Get events sorted by timestamp (newest first)
  List<TimelineEvent> get sortedEvents {
    final sorted = List<TimelineEvent>.from(events);
    sorted.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted;
  }

  /// Get estimated completion time
  DateTime? get estimatedCompletionTime {
    // If not yet started, add estimated duration
    if (currentStatus == BookingStatusType.pending || currentStatus == BookingStatusType.confirmed) {
      return DateTime.now().add(const Duration(hours: 24));
    }
    return null;
  }

  /// Create from Firestore document
  factory BookingTimeline.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final eventsList = (data['events'] as List<dynamic>?)
            ?.map((e) => TimelineEvent.fromFirestore(e as DocumentSnapshot))
            .toList() ??
        [];

    return BookingTimeline(
      id: doc.id,
      bookingId: data['bookingId'] as String,
      events: eventsList,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastUpdatedAt: data['lastUpdatedAt'] != null
          ? (data['lastUpdatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'bookingId': bookingId,
      'events': events.map((e) => e.toFirestore()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdatedAt': lastUpdatedAt != null ? Timestamp.fromDate(lastUpdatedAt!) : null,
    };
  }

  BookingTimeline copyWith({
    String? id,
    String? bookingId,
    List<TimelineEvent>? events,
    DateTime? createdAt,
    DateTime? lastUpdatedAt,
  }) {
    return BookingTimeline(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      events: events ?? this.events,
      createdAt: createdAt ?? this.createdAt,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BookingTimeline &&
        other.id == id &&
        other.bookingId == bookingId &&
        other.events == events &&
        other.createdAt == createdAt &&
        other.lastUpdatedAt == lastUpdatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(id, bookingId, events, createdAt, lastUpdatedAt);
  }

  @override
  String toString() {
    return 'BookingTimeline(id: $id, bookingId: $bookingId, currentStatus: ${currentStatus.displayName}, events: ${events.length})';
  }
}
