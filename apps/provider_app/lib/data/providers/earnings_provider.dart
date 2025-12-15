import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Real-time earnings data model
class EarningsData {
  final double totalEarnings;
  final double todayEarnings;
  final double weeklyEarnings;
  final int completedJobs;
  final int pendingJobs;
  final DateTime lastUpdated;

  const EarningsData({
    required this.totalEarnings,
    required this.todayEarnings,
    required this.weeklyEarnings,
    required this.completedJobs,
    required this.pendingJobs,
    required this.lastUpdated,
  });

  /// Factory constructor to parse from Firestore document
  factory EarningsData.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EarningsData(
      totalEarnings: (data['totalEarnings'] as num?)?.toDouble() ?? 0.0,
      todayEarnings: (data['todayEarnings'] as num?)?.toDouble() ?? 0.0,
      weeklyEarnings: (data['weeklyEarnings'] as num?)?.toDouble() ?? 0.0,
      completedJobs: data['completedJobs'] as int? ?? 0,
      pendingJobs: data['pendingJobs'] as int? ?? 0,
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Factory for empty/initial data
  factory EarningsData.empty() {
    return EarningsData(
      totalEarnings: 0.0,
      todayEarnings: 0.0,
      weeklyEarnings: 0.0,
      completedJobs: 0,
      pendingJobs: 0,
      lastUpdated: DateTime.now(),
    );
  }

  /// Copy with method for immutability
  EarningsData copyWith({
    double? totalEarnings,
    double? todayEarnings,
    double? weeklyEarnings,
    int? completedJobs,
    int? pendingJobs,
    DateTime? lastUpdated,
  }) {
    return EarningsData(
      totalEarnings: totalEarnings ?? this.totalEarnings,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      weeklyEarnings: weeklyEarnings ?? this.weeklyEarnings,
      completedJobs: completedJobs ?? this.completedJobs,
      pendingJobs: pendingJobs ?? this.pendingJobs,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  String toString() => 'EarningsData(total: $totalEarnings, today: $todayEarnings, weekly: $weeklyEarnings, completed: $completedJobs, pending: $pendingJobs)';
}

/// Riverpod provider for real-time earnings stream
/// Returns live earnings data from Firestore or empty data if not available
/// 
/// Usage: ref.watch(earningsProvider('providerId'))
final earningsProvider = StreamProvider.family.autoDispose<EarningsData, String>((ref, providerId) {
  try {
    if (providerId.isEmpty) {
      // Return empty data if no provider ID provided
      return Stream.value(EarningsData.empty());
    }

    // Stream real-time earnings from Firestore
    return FirebaseFirestore.instance
        .collection('providers')
        .doc(providerId)
        .collection('earnings')
        .doc('summary')
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) {
            // Return empty data if document doesn't exist
            return EarningsData.empty();
          }
          return EarningsData.fromFirestore(snapshot);
        })
        .handleError((error) {
          // Log error and return empty data on failure
          // print('Error fetching earnings: $error');
          return EarningsData.empty();
        });
  } catch (error) {
    // Return empty data on any exception
    // print('Exception in earningsProvider: $error');
    return Stream.value(EarningsData.empty());
  }
});

/// Alternate provider that uses FutureProvider for one-time fetch
/// Useful if real-time streaming isn't needed
final earningsSnapshotProvider = FutureProvider.family.autoDispose<EarningsData, String>((ref, providerId) async {
  try {
    if (providerId.isEmpty) {
      return EarningsData.empty();
    }

    final snapshot = await FirebaseFirestore.instance
        .collection('providers')
        .doc(providerId)
        .collection('earnings')
        .doc('summary')
        .get();

    if (!snapshot.exists) {
      return EarningsData.empty();
    }

    return EarningsData.fromFirestore(snapshot);
  } catch (error) {
    // Error handled gracefully with empty data
    return EarningsData.empty();
  }
});

/// Provider that formats earnings as currency string
final earningsFormattedProvider = Provider.family.autoDispose<String, String>((ref, providerId) {
  final earnings = ref.watch(earningsProvider(providerId));
  return earnings.when(
    data: (data) => '\$${data.totalEarnings.toStringAsFixed(2)}',
    loading: () => 'Loading...',
    error: (err, stack) => '\$0.00',
  );
});

/// Provider that watches today's earnings with change indication
final todayEarningsProvider = Provider.family.autoDispose<({double amount, bool isPositive}), String>((ref, providerId) {
  final earnings = ref.watch(earningsProvider(providerId));
  return earnings.when(
    data: (data) => (amount: data.todayEarnings, isPositive: data.todayEarnings > 0),
    loading: () => (amount: 0.0, isPositive: false),
    error: (err, stack) => (amount: 0.0, isPositive: false),
  );
});

/// Provider that returns pending jobs count
final pendingJobsProvider = Provider.family.autoDispose<int, String>((ref, providerId) {
  final earnings = ref.watch(earningsProvider(providerId));
  return earnings.when(
    data: (data) => data.pendingJobs,
    loading: () => 0,
    error: (err, stack) => 0,
  );
});

/// Provider that returns completed jobs count
final completedJobsProvider = Provider.family.autoDispose<int, String>((ref, providerId) {
  final earnings = ref.watch(earningsProvider(providerId));
  return earnings.when(
    data: (data) => data.completedJobs,
    loading: () => 0,
    error: (err, stack) => 0,
  );
});
