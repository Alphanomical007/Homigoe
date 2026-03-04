import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/dashboard_repository.dart';
import '../../domain/models/completed_earning_entry.dart';
import '../../domain/models/dashboard_stats.dart';
import '../../domain/models/provider_incentive.dart';
import '../../domain/models/provider_rate_card.dart';
import 'package:provider_app/features/dashboard/domain/models/job_request.dart';
import 'package:provider_app/features/jobs/domain/models/provider_job.dart';
import '../../../notifications/presentation/providers/notification_providers.dart'
  show providerIdProvider, jobFirestoreServiceProvider;
import 'package:provider_app/features/location/services/location_service.dart';

/// Provider status model
class ProviderStatus {
  const ProviderStatus({required this.isOnline});
  final bool isOnline;
}

/// Provider status notifier
class ProviderStatusNotifier extends StateNotifier<ProviderStatus> {
  ProviderStatusNotifier(this.ref) : super(const ProviderStatus(isOnline: false));

  final Ref ref;

  Future<void> toggleStatus(bool isOnline) async {
    state = ProviderStatus(isOnline: isOnline);
    final locationService = ref.read(locationServiceProvider);
    
    if (isOnline) {
      try {
        await locationService.startTracking();
      } catch (e) {
        debugPrint('Failed to start location tracking: $e');
        // Optionally revert status or show error, but for now we fallback to online without tracking
      }
    } else {
      await locationService.stopTracking();
    }
  }
}

/// Provider status provider
final providerStatusProvider =
    StateNotifierProvider<ProviderStatusNotifier, ProviderStatus>((ref) {
  return ProviderStatusNotifier(ref);
});

/// Dashboard stats provider (fetch from API/Firebase)
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

/// Dashboard stats provider (live updates from Firestore)
final dashboardStatsProvider =
    StreamProvider.autoDispose<DashboardStats>((ref) async* {
  final DashboardRepository repository = ref.watch(dashboardRepositoryProvider);
  final String providerId = await ref.watch(providerIdProvider.future);
  yield* repository.watchDashboardStats(providerId);
});

/// Completed earnings entries (used for week navigation in Earnings page).
final providerCompletedEarningsProvider =
    StreamProvider.autoDispose<List<CompletedEarningEntry>>((ref) async* {
  final DashboardRepository repository = ref.watch(dashboardRepositoryProvider);
  final String providerId = await ref.watch(providerIdProvider.future);
  yield* repository.watchCompletedEarnings(providerId);
});

/// Job queue provider (live updates from Firestore)
final jobQueueProvider = StreamProvider.autoDispose<List<JobRequest>>((ref) async* {
  final DashboardRepository repository = ref.watch(dashboardRepositoryProvider);
  final String providerId = await ref.watch(providerIdProvider.future);
  yield* repository.watchActiveJobs(providerId);
});

/// Incentives (global, Firestore-driven)
final providerIncentivesProvider = StreamProvider.autoDispose<List<ProviderIncentive>>(
  (ref) async* {
    final DashboardRepository repository = ref.watch(dashboardRepositoryProvider);
    yield* repository.watchActiveIncentives();
  },
);

/// Rate card (global config)
final providerRateCardProvider = StreamProvider.autoDispose<ProviderRateCard?>(
  (ref) async* {
    final DashboardRepository repository = ref.watch(dashboardRepositoryProvider);
    yield* repository.watchRateCard();
  },
);

/// Upcoming/Confirmed jobs provider
final upcomingJobsProvider = StreamProvider.autoDispose<List<ProviderJob>>((ref) async* {
  final providerId = await ref.watch(providerIdProvider.future);
  final jobService = ref.watch(jobFirestoreServiceProvider);
  yield* jobService.watchUpcomingJobs(providerId);
});

/// Incoming job offers provider (live updates from job_offers subcollection)
final incomingJobOffersProvider = StreamProvider.autoDispose<List<ProviderJob>>((ref) async* {
  final providerId = await ref.watch(providerIdProvider.future);
  if (providerId.isEmpty) {
    yield const [];
    return;
  }
  final jobService = ref.watch(jobFirestoreServiceProvider);
  yield* jobService.watchIncomingJobOffers(providerId);
});

/// Open Broadcast Jobs provider (First-Come-First-Serve)
final openBroadcastJobsProvider = StreamProvider.autoDispose<List<ProviderJob>>((ref) async* {
  final jobService = ref.watch(jobFirestoreServiceProvider);
  yield* jobService.watchOpenBookingRequests();
});

/// Active Job Count Provider
final activeJobCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final providerId = await ref.watch(providerIdProvider.future);
  if (providerId.isEmpty) return 0;
  final jobService = ref.watch(jobFirestoreServiceProvider);
  return jobService.getActiveJobCount(providerId);
});

/// Incoming job notifier
class IncomingJobNotifier extends StateNotifier<ProviderJob?> {
  IncomingJobNotifier(this._ref) : super(null);

  final Ref _ref;

  void setIncomingJob(ProviderJob? job) {
    state = job;
  }

  Future<void> acceptJob(String jobId) async {
    if (jobId.isEmpty) {
      return;
    }

    try {
      final String providerId = await _ref.read(providerIdProvider.future);
      if (providerId.isEmpty) {
        debugPrint('IncomingJobNotifier.acceptJob: missing provider ID');
        return;
      }

      // Check max limit (3)
      final jobService = _ref.read(jobFirestoreServiceProvider);
      final activeCount = await jobService.getActiveJobCount(providerId);
      
      if (activeCount >= 3) {
        // We can't easily show a Snackbar from here without context, so we throw 
        // and let the UI handle the error error state (if we had one) or 
        // we could just return early.
        // For better UX, we'll assume the UI shows a generic error if this fails, 
        // or we handle it by not clearing state?
        // Let's print for now and maybe throw so the Caller can catch it? 
        // But the caller is usually UI event handler.
        throw Exception('You have reached the limit of 3 active jobs.');
      }

      // Use the verified Direct Transaction to accept the offer (matches JobRequestsPage)
      await jobService.acceptJob(jobId: jobId, providerId: providerId);
      state = null;
    } catch (error, stackTrace) {
      debugPrint('IncomingJobNotifier.acceptJob failed for $jobId - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> declineJob(String jobId) async {
    if (jobId.isEmpty) {
      return;
    }

    try {
      final String providerId = await _ref.read(providerIdProvider.future);
      if (providerId.isEmpty) {
        debugPrint('IncomingJobNotifier.declineJob: missing provider ID');
        return;
      }

      final jobService = _ref.read(jobFirestoreServiceProvider);
      await jobService.declineJob(
        jobId: jobId,
        providerId: providerId,
        reason: 'Provider declined the job',
      );
      state = null;
    } catch (error, stackTrace) {
      debugPrint('IncomingJobNotifier.declineJob failed for $jobId - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

/// Incoming job provider
final incomingJobProvider =
    StateNotifierProvider<IncomingJobNotifier, ProviderJob?>((ref) {
  return IncomingJobNotifier(ref);
});



/// Job alert listener provider (listens for new jobs)
final jobAlertListenerProvider = Provider<void>((ref) {
  final Set<String> handledJobIds = <String>{};
  Set<String> activeDirectOfferIds = <String>{};
  Set<String> activeBroadcastJobIds = <String>{};

  void pruneHandledIds() {
    final activeIds = <String>{...activeDirectOfferIds, ...activeBroadcastJobIds};
    handledJobIds.removeWhere((id) => !activeIds.contains(id));
  }

  void processDirectOffers(List<ProviderJob>? jobs) {
    activeDirectOfferIds = jobs == null
        ? <String>{}
        : jobs.map((job) => job.id).toSet();
    pruneHandledIds();
    if (jobs == null || jobs.isEmpty) return;

    for (final ProviderJob job in jobs) {
      if (!handledJobIds.contains(job.id)) {
        handledJobIds.add(job.id);
        ref.read(incomingJobProvider.notifier).setIncomingJob(job);
        break; // Show one at a time per update tick
      }
    }
  }

  void processBroadcastJobs(List<ProviderJob>? jobs) {
    activeBroadcastJobIds = jobs == null
        ? <String>{}
        : jobs.map((job) => job.id).toSet();
    pruneHandledIds();
    if (jobs == null || jobs.isEmpty) return;

    final bool isOnline = ref.read(providerStatusProvider).isOnline;
    if (!isOnline) return;

    for (final ProviderJob job in jobs) {
      if (!handledJobIds.contains(job.id)) {
        handledJobIds.add(job.id);
        ref.read(incomingJobProvider.notifier).setIncomingJob(job);
        break;
      }
    }
  }

  // 1. Listen to Direct Offers
  ref.listen<AsyncValue<List<ProviderJob>>>(
      incomingJobOffersProvider, 
      (_, next) => processDirectOffers(next.valueOrNull)
  );
  
  // 2. Listen to Broadcast Jobs
  ref.listen<AsyncValue<List<ProviderJob>>>(
      openBroadcastJobsProvider, 
      (_, next) => processBroadcastJobs(next.valueOrNull)
  );
});
