/// Review model for storing customer feedback
class Review {
  final String id;
  final String bookingId;
  final String customerId;
  final String providerId;
  final String providerName;
  final String serviceName;
  final int rating; // 1-5 stars (overall rating)
  final String? comment;
  final DateTime createdAt;
  final bool isAnonymous;
  
  // Detailed ratings breakdown (optional)
  final int? qualityRating; // Quality of work (1-5)
  final int? punctualityRating; // On-time arrival (1-5)
  final int? communicationRating; // Communication skills (1-5)
  final int? professionalismRating; // Professional behavior (1-5)
  final int? valueForMoneyRating; // Value for money (1-5)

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
    this.qualityRating,
    this.punctualityRating,
    this.communicationRating,
    this.professionalismRating,
    this.valueForMoneyRating,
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
      qualityRating: json['qualityRating'],
      punctualityRating: json['punctualityRating'],
      communicationRating: json['communicationRating'],
      professionalismRating: json['professionalismRating'],
      valueForMoneyRating: json['valueForMoneyRating'],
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
      if (qualityRating != null) 'qualityRating': qualityRating,
      if (punctualityRating != null) 'punctualityRating': punctualityRating,
      if (communicationRating != null) 'communicationRating': communicationRating,
      if (professionalismRating != null) 'professionalismRating': professionalismRating,
      if (valueForMoneyRating != null) 'valueForMoneyRating': valueForMoneyRating,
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
    int? qualityRating,
    int? punctualityRating,
    int? communicationRating,
    int? professionalismRating,
    int? valueForMoneyRating,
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
      qualityRating: qualityRating ?? this.qualityRating,
      punctualityRating: punctualityRating ?? this.punctualityRating,
      communicationRating: communicationRating ?? this.communicationRating,
      professionalismRating: professionalismRating ?? this.professionalismRating,
      valueForMoneyRating: valueForMoneyRating ?? this.valueForMoneyRating,
    );
  }
  
  /// Check if detailed ratings are available
  bool get hasDetailedRatings {
    return qualityRating != null ||
        punctualityRating != null ||
        communicationRating != null ||
        professionalismRating != null ||
        valueForMoneyRating != null;
  }
  
  /// Calculate average of detailed ratings (if available)
  double? get detailedRatingsAverage {
    if (!hasDetailedRatings) return null;
    
    final ratings = [
      qualityRating,
      punctualityRating,
      communicationRating,
      professionalismRating,
      valueForMoneyRating,
    ].whereType<int>();
    
    if (ratings.isEmpty) return null;
    
    return ratings.reduce((a, b) => a + b) / ratings.length;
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