import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/earnings_model.dart';

/// Service for managing provider earnings and financial data
/// 
/// This service handles all earnings-related operations including
/// calculating earnings, processing withdrawals, and managing payment information
class EarningsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  static const String _earningsCollection = 'provider_earnings';
  static const String _withdrawalsCollection = 'withdrawals';
  static const String _jobsCollection = 'jobs';
  static const String _reviewsCollection = 'reviews';

  /// Get or create earnings model for a provider
  Future<EarningsModel> getOrCreateEarnings(String providerId) async {
    try {
      final doc = await _firestore
          .collection(_earningsCollection)
          .doc(providerId)
          .get();

      if (doc.exists && doc.data() != null) {
        return EarningsModel.fromMap(doc.data()!);
      } else {
        // Create new earnings model with default values
        final newEarnings = EarningsModel(
          providerId: providerId,
          totalEarnings: 0.0,
          thisMonthEarnings: 0.0,
          thisWeekEarnings: 0.0,
          todayEarnings: 0.0,
          pendingAmount: 0.0,
          withdrawnAmount: 0.0,
          totalJobs: 0,
          completedJobs: 0,
          cancelledJobs: 0,
          averageRating: 0.0,
          totalReviews: 0,
          lastUpdated: DateTime.now(),
          monthlyBreakdown: [],
          serviceBreakdown: [],
          paymentInfo: PaymentInfo(
            bankAccountNumber: '',
            ifscCode: '',
            accountHolderName: '',
            upiId: '',
            isVerified: false,
            lastWithdrawal: DateTime.now(),
            minimumWithdrawAmount: 100.0,
          ),
        );

        await _firestore
            .collection(_earningsCollection)
            .doc(providerId)
            .set(newEarnings.toMap());

        return newEarnings;
      }
    } catch (e) {
      throw Exception('Failed to get earnings: $e');
    }
  }

  /// Update earnings after job completion
  Future<void> updateEarningsAfterJob({
    required String providerId,
    required String jobId,
    required double amount,
    required String serviceId,
    required String serviceName,
  }) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final earningsRef = _firestore.collection(_earningsCollection).doc(providerId);
        final earningsDoc = await transaction.get(earningsRef);

        EarningsModel earnings;
        if (earningsDoc.exists && earningsDoc.data() != null) {
          earnings = EarningsModel.fromMap(earningsDoc.data()!);
        } else {
          earnings = await getOrCreateEarnings(providerId);
        }

        final now = DateTime.now();

        // Update earnings totals
        final updatedEarnings = earnings.copyWith(
          totalEarnings: earnings.totalEarnings + amount,
          thisMonthEarnings: earnings.thisMonthEarnings + amount,
          thisWeekEarnings: earnings.thisWeekEarnings + amount,
          todayEarnings: earnings.todayEarnings + amount,
          pendingAmount: earnings.pendingAmount + amount,
          totalJobs: earnings.totalJobs + 1,
          completedJobs: earnings.completedJobs + 1,
          lastUpdated: now,
        );

        // Update monthly breakdown
        final monthlyBreakdown = List<MonthlyEarning>.from(earnings.monthlyBreakdown);
        final currentMonthIndex = monthlyBreakdown.indexWhere(
          (m) => m.year == now.year && m.month == now.month,
        );

        if (currentMonthIndex >= 0) {
          monthlyBreakdown[currentMonthIndex] = MonthlyEarning(
            year: now.year,
            month: now.month,
            amount: monthlyBreakdown[currentMonthIndex].amount + amount,
            jobsCompleted: monthlyBreakdown[currentMonthIndex].jobsCompleted + 1,
            averageEarningPerJob: (monthlyBreakdown[currentMonthIndex].amount + amount) /
                (monthlyBreakdown[currentMonthIndex].jobsCompleted + 1),
          );
        } else {
          monthlyBreakdown.add(MonthlyEarning(
            year: now.year,
            month: now.month,
            amount: amount,
            jobsCompleted: 1,
            averageEarningPerJob: amount,
          ));
        }

        // Update service breakdown
        final serviceBreakdown = List<ServiceEarning>.from(earnings.serviceBreakdown);
        final serviceIndex = serviceBreakdown.indexWhere(
          (s) => s.serviceId == serviceId,
        );

        if (serviceIndex >= 0) {
          serviceBreakdown[serviceIndex] = ServiceEarning(
            serviceId: serviceId,
            serviceName: serviceName,
            totalEarnings: serviceBreakdown[serviceIndex].totalEarnings + amount,
            jobsCompleted: serviceBreakdown[serviceIndex].jobsCompleted + 1,
            averageRating: serviceBreakdown[serviceIndex].averageRating,
            averageEarningPerJob: (serviceBreakdown[serviceIndex].totalEarnings + amount) /
                (serviceBreakdown[serviceIndex].jobsCompleted + 1),
          );
        } else {
          serviceBreakdown.add(ServiceEarning(
            serviceId: serviceId,
            serviceName: serviceName,
            totalEarnings: amount,
            jobsCompleted: 1,
            averageRating: 0.0,
            averageEarningPerJob: amount,
          ));
        }

        final finalEarnings = updatedEarnings.copyWith(
          monthlyBreakdown: monthlyBreakdown,
          serviceBreakdown: serviceBreakdown,
        );

        transaction.set(earningsRef, finalEarnings.toMap());
      });
    } catch (e) {
      throw Exception('Failed to update earnings: $e');
    }
  }

  /// Update payment information
  Future<void> updatePaymentInfo(String providerId, PaymentInfo paymentInfo) async {
    try {
      await _firestore
          .collection(_earningsCollection)
          .doc(providerId)
          .update({
        'paymentInfo': paymentInfo.toMap(),
        'lastUpdated': DateTime.now(),
      });
    } catch (e) {
      throw Exception('Failed to update payment info: $e');
    }
  }

  /// Request withdrawal
  Future<String> requestWithdrawal({
    required String providerId,
    required double amount,
    required PaymentMethod paymentMethod,
    String? notes,
  }) async {
    try {
      // Check if provider has sufficient balance
      final earnings = await getOrCreateEarnings(providerId);
      if (earnings.pendingAmount < amount) {
        throw Exception('Insufficient balance for withdrawal');
      }

      // Check minimum withdrawal amount
      if (amount < earnings.paymentInfo.minimumWithdrawAmount) {
        throw Exception('Amount below minimum withdrawal limit');
      }

      // Create withdrawal request
      final requestId = _firestore.collection(_withdrawalsCollection).doc().id;
      final withdrawalRequest = WithdrawalRequest(
        id: requestId,
        providerId: providerId,
        amount: amount,
        status: WithdrawalStatus.pending,
        requestDate: DateTime.now(),
        paymentMethod: paymentMethod,
        notes: notes,
      );

      await _firestore.runTransaction((transaction) async {
        // Add withdrawal request
        transaction.set(
          _firestore.collection(_withdrawalsCollection).doc(requestId),
          withdrawalRequest.toMap(),
        );

        // Update pending amount
        final earningsRef = _firestore.collection(_earningsCollection).doc(providerId);
        transaction.update(earningsRef, {
          'pendingAmount': earnings.pendingAmount - amount,
          'lastUpdated': DateTime.now(),
        });
      });

      return requestId;
    } catch (e) {
      throw Exception('Failed to request withdrawal: $e');
    }
  }

  /// Get withdrawal history
  Stream<List<WithdrawalRequest>> getWithdrawalHistory(String providerId, {int limit = 20}) {
    // Avoid Firestore composite-index requirements by not combining
    // `where(providerId==)` with `orderBy(requestDate)`.
    // Sort client-side instead.
    return _firestore
        .collection(_withdrawalsCollection)
        .where('providerId', isEqualTo: providerId)
        .limit(50)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map((doc) => WithdrawalRequest.fromMap({
                    'id': doc.id,
                    ...doc.data(),
                  }))
              .toList(growable: false);

          final sorted = items.toList(growable: true);
          sorted.sort((a, b) => b.requestDate.compareTo(a.requestDate));
          return sorted.take(limit).toList(growable: false);
        });
  }

  /// Get earnings summary with statistics
  Future<Map<String, dynamic>> getEarningsSummary(String providerId) async {
    try {
      final earnings = await getOrCreateEarnings(providerId);
      final now = DateTime.now();
      final lastMonth = DateTime(now.year, now.month - 1, 1);

      // Calculate growth percentages
      double monthlyGrowth = 0.0;
      if (earnings.monthlyBreakdown.length >= 2) {
        final thisMonth = earnings.monthlyBreakdown
            .where((m) => m.year == now.year && m.month == now.month)
            .firstOrNull?.amount ?? 0.0;
        final previousMonth = earnings.monthlyBreakdown
            .where((m) => m.year == lastMonth.year && m.month == lastMonth.month)
            .firstOrNull?.amount ?? 0.0;

        if (previousMonth > 0) {
          monthlyGrowth = ((thisMonth - previousMonth) / previousMonth) * 100;
        }
      }

      // Get recent withdrawal requests
      final recentWithdrawals = await _firestore
          .collection(_withdrawalsCollection)
          .where('providerId', isEqualTo: providerId)
          .orderBy('requestDate', descending: true)
          .limit(5)
          .get();

      return {
        'earnings': earnings,
        'monthlyGrowth': monthlyGrowth,
        'recentWithdrawals': recentWithdrawals.docs
            .map((doc) => WithdrawalRequest.fromMap({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .toList(),
        'topService': earnings.serviceBreakdown.isNotEmpty
            ? earnings.serviceBreakdown.reduce((a, b) =>
                a.totalEarnings > b.totalEarnings ? a : b)
            : null,
      };
    } catch (e) {
      throw Exception('Failed to get earnings summary: $e');
    }
  }

  /// Get earnings stream for real-time updates
  Stream<EarningsModel> getEarningsStream(String providerId) {
    return _firestore
        .collection(_earningsCollection)
        .doc(providerId)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return EarningsModel.fromMap(doc.data()!);
      } else {
        // Return default earnings model
        return EarningsModel(
          providerId: providerId,
          totalEarnings: 0.0,
          thisMonthEarnings: 0.0,
          thisWeekEarnings: 0.0,
          todayEarnings: 0.0,
          pendingAmount: 0.0,
          withdrawnAmount: 0.0,
          totalJobs: 0,
          completedJobs: 0,
          cancelledJobs: 0,
          averageRating: 0.0,
          totalReviews: 0,
          lastUpdated: DateTime.now(),
          monthlyBreakdown: [],
          serviceBreakdown: [],
          paymentInfo: PaymentInfo(
            bankAccountNumber: '',
            ifscCode: '',
            accountHolderName: '',
            upiId: '',
            isVerified: false,
            lastWithdrawal: DateTime.now(),
            minimumWithdrawAmount: 100.0,
          ),
        );
      }
    });
  }

  /// Calculate performance metrics
  Future<Map<String, dynamic>> getPerformanceMetrics(String providerId) async {
    try {
      final earnings = await getOrCreateEarnings(providerId);

      // Get job statistics from jobs collection
      final jobsQuery = await _firestore
          .collection(_jobsCollection)
          .where('providerId', isEqualTo: providerId)
          .get();

      final jobs = jobsQuery.docs;
      final completedJobs = jobs.where((job) => job.data()['status'] == 'completed').length;
      final cancelledJobs = jobs.where((job) => job.data()['status'] == 'cancelled').length;

      // Get average rating from reviews
      final reviewsQuery = await _firestore
          .collection(_reviewsCollection)
          .where('providerId', isEqualTo: providerId)
          .get();

      double averageRating = 0.0;
      if (reviewsQuery.docs.isNotEmpty) {
        final totalRating = reviewsQuery.docs
            .map((doc) => (doc.data()['rating'] as num).toDouble())
            .reduce((a, b) => a + b);
        averageRating = totalRating / reviewsQuery.docs.length;
      }

      return {
        'totalJobs': jobs.length,
        'completedJobs': completedJobs,
        'cancelledJobs': cancelledJobs,
        'completionRate': jobs.isNotEmpty ? (completedJobs / jobs.length) * 100 : 0.0,
        'averageRating': averageRating,
        'totalReviews': reviewsQuery.docs.length,
        'earningsPerJob': completedJobs > 0 ? earnings.totalEarnings / completedJobs : 0.0,
      };
    } catch (e) {
      throw Exception('Failed to get performance metrics: $e');
    }
  }

  /// Update job cancellation
  Future<void> updateJobCancellation(String providerId, String jobId) async {
    try {
      await _firestore
          .collection(_earningsCollection)
          .doc(providerId)
          .update({
        'cancelledJobs': FieldValue.increment(1),
        'totalJobs': FieldValue.increment(1),
        'lastUpdated': DateTime.now(),
      });
    } catch (e) {
      throw Exception('Failed to update job cancellation: $e');
    }
  }

  /// Update provider rating
  Future<void> updateProviderRating(String providerId, double newRating) async {
    try {
      final earnings = await getOrCreateEarnings(providerId);
      final currentRating = earnings.averageRating;
      final totalReviews = earnings.totalReviews;

      // Calculate new average rating
      final newAverageRating = ((currentRating * totalReviews) + newRating) / (totalReviews + 1);

      await _firestore
          .collection(_earningsCollection)
          .doc(providerId)
          .update({
        'averageRating': newAverageRating,
        'totalReviews': totalReviews + 1,
        'lastUpdated': DateTime.now(),
      });
    } catch (e) {
      throw Exception('Failed to update provider rating: $e');
    }
  }
}
