import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

// Imports for Job Queue Logic
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../jobs/domain/models/provider_job.dart';
import '../../../jobs/presentation/providers/job_providers.dart';
import '../../../jobs/presentation/widgets/job_card.dart';
import '../../../jobs/presentation/pages/active_job_details_screen.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../../shared/widgets/states/job_card_skeleton.dart';

class ProviderShiftsPage extends ConsumerStatefulWidget {
  const ProviderShiftsPage({super.key});

  @override
  ConsumerState<ProviderShiftsPage> createState() => _ProviderShiftsPageState();
}

class _ProviderShiftsPageState extends ConsumerState<ProviderShiftsPage> {
  int _selectedDayIndex = 0;
  final List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  // Identify today's index (0=Mon, 6=Sun) based on current date
  int get _todayIndex => DateTime.now().weekday - 1;

  // Job Queue State
  int _selectedJobTab = 1; // Default to Active (0=Requests, 1=Active, 2=History/Upcoming)

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = _todayIndex;
  }

  Future<void> _toggleAvailability(
    ProviderProfile profile,
    String day,
    bool currentStatus,
  ) async {
    final Map<String, bool> newAvailability = Map.from(profile.availability);
    newAvailability[day] = !currentStatus;

    try {
      await ref.read(providerProfileServiceProvider).updateProfile(
            providerId: profile.id,
            availability: newAvailability,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update availability: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(providerProfileStreamProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    // Providers for Job Queue
    final activeJobs = ref.watch(activeJobsProvider);
    final upcomingJobs = ref.watch(upcomingJobsProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('My Shifts & Jobs'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
               // Temporary: Just show a snackbar or navigate if route exists
               // Navigator.of(context).pushNamed('/history'); 
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Full History coming soon')));
            },
            tooltip: 'History',
          ),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: profileAsync.when(
              data: (profile) {
                if (profile == null) return const SizedBox.shrink();
                return Column(
                  children: [
                    _buildDaySelector(colorScheme),
                    const SizedBox(height: 16),
                    _buildShiftAvailabilityCard(profile, theme),
                    const SizedBox(height: 16),
                    const Divider(height: 1), 
                    const SizedBox(height: 16),
                  ],
                );
              },
              loading: () => const LinearProgressIndicator(minHeight: 2),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
          
          // Job Queue Tabs - Pinned
          SliverPersistentHeader(
            delegate: _StickyTabBarDelegate(
              child: Container(
                color: DesignTokens.background,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildQueueTab(
                            context,
                            index: 0,
                            label: 'Requests',
                            isSelected: _selectedJobTab == 0,
                            count: ref.watch(jobRequestsStreamProvider).valueOrNull?.length,
                          ),
                        ),
                        Expanded(
                          child: _buildQueueTab(
                            context,
                            index: 1,
                            label: 'Active',
                            isSelected: _selectedJobTab == 1,
                          ),
                        ),
                        Expanded(
                          child: _buildQueueTab(
                            context,
                            index: 2,
                            label: 'Upcoming',
                            isSelected: _selectedJobTab == 2,
                          ),
                        ),
                        Expanded(
                          child: _buildQueueTab(
                            context,
                            index: 3,
                            label: 'History',
                            isSelected: _selectedJobTab == 3,
                          ),
                        ),
                      ],
                    ),
                  ),
              ),
            ),
            pinned: true,
          ),
        ],
        body: _buildJobQueueList(activeJobs, upcomingJobs, ref.watch(completedJobsProvider)),
      ),
    );
  }

  Widget _buildDaySelector(ColorScheme colorScheme) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: _weekDays.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final isSelected = _selectedDayIndex == index;
          // Just for demo, assuming next days. In real app, map to actual dates.
          final dateNum = DateTime.now().add(Duration(days: index - _todayIndex)).day;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDayIndex = index;
              });
            },
            child: Container(
              width: 56,
              decoration: BoxDecoration(
                color: isSelected ? colorScheme.primary : colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? colorScheme.primary : colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _weekDays[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$dateNum',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShiftAvailabilityCard(ProviderProfile profile, ThemeData theme) {
    final currentDay = _weekDays[_selectedDayIndex];
    final isAvailable = profile.availability[currentDay] ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isAvailable
            ? DesignTokens.success.withValues(alpha: 0.1)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAvailable
              ? DesignTokens.success.withValues(alpha: 0.3)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isAvailable ? DesignTokens.success : theme.colorScheme.outline,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isAvailable ? Icons.check : Icons.close,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAvailable ? 'You are Available' : 'Not Available',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isAvailable ? DesignTokens.successDark : theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  isAvailable ? 'Receiving jobs for $currentDay' : 'Not receiving jobs for $currentDay',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isAvailable,
            onChanged: (val) => _toggleAvailability(profile, currentDay, val),
            activeThumbColor: DesignTokens.success,
          ),
        ],
      ),
    );
  }

  Widget _buildQueueTab(BuildContext context, {required int index, required String label, required bool isSelected, int? count}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedJobTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // Keep tight
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            if (count != null && count > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: DesignTokens.error,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Center(
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildJobQueueList(
    AsyncValue<List<ProviderJob>> activeJobs,
    AsyncValue<List<ProviderJob>> upcomingJobs,
    AsyncValue<List<ProviderJob>> historyJobs,
  ) {
      if (_selectedJobTab == 0) {
        // Requests
        return ref.watch(jobRequestsStreamProvider).when(
            data: (requests) {
                if (requests.isEmpty) {
                    return _buildEmptyState('No new requests', 'New jobs assigned to you will appear here.');
                }
                final providerId = ref.read(currentProviderIdProvider);
                return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                    itemCount: requests.length,
                    itemBuilder: (itemContext, index) {
                         final job = requests[index];
                         return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: JobCard(
                                job: job,
                                onAccept: () async {
                                    try {
                                        await JobFirestoreService().acceptJob(jobId: job.id, providerId: providerId);
                                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job accepted!')));
                                    } catch (e) {
                                         if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                    }
                                },
                                onDecline: () async {
                                    try {
                                        await JobFirestoreService().declineJob(jobId: job.id, providerId: providerId);
                                         if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job declined')));
                                    } catch (e) {
                                         if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                    }
                                },
                            ),
                         );
                    }
                );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
        );
      } else if (_selectedJobTab == 1) {
          // Active Jobs
          return activeJobs.when(
            data: (jobs) {
                if (jobs.isEmpty) {
                    return _buildEmptyState('No Active Jobs', 'Active jobs in progress will appear here.');
                }
                return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                    itemCount: jobs.length,
                    itemBuilder: (itemContext, index) {
                         final job = jobs[index];
                         return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: JobCard(
                                job: job,
                                onTap: () => _handleJobTap(context, job),
                            ),
                         );
                    },
                );
            },
            loading: () => ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: 3,
                itemBuilder: (_, __) => const Padding(padding: EdgeInsets.only(bottom: 12), child: JobCardSkeleton())
            ),
             error: (e, _) => Center(child: Text('Error: $e')),
          );
      } else if (_selectedJobTab == 2) {
          // Upcoming 
          return upcomingJobs.when(
               data: (jobs) {
                 if (jobs.isEmpty) {
                    return _buildEmptyState('No Upcoming Jobs', 'Jobs scheduled for the future will appear here.');
                 }
                 return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                    itemCount: jobs.length,
                    itemBuilder: (itemContext, index) {
                         final job = jobs[index];
                         return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: JobCard(
                                job: job,
                                isUpcoming: true,
                                onViewDetails: () => Navigator.of(context).push(
                                   MaterialPageRoute(builder: (_) => ActiveJobDetailsScreen(job: job)),
                                ),
                            ),
                         );
                    },
                 );
               },
               loading: () => const Center(child: CircularProgressIndicator()),
               error: (e, _) => Center(child: Text('Error: $e')),
          );
      } else {
        // History
        return historyJobs.when(
          data: (jobs) {
            if (jobs.isEmpty) {
              return _buildEmptyState('No Job History', 'Completed jobs will appear here.');
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
              itemCount: jobs.length,
              itemBuilder: (itemContext, index) {
                final job = jobs[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: JobCard(
                    job: job,
                    // You might want a slightly different styling or distinct card for history
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ActiveJobDetailsScreen(job: job),
                      ),
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        );
      }
  }

  Widget _buildEmptyState(String title, String message) {
      return Center(
          child: EmptyStateCard(
            icon: Icons.inbox_outlined,
            title: title,
            message: message,
          ),
      );
  }
  
  void _handleJobTap(BuildContext context, ProviderJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActiveJobDetailsScreen(job: job),
      ),
    );
  }

}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyTabBarDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 72; // Appx height

  @override
  double get minExtent => 72;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}
