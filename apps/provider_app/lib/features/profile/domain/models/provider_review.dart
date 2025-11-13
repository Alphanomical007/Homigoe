import 'package:cloud_firestore/cloud_firestore.dart';

/// Lightweight view model representing a completed booking review.
class ProviderReview {
  const ProviderReview({
    required this.bookingId,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.serviceName,
    required this.createdAt,
    this.reviewerAvatarUrl,
  });

  final String bookingId;
  final String reviewerName;
  final double rating;
  final String comment;
  final String serviceName;
  final DateTime createdAt;
  final String? reviewerAvatarUrl;

  String get initials {
    final String trimmed = reviewerName.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    final List<String> parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      final String part = parts.first;
      return part.isEmpty ? '?' : part[0].toUpperCase();
    }
    final String first = parts.first.isNotEmpty ? parts.first[0] : '';
    final String last = parts.last.isNotEmpty ? parts.last[0] : '';
    final String combined = (first + last).trim();
    return combined.isEmpty ? '?' : combined.toUpperCase();
  }

  static ProviderReview? fromBookingSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final Map<String, dynamic>? data = snapshot.data();
    if (data == null) {
      return null;
    }

    final Map<String, dynamic>? review = data['review'] as Map<String, dynamic>?;
    final num? ratingValue =
        (review?['rating'] as num?) ?? (data['rating'] as num?);
    final String? comment =
        review?['comment'] as String? ?? data['reviewComment'] as String?;

    if (ratingValue == null || ratingValue <= 0) {
      return null;
    }

    final String reviewer = review?['reviewerName'] as String? ??
        data['customerName'] as String? ??
        'Verified Customer';
    final String serviceName = data['serviceName'] as String? ?? 'Service';
    final DateTime createdAt = _parseDate(
          review?['createdAt'] ?? data['completedAt'] ?? data['updatedAt'],
        ) ??
        DateTime.now();
    final String commentText = (comment ?? '').trim();

    return ProviderReview(
      bookingId: snapshot.id,
      reviewerName: reviewer,
      rating: ratingValue.toDouble(),
      comment: commentText,
      serviceName: serviceName,
      createdAt: createdAt,
      reviewerAvatarUrl: review?['reviewerAvatar'] as String? ??
          data['customerPhoto'] as String?,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }
}
