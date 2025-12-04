import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';


import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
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
  JobService? _jobService;
  final JobFirestoreService _jobStreamService = JobFirestoreService();
  final ProviderProfileService _profileService = ProviderProfileService();
  StreamSubscription<List<ProviderJob>>? _upcomingSubscription;
  StreamSubscription<List<ProviderJob>>? _completedSubscription;
  
  List<ProviderJob> _upcomingJobs = [];
  List<ProviderJob> _completedJobs = [];
  bool _isLoading = true;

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

      if (_providerId == null || _providerId!.isEmpty) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      _jobService = JobService(providerId: _providerId);

      await _upcomingSubscription?.cancel();
      await _completedSubscription?.cancel();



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
    return EmptyStateCard(
      icon: icon,
      title: title,
      message: subtitle,
      actionLabel: actionText,
      onAction: onAction,
    );
  }

  /// Handle filter action
  void _handleFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Jobs',
              style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Upcoming'),
              onTap: () {
                Navigator.pop(context);
                _tabController.animateTo(0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('Completed'),
              onTap: () {
                Navigator.pop(context);
                _tabController.animateTo(1);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Handle search action
  void _handleSearch() {
    showSearch(
      context: context,
      delegate: JobSearchDelegate(
        jobs: [..._upcomingJobs, ..._completedJobs],
        onJobSelected: (job) => _handleViewJobDetails(job),
      ),
    );
  }

  /// Handle refresh
  Future<void> _handleRefresh() async {


    if (_providerId?.isNotEmpty ?? false) {
      await _initializeJobStreams(showLoader: false);
    } else {
      await _initializeJobStreams();
    }
  }

  /// Handle start navigation for upcoming job
  Future<void> _handleStartNavigation(ProviderJob job) async {
    final address = job.address;
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No address available')),
      );
      return;
    }

    final query = Uri.encodeComponent(address);
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch maps';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open maps: $e')),
        );
      }
    }
  }

  /// Handle chat with customer for upcoming job
  void _handleChatWithCustomer(ProviderJob job) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chat Coming Soon'),
        content: Text(
            'In-app chat with ${job.customerName} is currently under development. Please contact the customer directly via phone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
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

  /// Handle view job details
  void _handleViewJobDetails(ProviderJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActiveJobDetailsScreen(job: job),
      ),
    ).then((result) {
      // Refresh jobs if status was updated
      if (result == true) {

      }
    });
  }

  /// Handle update job status
  Future<void> _handleUpdateJobStatus(ProviderJob job, JobStatus status) async {
    try {
      if (_jobService == null) return;
      await _jobService!.updateJobStatus(job.id, status);

      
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
    // Feature: Show receipt (Coming Soon)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Viewing receipt for ${job.serviceName}')),
    );
  }

  /// Handle contact customer for completed job
  void _handleContactCustomer(ProviderJob job) {
    _handleCallCustomer(job);
  }

  /// Handle call customer
  Future<void> _handleCallCustomer(ProviderJob job) async {
    final phoneNumber = job.customerPhone;
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No phone number available')),
      );
      return;
    }

    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        throw 'Could not launch dialer';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch dialer: $e'),
            action: SnackBarAction(
              label: 'Copy Number',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: phoneNumber));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Phone number copied to clipboard')),
                );
              },
            ),
          ),
        );
      }
    }
  }

  /// Handle update services action
  void _handleUpdateServices() {
    Navigator.of(context).pushNamed(ServicesManagementPage.routeName);
  }

  /// Handle view services action
  void _handleViewServices() {
    Navigator.of(context).pushNamed(ServicesManagementPage.routeName);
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

