import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/earnings_model.dart';
import '../services/earnings_service.dart';

/// Provider for the EarningsService
final earningsServiceProvider = Provider<EarningsService>((ref) {
  return EarningsService();
});

/// Provider for earnings state management
/// 
/// This provider manages the current provider's earnings state and provides
/// methods for earnings operations
class EarningsNotifier extends StateNotifier<AsyncValue<EarningsModel?>> {
  final EarningsService _earningsService;
  final String providerId;

  EarningsNotifier(this._earningsService, this.providerId) : super(const AsyncValue.loading()) {
    _loadEarnings();
  }

  /// Load the provider's earnings
  Future<void> _loadEarnings() async {
    try {
      state = const AsyncValue.loading();
      final earnings = await _earningsService.getOrCreateEarnings(providerId);
      state = AsyncValue.data(earnings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Refresh earnings data
  Future<void> refresh() async {
    await _loadEarnings();
  }

  /// Update payment information
  Future<void> updatePaymentInfo(PaymentInfo paymentInfo) async {
    try {
      await _earningsService.updatePaymentInfo(providerId, paymentInfo);
      await _loadEarnings(); // Reload to get updated data
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      // Don't update state on error, keep the previous valid state
    }
  }

  /// Request withdrawal
  Future<String?> requestWithdrawal({
    required double amount,
    required PaymentMethod paymentMethod,
    String? notes,
  }) async {
    try {
      final requestId = await _earningsService.requestWithdrawal(
        providerId: providerId,
        amount: amount,
        paymentMethod: paymentMethod,
        notes: notes,
      );
      
      await _loadEarnings(); // Reload to get updated pending amount
      return requestId;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return null;
    }
  }

  /// Update earnings after job completion
  Future<void> updateEarningsAfterJob({
    required String jobId,
    required double amount,
    required String serviceId,
    required String serviceName,
  }) async {
    try {
      await _earningsService.updateEarningsAfterJob(
        providerId: providerId,
        jobId: jobId,
        amount: amount,
        serviceId: serviceId,
        serviceName: serviceName,
      );
      await _loadEarnings(); // Reload to get updated data
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Update job cancellation
  Future<void> updateJobCancellation(String jobId) async {
    try {
      await _earningsService.updateJobCancellation(providerId, jobId);
      await _loadEarnings(); // Reload to get updated data
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Update provider rating
  Future<void> updateProviderRating(double newRating) async {
    try {
      await _earningsService.updateProviderRating(providerId, newRating);
      await _loadEarnings(); // Reload to get updated data
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

/// Provider factory for earnings notifier
/// 
/// Usage: ref.watch(earningsNotifierProvider('provider123'))
final earningsNotifierProvider = StateNotifierProvider.family<EarningsNotifier, AsyncValue<EarningsModel?>, String>(
  (ref, providerId) {
    final earningsService = ref.watch(earningsServiceProvider);
    return EarningsNotifier(earningsService, providerId);
  },
);

/// Provider for withdrawal history
/// 
/// This provider manages the withdrawal history for a provider
class WithdrawalHistoryNotifier extends StateNotifier<AsyncValue<List<WithdrawalRequest>>> {
  final EarningsService _earningsService;
  final String providerId;

  WithdrawalHistoryNotifier(this._earningsService, this.providerId) : super(const AsyncValue.loading()) {
    _loadWithdrawals();
  }

  /// Load withdrawal history
  void _loadWithdrawals() {
    try {
      state = const AsyncValue.loading();
      
      // Listen to withdrawal stream
      _earningsService.getWithdrawalHistory(providerId, limit: 50).listen(
        (withdrawals) {
          state = AsyncValue.data(withdrawals);
        },
        onError: (error, stackTrace) {
          state = AsyncValue.error(error, stackTrace);
        },
      );
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Refresh withdrawal history
  void refresh() {
    _loadWithdrawals();
  }
}

/// Provider factory for withdrawal history notifier
/// 
/// Usage: ref.watch(withdrawalHistoryNotifierProvider('provider123'))
final withdrawalHistoryNotifierProvider = StateNotifierProvider.family<WithdrawalHistoryNotifier, AsyncValue<List<WithdrawalRequest>>, String>(
  (ref, providerId) {
    final earningsService = ref.watch(earningsServiceProvider);
    return WithdrawalHistoryNotifier(earningsService, providerId);
  },
);

/// Provider for earnings summary
/// 
/// Combines earnings data with additional statistics
final earningsSummaryProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, providerId) async {
  final earningsService = ref.watch(earningsServiceProvider);
  return await earningsService.getEarningsSummary(providerId);
});

/// Provider for performance metrics
/// 
/// Usage: ref.watch(performanceMetricsProvider('provider123'))
final performanceMetricsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, providerId) async {
  final earningsService = ref.watch(earningsServiceProvider);
  return await earningsService.getPerformanceMetrics(providerId);
});

/// Provider for earnings stream (real-time updates)
/// 
/// This provider provides real-time earnings updates
final earningsStreamProvider = StreamProvider.family<EarningsModel, String>((ref, providerId) {
  final earningsService = ref.watch(earningsServiceProvider);
  return earningsService.getEarningsStream(providerId);
});

/// Provider for withdrawal history stream (real-time updates)
/// 
/// This provider provides real-time withdrawal updates
final withdrawalStreamProvider = StreamProvider.family<List<WithdrawalRequest>, String>((ref, providerId) {
  final earningsService = ref.watch(earningsServiceProvider);
  return earningsService.getWithdrawalHistory(providerId, limit: 50);
});

/// Provider for monthly earnings calculation
/// 
/// Calculates monthly earnings for charts and analytics
final monthlyEarningsProvider = Provider.family<List<MonthlyEarning>, EarningsModel>((ref, earnings) {
  final now = DateTime.now();
  final months = <MonthlyEarning>[];
  
  // Generate last 12 months including current
  for (int i = 11; i >= 0; i--) {
    final date = DateTime(now.year, now.month - i, 1);
    final existingMonth = earnings.monthlyBreakdown.firstWhere(
      (m) => m.year == date.year && m.month == date.month,
      orElse: () => MonthlyEarning(
        year: date.year,
        month: date.month,
        amount: 0.0,
        jobsCompleted: 0,
        averageEarningPerJob: 0.0,
      ),
    );
    months.add(existingMonth);
  }
  
  return months;
});

/// Provider for top performing services
/// 
/// Returns services sorted by earnings
final topServicesProvider = Provider.family<List<ServiceEarning>, EarningsModel>((ref, earnings) {
  final services = List<ServiceEarning>.from(earnings.serviceBreakdown);
  services.sort((a, b) => b.totalEarnings.compareTo(a.totalEarnings));
  return services.take(5).toList(); // Top 5 services
});

/// Provider for earnings growth calculation
/// 
/// Calculates growth percentage compared to previous period
final earningsGrowthProvider = Provider.family<double, EarningsModel>((ref, earnings) {
  final now = DateTime.now();
  final currentMonth = earnings.monthlyBreakdown.firstWhere(
    (m) => m.year == now.year && m.month == now.month,
    orElse: () => MonthlyEarning(
      year: now.year,
      month: now.month,
      amount: 0.0,
      jobsCompleted: 0,
      averageEarningPerJob: 0.0,
    ),
  );
  
  final previousMonth = earnings.monthlyBreakdown.firstWhere(
    (m) => m.year == (now.month == 1 ? now.year - 1 : now.year) && 
           m.month == (now.month == 1 ? 12 : now.month - 1),
    orElse: () => MonthlyEarning(
      year: now.month == 1 ? now.year - 1 : now.year,
      month: now.month == 1 ? 12 : now.month - 1,
      amount: 0.0,
      jobsCompleted: 0,
      averageEarningPerJob: 0.0,
    ),
  );
  
  if (previousMonth.amount == 0) return 0.0;
  return ((currentMonth.amount - previousMonth.amount) / previousMonth.amount) * 100;
});

/// Provider for checking withdrawal eligibility
/// 
/// Usage: ref.watch(withdrawalEligibilityProvider({'providerId': 'provider123', 'amount': 1000.0}))
final withdrawalEligibilityProvider = FutureProvider.family<bool, Map<String, dynamic>>((ref, params) async {
  final providerId = params['providerId'] as String;
  final amount = params['amount'] as double;
  
  final earningsService = ref.watch(earningsServiceProvider);
  final earnings = await earningsService.getOrCreateEarnings(providerId);
  
  return earnings.pendingAmount >= amount && 
         amount >= earnings.paymentInfo.minimumWithdrawAmount;
});
