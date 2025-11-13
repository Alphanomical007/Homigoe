import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/dashboard_repository.dart';
import '../../domain/models/dashboard_stats.dart';
import '../../domain/models/job_request.dart';
import '../../../notifications/presentation/providers/notification_providers.dart'
  show providerIdProvider, jobFirestoreServiceProvider;

/// Provider status model
class ProviderStatus {
  const ProviderStatus({required this.isOnline});
  final bool isOnline;
}

/// Provider status notifier
class ProviderStatusNotifier extends StateNotifier<ProviderStatus> {
  ProviderStatusNotifier() : super(const ProviderStatus(isOnline: false));

  void toggleStatus(bool isOnline) {
    state = ProviderStatus(isOnline: isOnline);
  }
}

/// Provider status provider
final providerStatusProvider =
    StateNotifierProvider<ProviderStatusNotifier, ProviderStatus>((ref) {
  return ProviderStatusNotifier();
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
  yield* repository.watchJobQueue(providerId);
});

/// Incoming job notifier
class IncomingJobNotifier extends StateNotifier<JobRequest?> {
  IncomingJobNotifier(this._ref) : super(null);

  final Ref _ref;

  void setIncomingJob(JobRequest? job) {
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
    StateNotifierProvider<IncomingJobNotifier, JobRequest?>((ref) {
  return IncomingJobNotifier(ref);
});

/// Job alert listener provider (listens for new jobs)
final jobAlertListenerProvider = Provider<void>((ref) {
  final Set<String> handledJobIds = <String>{};

  ref.listen<AsyncValue<List<JobRequest>>>(jobQueueProvider, (
    AsyncValue<List<JobRequest>>? previous,
    AsyncValue<List<JobRequest>> next,
  ) {
    final List<JobRequest>? jobs = next.valueOrNull;
    if (jobs == null || jobs.isEmpty) {
      return;
    }

    final bool isOnline = ref.read(providerStatusProvider).isOnline;
    if (!isOnline) {
      return;
    }

    for (final JobRequest job in jobs) {
      if (job.status == JobStatus.pending && !handledJobIds.contains(job.id)) {
        handledJobIds.add(job.id);
        ref.read(incomingJobProvider.notifier).setIncomingJob(job);
        break;
      }
    }
  });
});
