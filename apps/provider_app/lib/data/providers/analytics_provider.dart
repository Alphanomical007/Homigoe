import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Analytics metrics data model
class AnalyticsMetrics {
  final double weeklyRevenue;
  final double revenueTrendPercent;
  final int monthlyBookings;
  final double bookingsTrendPercent;
  final double rating;
  final int reviewCount;
  final double completionRate;
  final double completionTrendPercent;
  final DateTime lastUpdated;

  const AnalyticsMetrics({
    required this.weeklyRevenue,
    required this.revenueTrendPercent,
    required this.monthlyBookings,
    required this.bookingsTrendPercent,
    required this.rating,
    required this.reviewCount,
    required this.completionRate,
    required this.completionTrendPercent,
    required this.lastUpdated,
  });

  /// Factory constructor to parse from Firestore document
  factory AnalyticsMetrics.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AnalyticsMetrics(
      weeklyRevenue: (data['weeklyRevenue'] as num?)?.toDouble() ?? 0.0,
      revenueTrendPercent: (data['revenueTrendPercent'] as num?)?.toDouble() ?? 0.0,
      monthlyBookings: data['monthlyBookings'] as int? ?? 0,
      bookingsTrendPercent: (data['bookingsTrendPercent'] as num?)?.toDouble() ?? 0.0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: data['reviewCount'] as int? ?? 0,
      completionRate: (data['completionRate'] as num?)?.toDouble() ?? 0.0,
      completionTrendPercent: (data['completionTrendPercent'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Factory for demo data
  factory AnalyticsMetrics.demo() {
    return AnalyticsMetrics(
      weeklyRevenue: 3200.00,
      revenueTrendPercent: 12.5,
      monthlyBookings: 48,
      bookingsTrendPercent: 8.3,
      rating: 4.8,
      reviewCount: 124,
      completionRate: 96.7,
      completionTrendPercent: -2.1,
      lastUpdated: DateTime.now(),
    );
  }

  /// Copy with method for immutability
  AnalyticsMetrics copyWith({
    double? weeklyRevenue,
    double? revenueTrendPercent,
    int? monthlyBookings,
    double? bookingsTrendPercent,
    double? rating,
    int? reviewCount,
    double? completionRate,
    double? completionTrendPercent,
    DateTime? lastUpdated,
  }) {
    return AnalyticsMetrics(
      weeklyRevenue: weeklyRevenue ?? this.weeklyRevenue,
      revenueTrendPercent: revenueTrendPercent ?? this.revenueTrendPercent,
      monthlyBookings: monthlyBookings ?? this.monthlyBookings,
      bookingsTrendPercent: bookingsTrendPercent ?? this.bookingsTrendPercent,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      completionRate: completionRate ?? this.completionRate,
      completionTrendPercent: completionTrendPercent ?? this.completionTrendPercent,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  String toString() => 'AnalyticsMetrics(revenue: $weeklyRevenue, bookings: $monthlyBookings, rating: $rating, completion: $completionRate%)';
}

/// Riverpod provider for real-time analytics metrics
/// Returns live analytics data from Firestore or demo data if not available
final analyticsProvider = StreamProvider.family.autoDispose<AnalyticsMetrics, String>((ref, providerId) {
  try {
    if (providerId.isEmpty) {
      // Return demo data if no provider ID provided
      return Stream.value(AnalyticsMetrics.demo());
    }

    // Stream real-time analytics from Firestore
    return FirebaseFirestore.instance
        .collection('providers')
        .doc(providerId)
        .collection('analytics')
        .doc('metrics')
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) {
            // Return demo data if document doesn't exist
            return AnalyticsMetrics.demo();
          }
          return AnalyticsMetrics.fromFirestore(snapshot);
        })
        .handleError((error) {
          // Return demo data on failure
          return AnalyticsMetrics.demo();
        });
  } catch (error) {
    // Return demo data on any exception
    return Stream.value(AnalyticsMetrics.demo());
  }
});

/// Alternate provider for one-time fetch
final analyticsSnapshotProvider = FutureProvider.family.autoDispose<AnalyticsMetrics, String>((ref, providerId) async {
  try {
    if (providerId.isEmpty) {
      return AnalyticsMetrics.demo();
    }

    final snapshot = await FirebaseFirestore.instance
        .collection('providers')
        .doc(providerId)
        .collection('analytics')
        .doc('metrics')
        .get();

    if (!snapshot.exists) {
      return AnalyticsMetrics.demo();
    }

    return AnalyticsMetrics.fromFirestore(snapshot);
  } catch (error) {
    // Error handled gracefully with demo data
    return AnalyticsMetrics.demo();
  }
});

/// Formatted weekly revenue with currency
final weeklyRevenueFormattedProvider = Provider.family.autoDispose<String, String>((ref, providerId) {
  final analytics = ref.watch(analyticsProvider(providerId));
  return analytics.when(
    data: (data) => '\$${data.weeklyRevenue.toStringAsFixed(2)}',
    loading: () => 'Loading...',
    error: (err, stack) => '\$0.00',
  );
});

/// Revenue trend with positive/negative indicator
final revenueTrendProvider = Provider.family.autoDispose<({double percent, bool isPositive}), String>((ref, providerId) {
  final analytics = ref.watch(analyticsProvider(providerId));
  return analytics.when(
    data: (data) => (percent: data.revenueTrendPercent, isPositive: data.revenueTrendPercent >= 0),
    loading: () => (percent: 0.0, isPositive: false),
    error: (err, stack) => (percent: 0.0, isPositive: false),
  );
});

/// Monthly bookings with trend
final monthlyBookingsTrendProvider = Provider.family.autoDispose<({int count, bool isPositive}), String>((ref, providerId) {
  final analytics = ref.watch(analyticsProvider(providerId));
  return analytics.when(
    data: (data) => (count: data.monthlyBookings, isPositive: data.bookingsTrendPercent >= 0),
    loading: () => (count: 0, isPositive: false),
    error: (err, stack) => (count: 0, isPositive: false),
  );
});

/// Provider rating
final ratingProvider = Provider.family.autoDispose<double, String>((ref, providerId) {
  final analytics = ref.watch(analyticsProvider(providerId));
  return analytics.when(
    data: (data) => data.rating,
    loading: () => 0.0,
    error: (err, stack) => 0.0,
  );
});

/// Review count
final reviewCountProvider = Provider.family.autoDispose<int, String>((ref, providerId) {
  final analytics = ref.watch(analyticsProvider(providerId));
  return analytics.when(
    data: (data) => data.reviewCount,
    loading: () => 0,
    error: (err, stack) => 0,
  );
});

/// Completion rate with trend
final completionRateTrendProvider = Provider.family.autoDispose<({double percent, bool isPositive}), String>((ref, providerId) {
  final analytics = ref.watch(analyticsProvider(providerId));
  return analytics.when(
    data: (data) => (percent: data.completionRate, isPositive: data.completionTrendPercent >= 0),
    loading: () => (percent: 0.0, isPositive: false),
    error: (err, stack) => (percent: 0.0, isPositive: false),
  );
});
