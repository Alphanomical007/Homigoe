import 'package:flutter/material.dart';
import '../../../home/domain/models/provider_job.dart';
import '../widgets/job_card.dart';
import '../../data/services/job_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import 'active_job_details_screen.dart';
import '../../../services/presentation/pages/services_management_page.dart';

/// My Jobs screen with tabs for Upcoming and Completed jobs
class MyJobsScreen extends StatefulWidget {
  const MyJobsScreen({super.key});

  @override
  State<MyJobsScreen> createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends State<MyJobsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final JobService _jobService = JobService();
  
  List<ProviderJob> _upcomingJobs = [];
  List<ProviderJob> _completedJobs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadJobs();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Load jobs from service
  Future<void> _loadJobs() async {
    try {
      final upcoming = await _jobService.getUpcomingJobs();
      final completed = await _jobService.getCompletedJobs();
      
      if (mounted) {
        setState(() {
          _upcomingJobs = upcoming;
          _completedJobs = completed;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load jobs')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'My Jobs',
          style: AppTextStyles.h5.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _handleFilter,
            icon: const Icon(Icons.filter_list_outlined),
            tooltip: 'Filter Jobs',
          ),
          IconButton(
            onPressed: _handleSearch,
            icon: const Icon(Icons.search_outlined),
            tooltip: 'Search Jobs',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.3),
                  ),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  dividerHeight: 0,
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: AppTextStyles.labelMedium,
                  tabs: [
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.schedule, size: 16),
                          const SizedBox(width: 8),
                          Text('Upcoming (${_upcomingJobs.length})'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 16),
                          const SizedBox(width: 8),
                          Text('Completed (${_completedJobs.length})'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildUpcomingJobsTab(),
            _buildCompletedJobsTab(),
          ],
        ),
      ),
    );
  }

  /// Build upcoming jobs tab content
  Widget _buildUpcomingJobsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_upcomingJobs.isEmpty) {
      return _buildEmptyState(
        icon: Icons.schedule_outlined,
        title: 'No Upcoming Jobs',
        subtitle: 'When customers book your services, they\'ll appear here.',
        actionText: 'Update Services',
        onAction: _handleUpdateServices,
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _upcomingJobs.length,
        itemBuilder: (context, index) {
          final job = _upcomingJobs[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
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
  }

  /// Build completed jobs tab content
  Widget _buildCompletedJobsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_completedJobs.isEmpty) {
      return _buildEmptyState(
        icon: Icons.check_circle_outlined,
        title: 'No Completed Jobs',
        subtitle: 'Jobs you complete will appear here with ratings and feedback.',
        actionText: 'View Services',
        onAction: _handleViewServices,
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _completedJobs.length,
        itemBuilder: (context, index) {
          final job = _completedJobs[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: JobCard(
              job: job,
              isUpcoming: false,
              onViewDetails: () => _handleViewJobDetails(job),
              onViewReceipt: () => _handleViewReceipt(job),
              onContactCustomer: () => _handleContactCustomer(job),
              onCallCustomer: () => _handleCallCustomer(job),
            ),
          );
        },
      ),
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: AppTextStyles.h6.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 24),
              TextButton(
                onPressed: onAction,
                child: Text(
                  actionText,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Handle filter action
  void _handleFilter() {
    // TODO: Implement filter functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Filter feature coming soon!'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Handle search action
  void _handleSearch() {
    // TODO: Implement search functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Search feature coming soon!'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Handle refresh
  Future<void> _handleRefresh() async {
    await _loadJobs();
  }

  /// Handle start navigation for upcoming job
  void _handleStartNavigation(ProviderJob job) {
    // TODO: Open Google Maps with job address
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening navigation to ${job.address}')),
    );
  }

  /// Handle chat with customer for upcoming job
  void _handleChatWithCustomer(ProviderJob job) {
    // TODO: Open chat interface
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening chat with ${job.customerName}'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Handle view job details
  void _handleViewJobDetails(ProviderJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActiveJobDetailsScreen(job: job),
      ),
    ).then((result) {
      // Refresh jobs if status was updated
      if (result == true) {
        _loadJobs();
      }
    });
  }

  /// Handle update job status
  Future<void> _handleUpdateJobStatus(ProviderJob job, JobStatus status) async {
    try {
      await _jobService.updateJobStatus(job.id, status);
      await _loadJobs(); // Refresh the lists
      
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

  /// Handle view receipt for completed job
  void _handleViewReceipt(ProviderJob job) {
    // TODO: Show receipt
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Viewing receipt for ${job.serviceName}')),
    );
  }

  /// Handle contact customer for completed job
  void _handleContactCustomer(ProviderJob job) {
    // TODO: Show contact options
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Contacting ${job.customerName}')),
    );
  }

  /// Handle call customer
  void _handleCallCustomer(ProviderJob job) {
    // TODO: Launch phone dialer with customer phone number
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Call: ${job.customerPhone}'),
        action: SnackBarAction(
          label: 'Copy',
          onPressed: () {
            // TODO: Copy phone number to clipboard
          },
        ),
      ),
    );
  }

  /// Handle update services action
  void _handleUpdateServices() {
    // TODO: Navigate to services management
  Navigator.of(context).pushNamed(ServicesManagementPage.routeName);
  }

  /// Handle view services action
  void _handleViewServices() {
    // TODO: Navigate to services
  Navigator.of(context).pushNamed(ServicesManagementPage.routeName);
  }
}

