import 'package:cloud_firestore/cloud_firestore.dart';

/// Enum for booking status types
enum BookingStatusType {
  pending('Pending'),
  searching('Finding Provider'),
  confirmed('Confirmed'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled');

  final String displayName;
  const BookingStatusType(this.displayName);

  /// Get color code for status display
  String get colorCode {
    switch (this) {
      case BookingStatusType.pending:
        return '#9E9E9E'; // Grey
      case BookingStatusType.searching:
        return '#FFA500'; // Orange
      case BookingStatusType.confirmed:
        return '#4CAF50'; // Green
      case BookingStatusType.inProgress:
        return '#2196F3'; // Blue
      case BookingStatusType.completed:
        return '#8BC34A'; // Light Green
      case BookingStatusType.cancelled:
        return '#F44336'; // Red
    }
  }

  /// Get icon path for status
  String get iconPath {
    switch (this) {
      case BookingStatusType.pending:
        return 'assets/icons/status_pending.png';
      case BookingStatusType.searching:
        return 'assets/icons/status_searching.png'; // Need to ensure asset exists or reuse pending
      case BookingStatusType.confirmed:
        return 'assets/icons/status_confirmed.png';
      case BookingStatusType.inProgress:
        return 'assets/icons/status_in_progress.png';
      case BookingStatusType.completed:
        return 'assets/icons/status_completed.png';
      case BookingStatusType.cancelled:
        return 'assets/icons/status_cancelled.png';
    }
  }
}

/// Represents a booking status update event
class BookingStatusUpdate {
  final String id;
  final String bookingId;
  final BookingStatusType status;
  final DateTime timestamp;
  final String? message;
  final String? updatedBy; // Provider ID or system
  final Map<String, dynamic>? metadata;

  BookingStatusUpdate({
    required this.id,
    required this.bookingId,
    required this.status,
    required this.timestamp,
    this.message,
    this.updatedBy,
    this.metadata,
  });

  /// Create from Firestore document
  factory BookingStatusUpdate.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingStatusUpdate(
      id: doc.id,
      bookingId: data['bookingId'] as String,
      status: _parseStatus(data['status'] as String),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      message: data['message'] as String?,
      updatedBy: data['updatedBy'] as String?,
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'bookingId': bookingId,
      'status': status.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'message': message,
      'updatedBy': updatedBy,
      'metadata': metadata,
    };
  }

  BookingStatusUpdate copyWith({
    String? id,
    String? bookingId,
    BookingStatusType? status,
    DateTime? timestamp,
    String? message,
    String? updatedBy,
    Map<String, dynamic>? metadata,
  }) {
    return BookingStatusUpdate(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      message: message ?? this.message,
      updatedBy: updatedBy ?? this.updatedBy,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BookingStatusUpdate &&
        other.id == id &&
        other.bookingId == bookingId &&
        other.status == status &&
        other.timestamp == timestamp &&
        other.message == message &&
        other.updatedBy == updatedBy &&
        other.metadata == metadata;
  }

  @override
  int get hashCode {
    return Object.hash(id, bookingId, status, timestamp, message, updatedBy, metadata);
  }

  @override
  String toString() {
    return 'BookingStatusUpdate(id: $id, bookingId: $bookingId, status: ${status.displayName}, timestamp: $timestamp, message: $message)';
  }

  /// Parse status string to enum
  static BookingStatusType _parseStatus(String statusString) {
    switch (statusString) {
      case 'pending':
        return BookingStatusType.pending;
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
