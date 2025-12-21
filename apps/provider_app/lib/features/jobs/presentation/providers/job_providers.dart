import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/job_firestore_service.dart';
import '../../domain/models/provider_job.dart';
import '../../../authentication/domain/providers/auth_providers.dart';

final upcomingJobsProvider = StreamProvider.autoDispose<List<ProviderJob>>((ref) {
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty) {
    return const Stream.empty();
  }
  return JobFirestoreService().watchUpcomingJobs(providerId);
});

final jobRequestsStreamProvider = StreamProvider.autoDispose<List<ProviderJob>>((ref) {
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty) {
    return const Stream.empty();
  }
  return JobFirestoreService().watchJobRequests(providerId);
});

final activeJobsProvider = StreamProvider.autoDispose<List<ProviderJob>>((ref) {
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty) {
    return const Stream.empty();
  }
  return JobFirestoreService().watchActiveJobs(providerId);
});

final completedJobsProvider = StreamProvider.autoDispose<List<ProviderJob>>((ref) {
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty) {
    return const Stream.empty();
  }
  return JobFirestoreService().watchHistoryJobs(providerId);
});

