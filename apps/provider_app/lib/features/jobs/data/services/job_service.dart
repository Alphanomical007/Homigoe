import '../../../home/domain/models/provider_job.dart';
import '../../domain/repositories/job_repository.dart';
import 'job_firestore_service.dart';

/// Service implementation for job management
/// Delegates to JobFirestoreService for actual data operations
class JobService implements JobRepository {
  final JobFirestoreService _firestoreService;
  final String? providerId;

  JobService({
    JobFirestoreService? firestoreService,
    this.providerId,
  }) : _firestoreService = firestoreService ?? JobFirestoreService();

  @override
  Future<List<ProviderJob>> getAllJobs() async {
    if (providerId == null) throw Exception('Provider ID not set');
    // In a real app, you might not want to fetch ALL jobs at once.
    // This is kept for interface compatibility but should be used with caution.
    // For now, we can return upcoming + completed from firestore if needed,
    // or just return upcoming by default.
    // Let's assume we want all jobs for now.
    // Note: getUpcomingJobs returns a Stream, but here we need Future.
    // We should probably change JobRepository to return Stream or use .first
    // But for now let's just fix the compilation error.
    // JobFirestoreService returns Stream<List<ProviderJob>>.
    // We can use .first to get the current snapshot.
    final upcoming = await _firestoreService.getUpcomingJobs(providerId!);
    final completed = await _firestoreService.getCompletedJobs(providerId!).first;
    return [...upcoming, ...completed];
  }

  @override
  Future<List<ProviderJob>> getUpcomingJobs() async {
    if (providerId == null) throw Exception('Provider ID not set');
    return _firestoreService.getUpcomingJobs(providerId!);
  }

  @override
  Future<List<ProviderJob>> getCompletedJobs() async {
    if (providerId == null) throw Exception('Provider ID not set');
    // Note: getCompletedJobs in FirestoreService is a Stream for now, so we use .first
    // Wait, let's check FirestoreService again. It returns Stream.
    // So .first IS correct for getCompletedJobs if it is a stream.
    // BUT checking errors_provider_utf8_v3.txt, line 9 says:
    // error - The method 'getCompletedJobs' isn't defined... NO wait
    // "The getter 'first' isn't defined for the type 'Future<List<ProviderJob>>'"
    // Oh, did I define getCompletedJobs as Future in FirestoreService?
    // Looking at file content of job_firestore_service.dart:
    // Line 266: Stream<List<ProviderJob>> getCompletedJobs(String providerId)
    // So it IS a Stream. So .first IS correct.
    // Why did the error say it's not?
    // Ah, line 29: final upcoming = await _firestoreService.getUpcomingJobs(providerId!).first;
    // getUpcomingJobs IS a Future. So .first is wrong there.
    // But getCompletedJobs IS a Stream. So .first is correct there.
    return _firestoreService.getCompletedJobs(providerId!).first;
  }

  @override
  Future<ProviderJob?> getJobById(String jobId) async {
    return _firestoreService.getJobById(jobId);
  }

  @override
  Future<void> updateJobStatus(String jobId, JobStatus status) async {
    await _firestoreService.updateJobStatus(jobId, status);
  }

  @override
  Future<void> acceptJob(String jobId) async {
    await updateJobStatus(jobId, JobStatus.confirmed);
  }

  @override
  Future<void> rejectJob(String jobId) async {
    await updateJobStatus(jobId, JobStatus.cancelled);
  }

  @override
  Future<void> startJob(String jobId) async {
    await updateJobStatus(jobId, JobStatus.inProgress);
  }

  @override
  Future<void> completeJob(String jobId) async {
    await updateJobStatus(jobId, JobStatus.completed);
  }

  @override
  Future<List<ProviderJob>> getJobsByStatus(JobStatus status) async {
    // This method is not directly in JobFirestoreService but can be implemented
    // by filtering getAllJobs or adding a method to JobFirestoreService.
    // For now, let's fetch all and filter (inefficient but safe for migration).
    // Better: Add getJobsByStatus to JobFirestoreService.
    // Since I cannot easily modify JobFirestoreService without seeing it, I will assume
    // it might not have it. I'll use getAllJobs() logic.
    final all = await getAllJobs();
    return all.where((job) => job.status == status).toList();
  }

  @override
  Future<List<ProviderJob>> getJobsByDateRange(DateTime startDate, DateTime endDate) async {
    // Similarly, implementing via client-side filtering for now.
    final all = await getAllJobs();
    return all
        .where((job) =>
            job.scheduledDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
            job.scheduledDate.isBefore(endDate.add(const Duration(days: 1))))
        .toList();
  }

  @override
  Future<List<ProviderJob>> searchJobs(String query) async {
    final lowerQuery = query.toLowerCase();
    final all = await getAllJobs();
    
    return all
        .where((job) =>
            job.customerName.toLowerCase().contains(lowerQuery) ||
            job.serviceName.toLowerCase().contains(lowerQuery) ||
            job.serviceDescription.toLowerCase().contains(lowerQuery) ||
            job.address.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Add a new job
  Future<void> addJob(ProviderJob job) async {
    // This was for testing. In production, jobs come from backend/customer app.
    // We can leave it empty or implement if needed for manual job creation.
    // For now, removing the mock implementation.
    throw UnimplementedError('Jobs are created by customers, not providers manually.');
  }

  /// Delete a job
  Future<void> deleteJob(String jobId) async {
     // This was for testing.
     throw UnimplementedError('Jobs cannot be deleted by providers.');
  }

  /// Get jobs count by status
  Future<Map<JobStatus, int>> getJobsCountByStatus() async {
    final all = await getAllJobs();
    final Map<JobStatus, int> counts = {};
    for (final status in JobStatus.values) {
      counts[status] = all.where((job) => job.status == status).length;
    }
    return counts;
  }

  /// Get today's jobs
  Future<List<ProviderJob>> getTodaysJobs() async {
    final today = DateTime.now();
    return getJobsByDateRange(
      DateTime(today.year, today.month, today.day),
      DateTime(today.year, today.month, today.day, 23, 59, 59),
    );
  }

  @override
  Stream<List<ProviderJob>> watchJobRequests() {
    if (providerId == null) throw Exception('Provider ID not set');
    return _firestoreService.watchJobRequests(providerId!);
  }
}
