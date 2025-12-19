import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

/// Service for managing reviews with Firestore persistence
class ReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _reviewsCollection => _firestore.collection('reviews');
  CollectionReference get _bookingsCollection => _firestore.collection('bookings');

  /// Submit a new review
  Future<void> submitReview(Review review) async {
    try {
      // 1. Save review to reviews collection
      await _reviewsCollection.doc(review.id).set(review.toJson());

      // 2. Update booking with review status
      await _bookingsCollection.doc(review.bookingId).update({
        'reviewStatus': {
          'submitted': true,
          'dismissed': false,
          'reviewId': review.id,
          'submittedAt': Timestamp.now(),
        }
      });
      
      // Note: Provider stats aggregation usually happens via Cloud Functions
      // to avoid race conditions and complex client-side logic.
    } catch (e) {
      throw Exception('Failed to submit review: $e');
    }
  }

  /// Dismiss review prompt for a booking
  Future<void> dismissReview(String bookingId) async {
    try {
      await _bookingsCollection.doc(bookingId).update({
        'reviewStatus': {
          'submitted': false,
          'dismissed': true,
          'dismissedAt': Timestamp.now(),
        }
      });
    } catch (e) {
      throw Exception('Failed to dismiss review: $e');
    }
  }

  /// Check if a booking has been reviewed (or dismissed)
  /// Note: Ideally stick to checking the Booking object directly.
  /// This method fetches fresh data from Firestore.
  Future<bool> hasBookingBeenReviewedOrDismissed(String bookingId) async {
    try {
      final doc = await _bookingsCollection.doc(bookingId).get();
      if (!doc.exists) return false;
      
      final data = doc.data() as Map<String, dynamic>;
      final status = data['reviewStatus'] as Map<String, dynamic>?;
      
      if (status == null) return false;
      
      return (status['submitted'] ?? false) == true || 
             (status['dismissed'] ?? false) == true;
    } catch (e) {
      return false;
    }
  }
  
  // Legacy method compatibility - returns true if reviewed OR dismissed to prevent popping up
  bool hasBookingBeenReviewed(String bookingId) {
    // This synchronous check is inherently flawed for async data.
    // Deprecated. Use booking.reviewStatus in widgets instead.
    return false; 
  }

  /// Get all reviews for a provider
  Future<List<Review>> getProviderReviews(String providerId) async {
    try {
      final snapshot = await _reviewsCollection
          .where('providerId', isEqualTo: providerId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Review.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Return empty list on error
      return [];
    }
  }

  /// Get provider rating statistics
  Future<ProviderRatingStats> getProviderRatingStats(String providerId) async {
    try {
      final reviews = await getProviderReviews(providerId);
      
      if (reviews.isEmpty) {
        return ProviderRatingStats(
          averageRating: 0.0,
          totalReviews: 0,
          ratingDistribution: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
        );
      }

      // Calculate average rating
      final totalRating = reviews.fold<int>(0, (currentSum, review) => currentSum + review.rating);
      final averageRating = totalRating / reviews.length;

      // Calculate rating distribution
      final distribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
      for (final review in reviews) {
        distribution[review.rating] = (distribution[review.rating] ?? 0) + 1;
      }

      return ProviderRatingStats(
        averageRating: averageRating,
        totalReviews: reviews.length,
        ratingDistribution: distribution,
      );
    } catch (e) {
      return ProviderRatingStats(
        averageRating: 0.0,
        totalReviews: 0,
        ratingDistribution: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
      );
    }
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
    
    ratingDistribution.forEach((rating, currentCount) {
      if (currentCount > maxCount) {
        maxCount = currentCount;
        mostCommon = rating;
      }
    });
    
    return mostCommon;
  }
}