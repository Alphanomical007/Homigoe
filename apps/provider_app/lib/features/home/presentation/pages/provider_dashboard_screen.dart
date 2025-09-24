import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../earnings/domain/models/earnings_summary.dart';
import '../../../home/domain/models/provider_job.dart';
import '../../data/services/job_alert_service.dart';
import '../widgets/online_toggle_widget.dart';
import '../widgets/earnings_summary_card.dart';
import '../widgets/upcoming_jobs_card.dart';
import '../widgets/profile_section_widget.dart';
import '../../../jobs/presentation/pages/my_jobs_screen.dart';

/// Provider main dashboard screen
class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() => _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  final ProviderProfileService _profileService = ProviderProfileService();
  final JobAlertService _jobAlertService = JobAlertService();
  
  ProviderProfile? _profile;
  final EarningsSummary _earnings = demoEarningsSummary;
  final List<ProviderJob> _upcomingJobs = demoUpcomingJobs;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    _initializeJobAlerts();
  }

  @override
  void dispose() {
    _jobAlertService.dispose();
    super.dispose();
  }

  /// Initialize job alert service
  void _initializeJobAlerts() {
    _jobAlertService.initialize(context);
  }

  /// Simulate a job alert for testing
  void _simulateJobAlert() {
    _jobAlertService.simulateNewJob();
  }

  /// Load provider data
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profile = await _profileService.getCurrentProfile();
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Handle online/offline toggle
  Future<void> _handleOnlineToggle(bool isOnline) async {
    try {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      final success = await _profileService.updateOnlineStatus(isOnline);
      if (success) {
        setState(() {
          _profile = _profile?.copyWith(isOnline: isOnline);
        });
        
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text(
              isOnline ? 'You are now online and can receive jobs' : 'You are now offline',
            ),
            backgroundColor: isOnline ? Colors.green : Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Handle profile image update
  Future<void> _handleProfileImageUpdate() async {
    try {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      final newImageUrl = await _profileService.updateProfileImage();
      if (newImageUrl != null) {
        setState(() {
          _profile = _profile?.copyWith(profileImageUrl: newImageUrl);
        });
        
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text('Profile photo updated successfully'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? _buildLoadingState() : _buildDashboard();
  }

  /// Build loading state
  Widget _buildLoadingState() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading dashboard...'),
          ],
        ),
      ),
    );
  }

  /// Build main dashboard
  Widget _buildDashboard() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App bar with online toggle
            _buildAppBar(),
            
            // Dashboard content
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Profile section
                  if (_profile != null)
                    ProfileSectionWidget(
                      profile: _profile!,
                      onChangePhoto: _handleProfileImageUpdate,
                    ),
                  
                  const SizedBox(height: 24),
                  
                  // Earnings summary
                  EarningsSummaryCard(
                    earningsSummary: _earnings,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Upcoming jobs
                  UpcomingJobsCard(
                    upcomingJobs: _upcomingJobs,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Quick actions
                  _buildQuickActions(),
                  
                  const SizedBox(height: 100), // Bottom padding
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToMyJobs,
        icon: const Icon(Icons.work_outline, size: 20),
        label: const Text('Jobs', style: TextStyle(fontSize: 12)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
    );
  }

  /// Build app bar with online toggle
  Widget _buildAppBar() {
    final isOnline = _profile?.isOnline ?? false;
    
    return SliverAppBar(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      floating: true,
      pinned: false,
      snap: true,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hi, ${_profile?.name ?? 'Provider'}!',
            style: AppTextStyles.h5.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            'Ready to serve customers today?',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      centerTitle: false,
      actions: [
        // Demo job alert button for testing
        IconButton(
          onPressed: _simulateJobAlert,
          icon: const Icon(Icons.work_outline),
          tooltip: 'Test Job Alert',
        ),
        
        // Online/Offline toggle - most prominent element
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: OnlineToggleWidget(
            isOnline: isOnline,
            onToggle: _handleOnlineToggle,
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.border.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  /// Build quick actions section
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.h6.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.schedule,
                title: 'Schedule',
                subtitle: 'Manage availability',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Schedule management coming soon!'),
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(width: 12),
            
            Expanded(
              child: _buildActionButton(
                icon: Icons.trending_up,
                title: 'Analytics',
                subtitle: 'View performance',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Analytics coming soon!'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.support_agent,
                title: 'Support',
                subtitle: 'Get help',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Support chat coming soon!'),
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(width: 12),
            
            Expanded(
              child: _buildActionButton(
                icon: Icons.settings,
                title: 'Settings',
                subtitle: 'App preferences',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Settings coming soon!'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build individual action button
  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            
            const SizedBox(height: 12),
            
            Text(
              title,
              style: AppTextStyles.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 4),
            
            Text(
              subtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Navigate to My Jobs screen
  void _navigateToMyJobs() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const MyJobsScreen(),
      ),
    );
  }
}