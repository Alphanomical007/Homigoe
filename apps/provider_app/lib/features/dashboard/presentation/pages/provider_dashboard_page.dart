import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../widgets/status_header.dart';
import '../widgets/earnings_chart.dart';
import 'package:provider_app/features/jobs/presentation/pages/active_job_details_screen.dart';
import 'package:provider_app/features/dashboard/domain/models/job_request_mapper.dart';
import 'package:provider_app/features/dashboard/domain/models/job_request.dart' as request_model;

import '../providers/dashboard_providers.dart';
import 'package:provider_app/features/jobs/domain/models/provider_job.dart';
import 'package:provider_app/features/dashboard/domain/models/dashboard_stats.dart';


import 'package:intl/intl.dart';
import 'package:provider_app/shared/widgets/cards/modern_card.dart' as modern;
import 'package:provider_app/shared/widgets/states/job_card_skeleton.dart';
import '../../../notifications/domain/models/provider_notification.dart';
import '../../../notifications/presentation/pages/provider_notifications_page.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../notifications/presentation/widgets/provider_notification_alert.dart';
import '../../../profile/presentation/pages/provider_profile_tab.dart';
import 'package:provider_app/features/location/services/location_service.dart';
import 'package:provider_app/features/jobs/presentation/widgets/job_offer_alert.dart';
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../jobs/presentation/providers/job_providers.dart';
import '../../../jobs/presentation/widgets/job_card.dart';
import '../../../earnings/presentation/pages/earnings_page.dart';

enum _EarningsRange { today, week, month, allTime }

/// Modern provider dashboard with earnings chart and job queue
class ProviderDashboardPage extends ConsumerStatefulWidget {
  const ProviderDashboardPage({super.key});

  @override
  ConsumerState<ProviderDashboardPage> createState() =>
      _ProviderDashboardPageState();
}

class _ProviderDashboardPageState extends ConsumerState<ProviderDashboardPage> {
  late final ProviderSubscription<
      AsyncValue<List<ProviderNotification>>> _notificationSubscription;
  final Set<String> _handledNotificationIds = <String>{};
  bool _hasHydratedNotifications = false;
  bool _notificationAlertVisible = false;
  int _selectedJobTab = 0; // 0 = Requests, 1 = Active, 2 = Upcoming

  @override
  void initState() {
    super.initState();
    // Listen for incoming job requests
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(jobAlertListenerProvider);
    });

    _notificationSubscription = ref.listenManual<
      AsyncValue<List<ProviderNotification>>
    >(
      providerNotificationsProvider,
      (previous, next) {
        final List<ProviderNotification>? notifications = next.value;
        if (notifications == null || notifications.isEmpty) {
          return;
        }

        if (!_hasHydratedNotifications) {
          _hasHydratedNotifications = true;
          for (final notification in notifications) {
            if (notification.isUnread) {
              _handledNotificationIds.add(notification.id);
            }
          }
          final mostRecent = notifications.firstWhere(
            (n) => n.isUnread,
            orElse: () => notifications.first,
          );
          if (!_handledNotificationIds.contains(mostRecent.id)) {
            _handledNotificationIds.add(mostRecent.id);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _showBreakingNotificationAlert(mostRecent);
              }
            });
          }
          return;
        }

        for (final ProviderNotification notification in notifications) {
          if (!notification.isUnread) {
            _handledNotificationIds.add(notification.id);
            continue;
          }
          if (_handledNotificationIds.contains(notification.id)) {
            continue;
          }
          _handledNotificationIds.add(notification.id);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _showBreakingNotificationAlert(notification);
            }
          });
          break;
        }
      },
    );
  }

  @override
  void dispose() {
    _notificationSubscription.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final providerStatus = ref.watch(providerStatusProvider);
    final dashboardStats = ref.watch(dashboardStatsProvider);
    final jobQueue = ref.watch(jobQueueProvider);
    final upcomingJobs = ref.watch(upcomingJobsProvider);


    final notificationInbox = ref.watch(providerNotificationInboxProvider);
    ref.watch(providerNotificationsProvider);

    // Listen for provider status changes to toggle location tracking
    ref.listen(providerStatusProvider, (previous, next) async {
      if (next.isOnline) {
        try {
          await ref.read(locationServiceProvider).startTracking();
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Failed to start location tracking. Please enable GPS.',
                ),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
            // Revert to offline if tracking fails
            ref.read(providerStatusProvider.notifier).toggleStatus(false);
          }
        }
      } else {
        await ref.read(locationServiceProvider).stopTracking();
      }
    });

    // Listen for NEW incoming job offers
    ref.listen<ProviderJob?>(
      incomingJobProvider,
      (previous, next) {
        if (next != null && (previous == null || previous.id != next.id)) {
          // Verify we haven't already shown this one in this session
          // Note: handledJobIds in the service prevents stream re-emits, 
          // but this checks if screen is already showing something.
          WidgetsBinding.instance.addPostFrameCallback((_) {
             if (mounted) {
               _showJobOfferAlert(context, next);
             }
          });
        }
      },
    );

    final int? unreadNotifications = notificationInbox.when<int?>(
      data: (summary) => summary?.unreadCount ?? 0,
      loading: () => null,
      error: (error, stackTrace) => null,
    );

    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: CustomScrollView(
        slivers: [
          // Status Header
          SliverToBoxAdapter(
            child: StatusHeader(
              isOnline: providerStatus.isOnline,
              onStatusChanged: (value) {
                ref.read(providerStatusProvider.notifier).toggleStatus(value);
              },
              unreadCount: unreadNotifications,
              onNotificationsTap: () => _openNotifications(context),
              onProfileTap: () => _openProfile(context),
            ),
          ),

          // Earnings Chart Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: modern.ModernCard(
                padding: const EdgeInsets.all(24),
                margin: EdgeInsets.zero,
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
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            dashboardStats.when(
                              data: (stats) => Text(
                                '₹${stats.weeklyEarnings.toStringAsFixed(0)}',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              loading: () =>
                                  const CircularProgressIndicator(),
                              error: (Object error, StackTrace stackTrace) {
                                debugPrint(
                                  'Weekly earnings load failed: $error',
                                );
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
                            color: Theme.of(context).colorScheme.secondary.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: dashboardStats.when(
                            data: (stats) => Text(
                              '+${stats.weeklyGrowth.toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.secondary,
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
                        onTap: () => _showEarningsBreakdown(context, stats),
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
              data: (stats) => SliverToBoxAdapter(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Ensure the card width is constrained

                      
                    return Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      children: [
                        buildStatCard(
                          label: 'Today',
                          value: '₹${stats.earningsToday.toStringAsFixed(0)}',
                          icon: Icons.today,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                        buildStatCard(
                          label: 'Jobs Done',
                          value: stats.jobsCompletedToday.toString(),
                          icon: Icons.check_circle_outline,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        buildStatCard(
                          label: 'Rating',
                          value: stats.currentRating.toStringAsFixed(1),
                          icon: Icons.star_outline,
                          color: DesignTokens.warning,
                          onTap: () => _showRatingInfo(context, stats),
                        ),
                        buildStatCard(
                          label: 'Response',
                          value: '${(stats.responseRate * 100).toStringAsFixed(0)}%',
                          icon: Icons.timer_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    );
                  },
                ),
              ),
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => SliverToBoxAdapter(
                child: Center(child: Text('Failed to load stats: $error')),
              ),
            ),
          ),

          // Job Queue Section with Tabs
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Job Queue',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      // Optional: See All button logic could go here
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_selectedJobTab == 0)
            ref.watch(jobRequestsStreamProvider).when(
              data: (requests) {
                if (requests.isEmpty) {
                  return SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: EmptyStateCard(
                        icon: Icons.assignment_turned_in_outlined,
                        title: 'No new requests',
                        message: 'New jobs assigned to you will appear here.',
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final job = requests[index];
                      // Use providerId from currentProviderIdProvider, we need to read it here if not available
                      // We'll trust the callback handles to use correct providerId if we pass one, or modify _DashboardRequestCard
                      // _DashboardRequestCard logic above needs providerId. Let's obtain it.
                      // Actually providerId is not passed to _DashboardRequestCard, the callbacks are constructed here.
                      final providerId = ref.read(currentProviderIdProvider);
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: JobCard(
  job: job,
  onAccept: () async {
                                try {
                                    await JobFirestoreService().acceptJob(jobId: job.id, providerId: providerId);
                                    if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job accepted!')));
                                    }
                                } catch (e) {
                                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                }
                            },
                            onDecline: () async {
                                try {
                                    await JobFirestoreService().declineJob(jobId: job.id, providerId: providerId);
                                    if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job declined')));
                                    }
                                } catch (e) {
                                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                }
                            },
                        ),
                      );
                    }, childCount: requests.length),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverToBoxAdapter(child: Text('Error: $e')),
            )
          else if (_selectedJobTab == 1)
            jobQueue.when(
              data: (jobs) {
                if (jobs.isEmpty) {
                  return SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: EmptyStateCard(
                        icon: Icons.inbox_outlined,
                        title: 'No Active Jobs',
                        message:
                            'Active jobs in progress will appear here.',
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final job = jobs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: JobCard(
  job: job.toProviderJob(),
  onTap: () => _handleJobTap(context, job.toProviderJob()),
                        ),
                      );
                    }, childCount: jobs.length),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: JobCardSkeleton(),
                    ),
                    childCount: 3,
                  ),
                ),
              ),
              error: (error, _) => SliverToBoxAdapter(
                child: Center(child: Text('Error loading jobs: $error')),
              ),
            )
          else
            upcomingJobs.when(
              data: (jobs) {
                 if (jobs.isEmpty) {
                  return SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: EmptyStateCard(
                        icon: Icons.calendar_today_outlined,
                        title: 'No Upcoming Jobs',
                        message:
                            'Jobs scheduled for the future will appear here.',
                      ),
                    ),
                  );
                }
                
                return SliverPadding(
                   padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                   sliver: SliverList(
                     delegate: SliverChildBuilderDelegate((context, index) {
                       final job = jobs[index];
                       return Padding(
                         padding: const EdgeInsets.only(bottom: 12),
                         child: JobCard(
                           job: job, 
                           isUpcoming: true,
                           onViewDetails: () {
                             Navigator.of(context).push(
                               MaterialPageRoute(
                                 builder: (_) => ActiveJobDetailsScreen(job: job),
                               ),
                             );
                           },
                           onCallCustomer: () {
                             // Implement call logic or show snackbar
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Calling customer...')));
                           },
                           onChatWithCustomer: () {
                             // Implement chat logic
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening chat...')));
                           },
                        ),
                       );
                     }, childCount: jobs.length),
                   ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              error: (error, _) => SliverToBoxAdapter(
                child: Center(child: Text('Error loading upcoming jobs: $error')),
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildQueueTab(
    BuildContext context, {
    required int index,
    required String label,
    required bool isSelected,
    int? count,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _selectedJobTab = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.surface
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
            ),
            if (count != null && count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onError,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showBreakingNotificationAlert(
    ProviderNotification notification,
  ) async {
    if (_notificationAlertVisible || !mounted) {
      return;
    }

    _notificationAlertVisible = true;
    try {
      final ProviderNotificationAlertResult? result =
          await showDialog<ProviderNotificationAlertResult>(
            context: context,
            barrierDismissible: false,
            barrierColor: Colors.black.withValues(alpha: 0.75),
            builder: (context) =>
                ProviderNotificationAlert(notification: notification),
          );

      if (!mounted) {
        return;
      }

      if (result == ProviderNotificationAlertResult.viewDetails) {
        await _handleNotificationAlertView(notification);
      } else {
        await ref
            .read(providerNotificationServiceProvider)
            .markAsRead(notification.id);
      }
    } finally {
      _notificationAlertVisible = false;
    }
  }

  Future<void> _handleNotificationAlertView(
    ProviderNotification notification,
  ) async {
    await ref
        .read(providerNotificationServiceProvider)
        .markAsRead(notification.id);

    if (!mounted) {
      return;
    }

    final bool opened = await _openNotificationTarget(notification);
    if (!mounted) {
      return;
    }

    if (!opened) {
      Navigator.of(context).pushNamed(ProviderNotificationsPage.routeName);
    }
  }

  Future<bool> _openNotificationTarget(
    ProviderNotification notification,
  ) async {
    final String? deepLink = notification.deepLink;
    if (deepLink != null && deepLink.isNotEmpty) {
      try {
        Navigator.of(context).pushNamed(deepLink);
        return true;
      } catch (error, stackTrace) {
        debugPrint(
          'DashboardPage: failed to open deep link $deepLink - $error',
        );
        debugPrintStack(stackTrace: stackTrace);
      }
    }

    final String? orderId = notification.orderId;
    if (orderId != null && orderId.isNotEmpty) {
      try {
        final jobService = ref.read(jobFirestoreServiceProvider);
        final ProviderJob? job = await jobService.getJobById(orderId);
        if (!mounted) {
          return true;
        }
        if (job == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Job details unavailable. It may have been removed.',
              ),
            ),
          );
          return false;
        }

        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => ActiveJobDetailsScreen(job: job),
            settings: RouteSettings(name: 'job-details/$orderId'),
          ),
        );
        return true;
      } catch (error, stackTrace) {
        debugPrint('DashboardPage: error opening job $orderId - $error');
        debugPrintStack(stackTrace: stackTrace);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open the linked job. Please try again.'),
            ),
          );
        }
      }
    }

    return false;
  }

  void _openNotifications(BuildContext context) {
    Navigator.of(context).pushNamed(ProviderNotificationsPage.routeName);
  }



  Future<void> _showRatingInfo(
    BuildContext context,
    DashboardStats stats,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.star, color: DesignTokens.warning),
              SizedBox(width: DesignTokens.spacing8),
              const Text('Rating insights'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your current rating is ${stats.currentRating.toStringAsFixed(2)} out of 5.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: DesignTokens.spacing12),
              Text(
                'Keep delivering great service to maintain your rating. Encourage happy customers to leave feedback to boost visibility.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            PrimaryButton(
              label: 'Request reviews',
              fullWidth: false,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'We will remind your recent customers to review you.',
                    ),
                  ),
                );
              },
              height: DesignTokens.buttonHeightSm,
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEarningsBreakdown(
    BuildContext context,
    DashboardStats stats, {
    _EarningsRange initialRange = _EarningsRange.week,
  }) async {
    var selectedRange = initialRange;

    double valueForRange(_EarningsRange range) {
      switch (range) {
        case _EarningsRange.today:
          return stats.earningsToday;
        case _EarningsRange.week:
          return stats.weeklyEarnings;
        case _EarningsRange.month:
          return stats.monthlyEarnings;
        case _EarningsRange.allTime:
          return stats.allTimeEarnings;
      }
    }

    String labelForRange(_EarningsRange range) {
      switch (range) {
        case _EarningsRange.today:
          return 'Today';
        case _EarningsRange.week:
          return 'This Week';
        case _EarningsRange.month:
          return 'This Month';
        case _EarningsRange.allTime:
          return 'All Time';
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (bottomSheetContext) {
        final safeBottom = MediaQuery.of(bottomSheetContext).viewPadding.bottom;

        return SafeArea(
          top: false,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.92,
            builder: (context, scrollController) {
              return StatefulBuilder(
                builder: (context, setModalState) {
                  final selectedValue = valueForRange(selectedRange);
                  final formattedValue = _formatCurrency(selectedValue);

                  return SingleChildScrollView(
                    controller: scrollController,
                    padding: EdgeInsets.fromLTRB(
                      DesignTokens.spacing20,
                      DesignTokens.spacing16,
                      DesignTokens.spacing20,
                      DesignTokens.spacing20 + safeBottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ),
                        ),
                        SizedBox(height: DesignTokens.spacing16),
                        Text(
                          'Earnings breakdown',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: DesignTokens.spacing12),
                        Wrap(
                          spacing: DesignTokens.spacing8,
                          runSpacing: DesignTokens.spacing8,
                          children: _EarningsRange.values.map((range) {
                            final isSelected = range == selectedRange;
                            return ChoiceChip(
                              label: Text(
                                labelForRange(range),
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (_) {
                                setModalState(() {
                                  selectedRange = range;
                                });
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  DesignTokens.radiusLg,
                                ),
                              ),
                              selectedColor: Theme.of(context).colorScheme.primary.withValues(
                                alpha: 0.12,
                              ),
                              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                              side: BorderSide(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.outlineVariant,
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: DesignTokens.spacing20),
                        AnimatedSwitcher(
                          duration: DesignTokens.durationFast,
                          child: Column(
                            key: ValueKey<_EarningsRange>(selectedRange),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                labelForRange(selectedRange),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              SizedBox(height: DesignTokens.spacing4),
                              Text(
                                formattedValue,
                                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: DesignTokens.spacing16),
                        Divider(color: Theme.of(context).colorScheme.outlineVariant),
                        SizedBox(height: DesignTokens.spacing16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _EarningsRange.values.map((range) {
                            final formatted = _formatCurrency(
                              valueForRange(range),
                            );
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: DesignTokens.spacing12,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    labelForRange(range),
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    formatted,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: DesignTokens.spacing12),
                        PrimaryButton(
                          label: 'View detailed earnings',
                          onPressed: () {
                            Navigator.of(bottomSheetContext).pop();
                            _navigateToEarningsDetail(context, stats);
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  void _navigateToEarningsDetail(BuildContext context, DashboardStats stats) {
    final providerId = ref.read(currentProviderIdProvider);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => EarningsPage(providerId: providerId),
      ),
    );
  }
  
  void _handleJobTap(BuildContext context, ProviderJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActiveJobDetailsScreen(job: job),
      ),
    );
  }

  Widget buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    Color? color,
    String? trend,
    bool isPositiveTrend = true,
    VoidCallback? onTap,
  }) {
    return SizedBox(
       width: (MediaQuery.of(context).size.width - 60) / 2, // Approximate
       child: modern.StatCard(
        label: label,
        value: value,
        icon: icon,
        color: color,
        trend: trend,
        isPositiveTrend: isPositiveTrend,
        onTap: onTap,
       ),
    );
  }

  String _formatCurrency(double value) {
    return NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(value);
  }

  Future<void> _showJobOfferAlert(BuildContext context, ProviderJob job) async {
    // Show the dialog
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // Force User to interact
      builder: (context) {
        // Map ProviderJob to JobRequest
        final offer = request_model.JobRequest(
          id: job.id,
          serviceName: job.serviceName,
          customerName: job.customerName,
          address: job.address,
          scheduledAt: job.scheduledDate,
          amount: job.price,
          status: request_model.JobStatus.pending,
          customerPhone: job.customerPhone,
          serviceDescription: job.serviceDescription,
          instructions: job.instructions,
          customerId: job.customerId,
        );

        return JobOfferAlert(
          offer: offer,
          onAccept: () async {
            Navigator.of(context).pop(); // Close dialog first
            
            ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(content: Text('Accepting job...')),
            );

            await ref.read(incomingJobProvider.notifier).acceptJob(job.id);
          },
          onReject: () async {
            Navigator.of(context).pop();
            await ref.read(incomingJobProvider.notifier).declineJob(job.id);
          },
        );
      },
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ProviderProfileTab(),
      ),
    );
  }
}


