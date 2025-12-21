import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/design_tokens.dart';
import 'package:action_helpers/action_helpers.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../../shared/widgets/states/job_card_skeleton.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../domain/models/provider_job.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../shifts/presentation/pages/provider_shifts_page.dart';
import '../../data/services/job_firestore_service.dart';
import '../widgets/job_card.dart';
import 'active_job_details_screen.dart';

/// Provider History Page showing completed jobs
class ProviderHistoryPage extends ConsumerStatefulWidget {
  const ProviderHistoryPage({super.key});

  @override
  ConsumerState<ProviderHistoryPage> createState() => _ProviderHistoryPageState();
}

class _ProviderHistoryPageState extends ConsumerState<ProviderHistoryPage> {
  final JobFirestoreService _jobStreamService = JobFirestoreService();
  final ProviderProfileService _profileService = ProviderProfileService();
  StreamSubscription<List<ProviderJob>>? _completedSubscription;
  
  bool _hasError = false;
  bool _isLoading = true;
  List<ProviderJob> _completedJobs = [];
  String? _providerId;
  String _selectedFilter = 'All Time'; // 'All Time', 'This Month', 'Last Month'

  List<ProviderJob> get _filteredJobs {
    if (_selectedFilter == 'All Time') return _completedJobs;
    
    final now = DateTime.now();
    return _completedJobs.where((job) {
      if (job.completedAt == null) return false;
      final date = job.completedAt!;
      
      if (_selectedFilter == 'This Month') {
        return date.year == now.year && date.month == now.month;
      } else if (_selectedFilter == 'Last Month') {
        final lastMonth = DateTime(now.year, now.month - 1);
        return date.year == lastMonth.year && date.month == lastMonth.month;
      }
      return true;
    }).toList();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Filter History', style: TextStyle(fontWeight: FontWeight.bold)),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const Divider(),
              _buildFilterOption('All Time'),
              _buildFilterOption('This Month'),
              _buildFilterOption('Last Month'),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterOption(String filter) {
    final isSelected = _selectedFilter == filter;
    return ListTile(
      title: Text(filter),
      trailing: isSelected ? const Icon(Icons.check, color: DesignTokens.primary) : null,
      onTap: () {
        setState(() => _selectedFilter = filter);
        Navigator.pop(context);
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _initializeJobStreams();
  }

  @override
  void dispose() {
    _completedSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeJobStreams({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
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

      if (!mounted) return;

      final String? resolvedProfileId =
          (profile?.id.isNotEmpty ?? false) ? profile!.id : null;
      _providerId = resolvedProfileId ??
          (authProviderUid.isNotEmpty ? authProviderUid : null);

      if (_providerId == null || _providerId!.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      await _completedSubscription?.cancel();

      _completedSubscription =
          _jobStreamService.getCompletedJobs(_providerId!).listen((jobs) {
        if (!mounted) return;
        setState(() {
          _completedJobs = jobs;
          _isLoading = false;
          _hasError = false;
        });
      }, onError: (error) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
        // Keep the snackbar for transient feedback too
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to stream completed jobs')),
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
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
          'History',
          style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _showFilterSheet,
            icon: Icon(
              Icons.filter_list_outlined,
              color: _selectedFilter != 'All Time' ? DesignTokens.primary : null,
            ),
            tooltip: 'Filter History',
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _buildCompletedJobsList(),
      ),
    );
  }

  Widget _buildCompletedJobsList() {
    if (_isLoading) {
      return ListView.builder(
        padding: EdgeInsets.all(DesignTokens.spacing16),
        itemCount: 4,
        itemBuilder: (context, index) => const JobCardSkeleton(),
      );
    }

    if (_hasError) {
      return EmptyStateCard(
        icon: Icons.error_outline_rounded,
        title: 'Something went wrong',
        message: 'We couldn\'t load your history. Please check your connection.',
        actionLabel: 'Retry',
        onAction: () async {
          if (_providerId?.isNotEmpty ?? false) {
             await _initializeJobStreams(showLoader: true);
          } else {
             await _initializeJobStreams();
          }
        },
      );
    }
    
    if (_completedJobs.isEmpty) {
      return EmptyStateCard(
        icon: Icons.history,
        title: 'No Completed Jobs',
        message: 'Jobs you complete will appear here.',
        actionLabel: 'View Services',
        onAction: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProviderShiftsPage())),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (_providerId?.isNotEmpty ?? false) {
          await _initializeJobStreams(showLoader: false);
        } else {
          await _initializeJobStreams();
        }
      },
      child: ListView.builder(
        padding: EdgeInsets.all(DesignTokens.spacing16),
        itemCount: _filteredJobs.length,
        itemBuilder: (context, index) {
          final job = _filteredJobs[index];
          return Padding(
            padding: EdgeInsets.only(bottom: index == _filteredJobs.length - 1
                ? 0
                : DesignTokens.spacing16),
            child: JobCard(
              job: job,
              isUpcoming: false,
              onViewDetails: () => _handleViewJobDetails(job),
              onViewReceipt: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Receipt not available')),
                );
              },
              onContactCustomer: () => _handleCallCustomer(job),
              onCallCustomer: () => _handleCallCustomer(job),
            ),
          );
        },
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

  Future<void> _handleCallCustomer(ProviderJob job) async {
    await ActionHelpers.makePhoneCall(context, job.customerPhone);
  }
}
