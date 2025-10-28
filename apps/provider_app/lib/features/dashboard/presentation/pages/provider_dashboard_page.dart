import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/status_header.dart';
import '../widgets/earnings_chart.dart';
import '../widgets/stat_card.dart';
import '../widgets/job_queue_card.dart';
import '../../domain/models/job_request.dart';
import '../providers/dashboard_providers.dart';
import '../../../jobs/presentation/widgets/incoming_job_alert.dart';

/// Modern provider dashboard with earnings chart and job queue
class ProviderDashboardPage extends ConsumerStatefulWidget {
  const ProviderDashboardPage({super.key});

  @override
  ConsumerState<ProviderDashboardPage> createState() => _ProviderDashboardPageState();
}

class _ProviderDashboardPageState extends ConsumerState<ProviderDashboardPage> {
  @override
  void initState() {
    super.initState();
    // Listen for incoming job requests
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(jobAlertListenerProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final providerStatus = ref.watch(providerStatusProvider);
    final dashboardStats = ref.watch(dashboardStatsProvider);
    final jobQueue = ref.watch(jobQueueProvider);
    final incomingJob = ref.watch(incomingJobProvider);

    // Show incoming job alert when available
    if (incomingJob != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showIncomingJobAlert(context, incomingJob);
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(jobQueueProvider);
        },
        child: CustomScrollView(
          slivers: [
            // Status Header
            SliverToBoxAdapter(
              child: StatusHeader(
                isOnline: providerStatus.isOnline,
                onStatusChanged: (value) {
                  ref.read(providerStatusProvider.notifier).toggleStatus(value);
                },
              ),
            ),

            // Earnings Chart Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly Earnings',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              dashboardStats.when(
                                data: (stats) => Text(
                                  '₹${stats.weeklyEarnings.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                loading: () => const CircularProgressIndicator(),
                                error: (Object error, StackTrace stackTrace) {
                                  debugPrint('Weekly earnings load failed: $error');
                                  return const Text('--');
                                },
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: dashboardStats.when(
                              data: (stats) => Text(
                                '+${stats.weeklyGrowth.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  color: Color(0xFF10B981),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              loading: () => const SizedBox(width: 40),
                              error: (Object error, StackTrace stackTrace) {
                                debugPrint('Weekly growth load failed: $error');
                                return const Text('--');
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      dashboardStats.when(
                        data: (stats) => EarningsChart(
                          earningsData: stats.dailyEarnings,
                        ),
                        loading: () => const SizedBox(
                          height: 200,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (Object error, StackTrace stackTrace) {
                          debugPrint('Earnings chart load failed: $error');
                          return const SizedBox(
                            height: 200,
                            child: Center(child: Text('Failed to load chart')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Today's Stats Grid
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: dashboardStats.when(
                data: (stats) => SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  delegate: SliverChildListDelegate([
                    StatCard(
                      title: 'Earnings Today',
                      value: '₹${stats.earningsToday.toStringAsFixed(0)}',
                      icon: Icons.account_balance_wallet,
                      color: const Color(0xFF2563EB),
                      trend: stats.earningsTrend,
                    ),
                    StatCard(
                      title: 'Jobs Done',
                      value: '${stats.jobsCompleted}',
                      icon: Icons.check_circle,
                      color: const Color(0xFF10B981),
                      trend: stats.jobsTrend,
                    ),
                    StatCard(
                      title: 'Rating',
                      value: stats.currentRating.toStringAsFixed(1),
                      icon: Icons.star,
                      color: const Color(0xFFF59E0B),
                      showTrend: false,
                    ),
                  ]),
                ),
                loading: () => const SliverToBoxAdapter(
                  child: SizedBox(height: 150),
                ),
                error: (Object error, StackTrace stackTrace) {
                  debugPrint('Stats grid load failed: $error');
                  return const SliverToBoxAdapter(
                    child: SizedBox(height: 150),
                  );
                },
              ),
            ),

            // Job Queue Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Job Queue',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: jobQueue.when(
                        data: (jobs) => Text(
                          '${jobs.length} pending',
                          style: const TextStyle(
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        loading: () => const SizedBox(width: 50),
                        error: (Object error, StackTrace stackTrace) {
                          debugPrint('Job queue load failed: $error');
                          return const Text('--');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Job Queue List
            jobQueue.when(
              data: (jobs) {
                if (jobs.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No jobs in queue',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final job = jobs[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: JobQueueCard(
                            job: job,
                            onTap: () => _handleJobTap(context, job),
                          ),
                        );
                      },
                      childCount: jobs.length,
                    ),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: _JobCardSkeleton(),
                    ),
                    childCount: 3,
                  ),
                ),
              ),
              error: (error, _) => SliverFillRemaining(
                child: Center(
                  child: Text('Error loading jobs: $error'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showIncomingJobAlert(BuildContext context, JobRequest job) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) => IncomingJobAlert(
        job: job,
        onAccept: () {
          Navigator.of(context).pop();
          ref.read(incomingJobProvider.notifier).acceptJob(job.id);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Job accepted! Starting navigation...'),
              backgroundColor: Color(0xFF10B981),
            ),
          );
        },
        onDecline: () {
          Navigator.of(context).pop();
          ref.read(incomingJobProvider.notifier).declineJob(job.id);
        },
      ),
    );
  }

  void _handleJobTap(BuildContext context, JobRequest job) {
    // Navigate to job details
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening job: ${job.serviceName}')),
    );
  }
}

class _JobCardSkeleton extends StatelessWidget {
  const _JobCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: Colors.grey[300],
        ),
      ),
    );
  }
}
