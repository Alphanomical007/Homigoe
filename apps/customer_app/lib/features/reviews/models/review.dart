/// Review model for storing customer feedback
class Review {
  final String id;
  final String bookingId;
  final String customerId;
  final String providerId;
  final String providerName;
  final String serviceName;
  final int rating; // 1-5 stars
  final String? comment;
  final DateTime createdAt;
  final bool isAnonymous;

  Review({
    required this.id,
    required this.bookingId,
    required this.customerId,
    required this.providerId,
    required this.providerName,
    required this.serviceName,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.isAnonymous = false,
  });

  /// Create Review from JSON
  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? '',
      bookingId: json['bookingId'] ?? '',
      customerId: json['customerId'] ?? '',
      providerId: json['providerId'] ?? '',
      providerName: json['providerName'] ?? '',
      serviceName: json['serviceName'] ?? '',
      rating: json['rating'] ?? 5,
      comment: json['comment'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      isAnonymous: json['isAnonymous'] ?? false,
    );
  }

  /// Convert Review to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingId': bookingId,
      'customerId': customerId,
      'providerId': providerId,
      'providerName': providerName,
      'serviceName': serviceName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'isAnonymous': isAnonymous,
    };
  }

  /// Create a copy with updated fields
  Review copyWith({
    String? id,
    String? bookingId,
    String? customerId,
    String? providerId,
    String? providerName,
    String? serviceName,
    int? rating,
    String? comment,
    DateTime? createdAt,
    bool? isAnonymous,
  }) {
    return Review(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      customerId: customerId ?? this.customerId,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      serviceName: serviceName ?? this.serviceName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      isAnonymous: isAnonymous ?? this.isAnonymous,
    );
  }

  /// Get star display string
  String get starString => '⭐' * rating;

  /// Check if review has comment
  bool get hasComment => comment != null && comment!.trim().isNotEmpty;

    /// Get formatted creation date
  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final day = createdAt.day;
    final month = months[createdAt.month - 1];
    final year = createdAt.year;
    
    return '$day $month $year';
  }

  /// Get rating description text
  String get ratingDescription {
    switch (rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return 'Not Rated';
    }
  }
}