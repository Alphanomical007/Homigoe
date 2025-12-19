import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../home/domain/models/provider_job.dart';
import '../../../services/presentation/pages/services_management_page.dart';
import '../../data/services/job_firestore_service.dart';
import '../../data/services/job_service.dart';
import '../widgets/job_card.dart';
import 'active_job_details_screen.dart';
import 'job_requests_page.dart';
import '../providers/job_providers.dart';
import 'package:action_helpers/action_helpers.dart';

/// My Jobs screen with tabs for Requests and Upcoming active jobs
class MyJobsScreen extends ConsumerStatefulWidget {
  const MyJobsScreen({super.key});

  @override
  ConsumerState<MyJobsScreen> createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends ConsumerState<MyJobsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(jobRequestsStreamProvider);
    // upcomingJobsProvider handles logic to get providerId from auth state
    final upcomingAsync = ref.watch(upcomingJobsProvider);
    
    final requestCount = requestsAsync.valueOrNull?.length ?? 0;
    final upcomingCount = upcomingAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        elevation: 0,
        title: Text(
          'Jobs',
          style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {}, // Filter logic if needed
            icon: const Icon(Icons.filter_list_outlined),
            tooltip: 'Filter Jobs',
          ),
          IconButton(
            onPressed: () => _handleSearch(upcomingAsync.valueOrNull ?? []),
            icon: const Icon(Icons.search_outlined),
            tooltip: 'Search Jobs',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.symmetric(horizontal: DesignTokens.spacing16),
                decoration: BoxDecoration(
                  color: DesignTokens.surface,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  border: Border.all(
                    color: DesignTokens.textMuted.withValues(alpha: 0.1),
                  ),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: DesignTokens.primary,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  dividerHeight: 0,
                  labelColor: Colors.white,
                  unselectedLabelColor: DesignTokens.textMuted,
                  labelStyle: DesignTokens.label,
                  unselectedLabelStyle: DesignTokens.bodyMedium,
                  tabs: [
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.file_download, size: 16),
                          SizedBox(width: DesignTokens.spacing8),
                          Text('Requests ($requestCount)'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.schedule, size: 16),
                          SizedBox(width: DesignTokens.spacing8),
                          Text('Upcoming ($upcomingCount)'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: DesignTokens.spacing8),
            ],
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildRequestsTab(),
            _buildUpcomingJobsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestsTab() {
     final requestsAsync = ref.watch(jobRequestsStreamProvider);
     final providerId = ref.watch(currentProviderIdProvider);

     return requestsAsync.when(
        data: (requests) {
          if (requests.isEmpty) {
            return _buildEmptyState(
               icon: Icons.assignment_turned_in_outlined,
               title: 'No new job requests',
               subtitle: 'New jobs assigned to you will appear here.',
            );
          }

          return ListView.separated(
            padding: EdgeInsets.all(DesignTokens.spacing16),
            itemCount: requests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (_, index) {
              final job = requests[index];
              return _JobRequestCard(
                job: job,
                onAccept: () async {
                  try {
                    await JobFirestoreService().acceptJob(jobId: job.id, providerId: providerId);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Job accepted successfully!')),
                      );
                    }
                  } catch (e) {
                     if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to accept job: $e')),
                      );
                    }
                  }
                },
                onDecline: () async {
                   try {
                    await JobFirestoreService().declineJob(jobId: job.id, providerId: providerId);
                     if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Job declined.')),
                      );
                    }
                  } catch (e) {
                     if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to decline job: $e')),
                      );
                    }
                  }
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading requests: $err')),
      );
  }

  Widget _buildUpcomingJobsTab() {
    final upcomingAsync = ref.watch(upcomingJobsProvider);

    return upcomingAsync.when(
      data: (jobs) {
        if (jobs.isEmpty) {
          return _buildEmptyState(
            icon: Icons.schedule_outlined,
            title: 'No Upcoming Jobs',
            subtitle: 'When customers book your services, they\'ll appear here.',
            actionText: 'Update Services',
            onAction: _handleUpdateServices,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
             return ref.refresh(upcomingJobsProvider.future);
          },
          child: ListView.builder(
            padding: EdgeInsets.all(DesignTokens.spacing16),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              return Padding(
                padding: EdgeInsets.only(bottom: index == jobs.length - 1
                    ? 0
                    : DesignTokens.spacing16),
                child: JobCard(
                  job: job,
                  isUpcoming: true,
                  onStartNavigation: () => _handleStartNavigation(job),
                  onChatWithCustomer: () => _handleChatWithCustomer(job),
                  onViewDetails: () => _handleViewJobDetails(job),
                  onUpdateStatus: (status) => _handleUpdateJobStatus(job, status),
                  onCallCustomer: () => _handleCallCustomer(job),
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error loading jobs: $err')),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyStateCard(
      icon: icon,
      title: title,
      message: subtitle,
      actionLabel: actionText,
      onAction: onAction,
    );
  }

  void _handleSearch(List<ProviderJob> jobs) {
    showSearch(
      context: context,
      delegate: JobSearchDelegate(
        jobs: jobs,
        onJobSelected: (job) => _handleViewJobDetails(job),
      ),
    );
  }

  Future<void> _handleStartNavigation(ProviderJob job) async {
    await ActionHelpers.openMap(context, job.address);
  }

  void _handleChatWithCustomer(ProviderJob job) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chat unavailable'),
        content: Text(
            'Please contact ${job.customerName} by phone for this booking.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _handleCallCustomer(job);
            },
            child: const Text('Call Customer'),
          ),
        ],
      ),
    );
  }

  void _handleViewJobDetails(ProviderJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActiveJobDetailsScreen(job: job),
      ),
    );
  }

  Future<void> _handleUpdateJobStatus(ProviderJob job, JobStatus status) async {
    try {
      final providerId = ref.read(currentProviderIdProvider);
      
      // We don't need _jobService to be stateful if it just needs providerId
      // But _jobService was initialized in the original code.
      // We'll create a new instance with providerId.
      final service = JobService(providerId: providerId); 
      await service.updateJobStatus(job.id, status);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Job status updated to ${status.name}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update job status')),
        );
      }
    }
  }

  Future<void> _handleCallCustomer(ProviderJob job) async {
    await ActionHelpers.makePhoneCall(context, job.customerPhone);
  }

  void _handleUpdateServices() {
    Navigator.of(context).pushNamed(ServicesManagementPage.routeName);
  }
}

class _JobRequestCard extends StatelessWidget {
  final ProviderJob job;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _JobRequestCard({
    required this.job,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
          boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.work_outline, color: DesignTokens.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.serviceName,
                      style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${job.customerName} • ${job.scheduledDate.toString().split(' ')[0]}',
                      style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: DesignTokens.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  job.formattedPrice,
                  style: DesignTokens.labelMedium.copyWith(
                    color: DesignTokens.secondary,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(),
          ),
           Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: DesignTokens.textMuted),
               const SizedBox(width: 8),
              Expanded(
                child: Text(
                  job.address,
                  style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMedium),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.error,
                    side: BorderSide(color: DesignTokens.error),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DesignTokens.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class JobSearchDelegate extends SearchDelegate<ProviderJob?> {
  final List<ProviderJob> jobs;
  final Function(ProviderJob) onJobSelected;

  JobSearchDelegate({required this.jobs, required this.onJobSelected});

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final results = jobs.where((job) {
      final queryLower = query.toLowerCase();
      return job.customerName.toLowerCase().contains(queryLower) ||
          job.serviceName.toLowerCase().contains(queryLower) ||
          job.id.toLowerCase().contains(queryLower);
    }).toList();

    if (results.isEmpty) {
      return const Center(
        child: Text('No jobs found'),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final job = results[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
            child: Icon(job.serviceIconData, color: DesignTokens.primary),
          ),
          title: Text(job.customerName),
          subtitle: Text('${job.serviceName} • ${job.formattedDate}'),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: job.statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              ),
            child: Text(
              job.statusText,
              style: TextStyle(
                color: job.statusColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          onTap: () {
            close(context, job);
            onJobSelected(job);
          },
        );
      },
    );
  }
}
