import '../../../../main.dart' show kDemoMode;
import '../../../home/domain/models/provider_job.dart';
import '../../domain/repositories/job_repository.dart';
import 'job_firestore_service.dart';

/// Service implementation for job management
/// This is a mock implementation - replace with actual API calls
class JobService implements JobRepository {
  // In-memory storage for demo purposes
  static List<ProviderJob> _allJobs = [];
  final JobFirestoreService _firestoreService;

  /// Initialize with demo data or custom seed jobs
  JobService({JobFirestoreService? firestoreService, List<ProviderJob>? seedJobs})
      : _firestoreService = firestoreService ?? JobFirestoreService() {
    if (seedJobs != null) {
      _allJobs = List<ProviderJob>.from(seedJobs);
    } else if (_allJobs.isEmpty) {
      _allJobs = [
        ...demoUpcomingJobs,
        ...demoCompletedJobs,
      ];
    }
  }

  @override
  Future<List<ProviderJob>> getAllJobs() async {
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay
    return List.from(_allJobs);
  }

  @override
  Future<List<ProviderJob>> getUpcomingJobs() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _allJobs
        .where((job) => 
            job.status != JobStatus.completed && 
            job.status != JobStatus.cancelled)
        .toList();
  }

  @override
  Future<List<ProviderJob>> getCompletedJobs() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _allJobs
        .where((job) => job.status == JobStatus.completed)
        .toList();
  }

  @override
  Future<ProviderJob?> getJobById(String jobId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _allJobs.firstWhere((job) => job.id == jobId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateJobStatus(String jobId, JobStatus status) async {
    if (!kDemoMode) {
      await _firestoreService.updateJobStatus(jobId, status);
    }

    final int jobIndex = _allJobs.indexWhere((ProviderJob job) => job.id == jobId);
    if (jobIndex != -1) {
      _allJobs[jobIndex] = _allJobs[jobIndex].copyWith(
        status: status,
        completedAt: status == JobStatus.completed ? DateTime.now() : null,
        requiresRating: status == JobStatus.completed ? true : _allJobs[jobIndex].requiresRating,
      );
    }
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
    await Future.delayed(const Duration(milliseconds: 300));
    return _allJobs.where((job) => job.status == status).toList();
  }

  @override
  Future<List<ProviderJob>> getJobsByDateRange(DateTime startDate, DateTime endDate) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _allJobs
        .where((job) =>
            job.scheduledDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
            job.scheduledDate.isBefore(endDate.add(const Duration(days: 1))))
        .toList();
  }

  @override
  Future<List<ProviderJob>> searchJobs(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final lowerQuery = query.toLowerCase();
    
    return _allJobs
        .where((job) =>
            job.customerName.toLowerCase().contains(lowerQuery) ||
            job.serviceName.toLowerCase().contains(lowerQuery) ||
            job.serviceDescription.toLowerCase().contains(lowerQuery) ||
            job.address.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Add a new job (for testing purposes)
  Future<void> addJob(ProviderJob job) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _allJobs.add(job);
  }

  /// Delete a job (for testing purposes)  
  Future<void> deleteJob(String jobId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _allJobs.removeWhere((job) => job.id == jobId);
  }

  /// Get jobs count by status
  Future<Map<JobStatus, int>> getJobsCountByStatus() async {
    await Future.delayed(const Duration(milliseconds: 200));
    
    final Map<JobStatus, int> counts = {};
    for (final status in JobStatus.values) {
      counts[status] = _allJobs.where((job) => job.status == status).length;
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
}

/// Demo completed jobs for testing
List<ProviderJob> get demoCompletedJobs => [
  ProviderJob(
    id: 'job_comp_1',
    customerId: 'customer_4',
    customerName: 'Rahul Gupta',
    customerPhone: '+91 98765 43210',
    customerPhoto: 'https://i.pravatar.cc/150?img=12',
    serviceName: 'Plumbing Repair',
    serviceDescription: 'Kitchen sink pipe repair and installation',
    serviceIcon: 'plumbing',
    scheduledDate: DateTime.now().subtract(const Duration(days: 2)),
    timeSlot: '11:00 AM - 12:00 PM',
    address: '321, HSR Layout, Bangalore, Karnataka 560102',
    price: 800.0,
    status: JobStatus.completed,
    instructions: 'Fixed leaky pipes under kitchen sink',
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    completedAt: DateTime.now().subtract(const Duration(days: 2)),
    requiresRating: false,
  ),
  ProviderJob(
    id: 'job_comp_2',
    customerId: 'customer_5',
    customerName: 'Kavya Patel',
    customerPhone: '+91 87654 32109',
    customerPhoto: 'https://i.pravatar.cc/150?img=15',
    serviceName: 'House Painting',
    serviceDescription: 'Living room and bedroom wall painting',
    serviceIcon: 'painting',
    scheduledDate: DateTime.now().subtract(const Duration(days: 5)),
    timeSlot: '9:00 AM - 5:00 PM',
    address: '654, Indiranagar, Bangalore, Karnataka 560038',
    price: 2500.0,
    status: JobStatus.completed,
    instructions: 'Used premium paint as requested',
    createdAt: DateTime.now().subtract(const Duration(days: 6)),
    completedAt: DateTime.now().subtract(const Duration(days: 5)),
    requiresRating: false,
  ),
  ProviderJob(
    id: 'job_comp_3',
    customerId: 'customer_6',
    customerName: 'Suresh Kumar',
    customerPhone: '+91 76543 21098',
    customerPhoto: 'https://i.pravatar.cc/150?img=18',
    serviceName: 'AC Installation',
    serviceDescription: 'Split AC installation in master bedroom',
    serviceIcon: 'ac',
    scheduledDate: DateTime.now().subtract(const Duration(days: 7)),
    timeSlot: '10:00 AM - 1:00 PM',
    address: '987, Jayanagar, Bangalore, Karnataka 560041',
    price: 1200.0,
    status: JobStatus.completed,
    instructions: 'Installed 1.5 ton split AC with copper pipes',
    createdAt: DateTime.now().subtract(const Duration(days: 8)),
    completedAt: DateTime.now().subtract(const Duration(days: 7)),
    requiresRating: false,
  ),
];
