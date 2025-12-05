import '../models/review.dart';

/// Service for managing reviews
class ReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  // In-memory storage (replace with persistent backend integration)
  final Map<String, Review> _reviews = {};
  final Map<String, List<Review>> _bookingReviews = {};
  final Map<String, List<Review>> _providerReviews = {};

  /// Submit a new review
  Future<void> submitReview(Review review) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Store review
    _reviews[review.id] = review;

    // Index by booking ID
    if (!_bookingReviews.containsKey(review.bookingId)) {
      _bookingReviews[review.bookingId] = [];
    }
    _bookingReviews[review.bookingId]!.add(review);

    // Index by provider ID
    if (!_providerReviews.containsKey(review.providerId)) {
      _providerReviews[review.providerId] = [];
    }
    _providerReviews[review.providerId]!.add(review);
  }

  /// Get review for a specific booking
  Review? getReviewForBooking(String bookingId) {
    final reviews = _bookingReviews[bookingId];
    return reviews?.isNotEmpty == true ? reviews!.first : null;
  }

  /// Check if a booking has been reviewed
  bool hasBookingBeenReviewed(String bookingId) {
    return _bookingReviews.containsKey(bookingId) && 
           _bookingReviews[bookingId]!.isNotEmpty;
  }

  /// Get all reviews for a provider
  List<Review> getProviderReviews(String providerId) {
    return _providerReviews[providerId] ?? [];
  }

  /// Get provider rating statistics
  ProviderRatingStats getProviderRatingStats(String providerId) {
    final reviews = getProviderReviews(providerId);
    
    if (reviews.isEmpty) {
      return ProviderRatingStats(
        averageRating: 0.0,
        totalReviews: 0,
        ratingDistribution: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
      );
    }

    // Calculate average rating
    final totalRating = reviews.fold<int>(0, (sum, review) => sum + review.rating);
    final averageRating = totalRating / reviews.length;

    // Calculate rating distribution
    final distribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final review in reviews) {
      distribution[review.rating] = distribution[review.rating]! + 1;
    }

    return ProviderRatingStats(
      averageRating: averageRating,
      totalReviews: reviews.length,
      ratingDistribution: distribution,
    );
  }

  /// Update existing review
  Future<void> updateReview(Review updatedReview) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (_reviews.containsKey(updatedReview.id)) {
      _reviews[updatedReview.id] = updatedReview;

      // Update in booking reviews
      final bookingReviews = _bookingReviews[updatedReview.bookingId];
      if (bookingReviews != null) {
        final index = bookingReviews.indexWhere((r) => r.id == updatedReview.id);
        if (index != -1) {
          bookingReviews[index] = updatedReview;
        }
      }

      // Update in provider reviews
      final providerReviews = _providerReviews[updatedReview.providerId];
      if (providerReviews != null) {
        final index = providerReviews.indexWhere((r) => r.id == updatedReview.id);
        if (index != -1) {
          providerReviews[index] = updatedReview;
        }
      }
    }
  }

  /// Delete review
  Future<void> deleteReview(String reviewId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final review = _reviews[reviewId];
    if (review != null) {
      // Remove from main storage
      _reviews.remove(reviewId);

      // Remove from booking reviews
      _bookingReviews[review.bookingId]?.removeWhere((r) => r.id == reviewId);

      // Remove from provider reviews
      _providerReviews[review.providerId]?.removeWhere((r) => r.id == reviewId);
    }
  }

  /// Clear all reviews (for testing)
  void clearAllReviews() {
    _reviews.clear();
    _bookingReviews.clear();
    _providerReviews.clear();
  }
}

/// Provider rating statistics
class ProviderRatingStats {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution;

  ProviderRatingStats({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
  });

  /// Get percentage for a specific rating
  double getRatingPercentage(int rating) {
    if (totalReviews == 0) return 0.0;
    return (ratingDistribution[rating] ?? 0) / totalReviews * 100;
  }

  /// Get most common rating
  int get mostCommonRating {
    if (totalReviews == 0) return 5;
    
    int maxCount = 0;
    int mostCommon = 5;
    
    ratingDistribution.forEach((rating, count) {
      if (count > maxCount) {
        maxCount = count;
        mostCommon = rating;
      }
    });
    
    return mostCommon;
  }
}