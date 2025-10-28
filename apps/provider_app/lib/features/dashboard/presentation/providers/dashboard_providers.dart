import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/dashboard_stats.dart';
import '../../domain/models/job_request.dart';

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
final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  // TODO: Fetch from Firebase/API
  await Future.delayed(const Duration(seconds: 1));
  
  // Mock data for demo
  return const DashboardStats(
    weeklyEarnings: 12500,
    weeklyGrowth: 15.5,
    dailyEarnings: [1500, 1800, 2200, 1900, 2100, 1700, 1300],
    earningsToday: 1300,
    jobsCompleted: 8,
    currentRating: 4.8,
    earningsTrend: 12.5,
    jobsTrend: 10.0,
  );
});

/// Job queue provider (fetch from Firebase)
final jobQueueProvider = FutureProvider<List<JobRequest>>((ref) async {
  // TODO: Fetch from Firebase
  await Future.delayed(const Duration(milliseconds: 800));
  
  // Mock data for demo
  return [
    JobRequest(
      id: '1',
      serviceName: 'Plumbing Repair',
      customerName: 'Rahul Kumar',
      address: '123 MG Road, Bangalore',
      scheduledAt: DateTime.now().add(const Duration(hours: 2)),
      amount: 500,
      status: JobStatus.pending,
      customerPhone: '+91 98765 43210',
    ),
    JobRequest(
      id: '2',
      serviceName: 'AC Service',
      customerName: 'Priya Sharma',
      address: '45 Koramangala, Bangalore',
      scheduledAt: DateTime.now().add(const Duration(hours: 4)),
      amount: 800,
      status: JobStatus.accepted,
      customerPhone: '+91 87654 32109',
    ),
  ];
});

/// Incoming job notifier
class IncomingJobNotifier extends StateNotifier<JobRequest?> {
  IncomingJobNotifier() : super(null);

  void setIncomingJob(JobRequest? job) {
    state = job;
  }

  void acceptJob(String jobId) {
    // TODO: Call API to accept job
    state = null;
  }

  void declineJob(String jobId) {
    // TODO: Call API to decline job
    state = null;
  }
}

/// Incoming job provider
final incomingJobProvider =
    StateNotifierProvider<IncomingJobNotifier, JobRequest?>((ref) {
  return IncomingJobNotifier();
});

/// Job alert listener provider (listens for new jobs)
final jobAlertListenerProvider = Provider<void>((ref) {
  // TODO: Set up Firebase listener for incoming jobs
  // When a new job arrives, call:
  // ref.read(incomingJobProvider.notifier).setIncomingJob(newJob);
  
  // For demo, simulate an incoming job after 10 seconds
  Future.delayed(const Duration(seconds: 10), () {
    if (ref.read(providerStatusProvider).isOnline) {
      final demoJob = JobRequest(
        id: 'demo-1',
        serviceName: 'Emergency Plumbing',
        customerName: 'Amit Patel',
        address: '789 Indiranagar, Bangalore',
        scheduledAt: DateTime.now().add(const Duration(minutes: 30)),
        amount: 1200,
        status: JobStatus.pending,
        customerPhone: '+91 76543 21098',
        instructions: 'Leaking pipe in kitchen, urgent',
      );
      ref.read(incomingJobProvider.notifier).setIncomingJob(demoJob);
    }
  });
});
