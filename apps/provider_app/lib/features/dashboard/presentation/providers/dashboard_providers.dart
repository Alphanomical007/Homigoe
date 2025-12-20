import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/dashboard_repository.dart';
import '../../domain/models/dashboard_stats.dart';
import '../../domain/models/job_request.dart';
import '../../../home/domain/models/provider_job.dart';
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

/// Job queue provider (live updates from Firestore)
final jobQueueProvider = StreamProvider.autoDispose<List<JobRequest>>((ref) async* {
  final DashboardRepository repository = ref.watch(dashboardRepositoryProvider);
  final String providerId = await ref.watch(providerIdProvider.future);
  yield* repository.watchActiveJobs(providerId);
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

      final jobService = _ref.read(jobFirestoreServiceProvider);
      // Use the Cloud Function to safely accept the offer
      await jobService.acceptJobOffer(bookingId: jobId, providerId: providerId);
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

/// Upcoming jobs provider (live updates)
final upcomingJobsProvider = StreamProvider.autoDispose<List<ProviderJob>>((ref) async* {
  final providerId = await ref.watch(providerIdProvider.future);
  if (providerId.isEmpty) {
    yield const [];
    return;
  }
  final jobService = ref.watch(jobFirestoreServiceProvider);
  yield* jobService.watchUpcomingJobs(providerId);
});

/// Job alert listener provider (listens for new jobs)
final jobAlertListenerProvider = Provider<void>((ref) {
  final Set<String> handledJobIds = <String>{};

  ref.listen<AsyncValue<List<ProviderJob>>>(
      incomingJobOffersProvider, // Listen to OFFERS stream
      (
    AsyncValue<List<ProviderJob>>? previous,
    AsyncValue<List<ProviderJob>> next,
  ) {
    final List<ProviderJob>? jobs = next.valueOrNull;
    if (jobs == null || jobs.isEmpty) {
      return;
    }

    final bool isOnline = ref.read(providerStatusProvider).isOnline;
    if (!isOnline) {
      return;
    }

    for (final ProviderJob job in jobs) {
      // Logic: If status is PENDING, show it.
      // Note: ProviderJob from offers query is already filtered to PENDING by the query.
      if (!handledJobIds.contains(job.id)) {
        handledJobIds.add(job.id);
        ref.read(incomingJobProvider.notifier).setIncomingJob(job);
        break; // Show one at a time
      }
    }
  });
});
