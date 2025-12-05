import '../../../home/domain/models/provider_job.dart';

/// Repository interface for job management
abstract class JobRepository {
  /// Get all jobs for the provider
  Future<List<ProviderJob>> getAllJobs();
  
  /// Get upcoming jobs (confirmed, pending, in-progress)
  Future<List<ProviderJob>> getUpcomingJobs();
  
  /// Get completed jobs
  Future<List<ProviderJob>> getCompletedJobs();
  
  /// Get job by ID
  Future<ProviderJob?> getJobById(String jobId);
  
  /// Update job status
  Future<void> updateJobStatus(String jobId, JobStatus status);
  
  /// Accept a job
  Future<void> acceptJob(String jobId);
  
  /// Reject/Decline a job
  Future<void> rejectJob(String jobId);
  
  /// Mark job as started
  Future<void> startJob(String jobId);
  
  /// Mark job as completed
  Future<void> completeJob(String jobId);
  
  /// Get jobs by status
  Future<List<ProviderJob>> getJobsByStatus(JobStatus status);
  
  /// Get jobs by date range
  Future<List<ProviderJob>> getJobsByDateRange(DateTime startDate, DateTime endDate);
  
  /// Search jobs by customer name or service
  Future<List<ProviderJob>> searchJobs(String query);

  /// Watch for incoming job requests
  Stream<List<ProviderJob>> watchJobRequests();
}
