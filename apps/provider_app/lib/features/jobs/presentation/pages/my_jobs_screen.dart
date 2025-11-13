import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../main.dart' show kDemoMode;
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/states/empty_state_card_v2.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../home/domain/models/provider_job.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../services/presentation/pages/services_management_page.dart';
import '../../data/services/job_firestore_service.dart';
import '../../data/services/job_service.dart';
import '../widgets/job_card.dart';
import 'active_job_details_screen.dart';

/// My Jobs screen with tabs for Upcoming and Completed jobs
class MyJobsScreen extends ConsumerStatefulWidget {
  const MyJobsScreen({super.key});

  @override
  ConsumerState<MyJobsScreen> createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends ConsumerState<MyJobsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final JobService _jobService = JobService();
  final JobFirestoreService _jobStreamService = JobFirestoreService();
  final ProviderProfileService _profileService = ProviderProfileService();
  StreamSubscription<List<ProviderJob>>? _upcomingSubscription;
  StreamSubscription<List<ProviderJob>>? _completedSubscription;
  
  List<ProviderJob> _upcomingJobs = [];
  List<ProviderJob> _completedJobs = [];
  bool _isLoading = true;
  bool _usingDemoData = false;
  String? _providerId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeJobStreams();
  }

  @override
  void dispose() {
    _upcomingSubscription?.cancel();
    _completedSubscription?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initializeJobStreams({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final String authProviderUid = ref.read(currentProviderIdProvider);
      ProviderProfile? profile;

      if (authProviderUid.isNotEmpty) {
        profile = await _profileService.getProfileByUserId(authProviderUid);
        profile ??= await _profileService.getCurrentProfile(
          providerId: authProviderUid,
          userId: authProviderUid,
        );
      } else {
        profile = await _profileService.getCurrentProfile();
      }

      if (!mounted) {
        return;
      }

      final String? resolvedProfileId =
          (profile?.id.isNotEmpty ?? false) ? profile!.id : null;
      _providerId = resolvedProfileId ??
          (authProviderUid.isNotEmpty ? authProviderUid : null);

      if (kDemoMode || _providerId == null || _providerId!.isEmpty) {
        setState(() {
          _usingDemoData = true;
          _upcomingJobs = List<ProviderJob>.from(demoUpcomingJobs);
          _completedJobs = List<ProviderJob>.from(demoCompletedJobs);
          _isLoading = false;
        });
        return;
      }

      await _upcomingSubscription?.cancel();
      await _completedSubscription?.cancel();

      setState(() {
        _usingDemoData = false;
      });

      _upcomingSubscription =
          _jobStreamService.getUpcomingJobs(_providerId!).listen((jobs) {
        if (!mounted) {
          return;
        }
        setState(() {
          _upcomingJobs = jobs;
          _isLoading = false;
        });
      }, onError: (error) {
        if (!mounted) {
          return;
        }
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to stream upcoming jobs')),
        );
      });

      _completedSubscription =
          _jobStreamService.getCompletedJobs(_providerId!).listen((jobs) {
        if (!mounted) {
          return;
        }
        setState(() {
          _completedJobs = jobs;
          _isLoading = false;
        });
      }, onError: (error) {
        if (!mounted) {
          return;
        }
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to stream completed jobs')),
        );
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load jobs')),
      );
    }
  }

  Future<void> _refreshDemoData() async {
    final upcoming = await _jobService.getUpcomingJobs();
    final completed = await _jobService.getCompletedJobs();
    if (!mounted) return;
    setState(() {
      _upcomingJobs = upcoming;
      _completedJobs = completed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        elevation: 0,
        title: Text(
          'My Jobs',
          style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.w700),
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
                          const Icon(Icons.schedule, size: 16),
                          SizedBox(width: DesignTokens.spacing8),
                          Text('Upcoming (${_upcomingJobs.length})'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 16),
                          SizedBox(width: DesignTokens.spacing8),
                          Text('Completed (${_completedJobs.length})'),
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
        padding: EdgeInsets.all(DesignTokens.spacing16),
        itemCount: _upcomingJobs.length,
        itemBuilder: (context, index) {
          final job = _upcomingJobs[index];
          return Padding(
            padding: EdgeInsets.only(bottom: index == _upcomingJobs.length - 1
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
        padding: EdgeInsets.all(DesignTokens.spacing16),
        itemCount: _completedJobs.length,
        itemBuilder: (context, index) {
          final job = _completedJobs[index];
          return Padding(
            padding: EdgeInsets.only(bottom: index == _completedJobs.length - 1
                ? 0
                : DesignTokens.spacing16),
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
    return EmptyStateCardV2(
      icon: icon,
      title: title,
      message: subtitle,
      actionLabel: actionText,
      onAction: onAction,
    );
  }

  /// Handle filter action
  void _handleFilter() {
    // TODO: Implement filter functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Filter feature coming soon!'),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: 80,
          left: DesignTokens.spacing16,
          right: DesignTokens.spacing16,
        ),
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
        margin: EdgeInsets.only(
          bottom: 80,
          left: DesignTokens.spacing16,
          right: DesignTokens.spacing16,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Handle refresh
  Future<void> _handleRefresh() async {
    if (_usingDemoData) {
      await _refreshDemoData();
      return;
    }

    if (_providerId?.isNotEmpty ?? false) {
      await _initializeJobStreams(showLoader: false);
    } else {
      await _initializeJobStreams();
    }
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
        margin: EdgeInsets.only(
          bottom: 80,
          left: DesignTokens.spacing16,
          right: DesignTokens.spacing16,
        ),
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
        if (_usingDemoData) {
          _refreshDemoData();
        }
      }
    });
  }

  /// Handle update job status
  Future<void> _handleUpdateJobStatus(ProviderJob job, JobStatus status) async {
    try {
      await _jobService.updateJobStatus(job.id, status);
      if (_usingDemoData) {
        await _refreshDemoData();
      }
      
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

