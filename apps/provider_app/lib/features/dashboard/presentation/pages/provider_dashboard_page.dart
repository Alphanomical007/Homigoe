import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/cards/modern_card.dart' as modern;
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../widgets/status_header.dart';
import '../widgets/earnings_chart.dart';
import '../widgets/job_queue_card.dart';
import '../../domain/models/job_request.dart';
import '../../domain/models/dashboard_stats.dart';
import '../providers/dashboard_providers.dart';
import '../../../jobs/presentation/widgets/incoming_job_alert.dart';
import '../../../jobs/presentation/pages/active_job_details_screen.dart';
import '../../../home/domain/models/provider_job.dart' show ProviderJob;
import '../../../home/presentation/pages/earnings_detail_screen.dart';
import '../../../notifications/domain/models/provider_notification.dart';
import '../../../notifications/presentation/pages/provider_notifications_page.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../notifications/presentation/widgets/provider_notification_alert.dart';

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
          _handledNotificationIds.addAll(
            notifications.map((ProviderNotification item) => item.id),
          );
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
    final incomingJob = ref.watch(incomingJobProvider);
    final notificationInbox = ref.watch(providerNotificationInboxProvider);
    ref.watch(providerNotificationsProvider);

    final int? unreadNotifications = notificationInbox.when<int?>(
      data: (summary) => summary?.unreadCount ?? 0,
      loading: () => null,
      error: (Object error, StackTrace stackTrace) {
        debugPrint('DashboardPage: failed to read inbox summary - $error');
        debugPrintStack(stackTrace: stackTrace);
        return 0;
      },
    );

    // Show incoming job alert when available
    if (incomingJob != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showIncomingJobAlert(context, incomingJob);
      });
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(jobQueueProvider);
        },
        color: Theme.of(context).colorScheme.primary,
        backgroundColor: Theme.of(context).colorScheme.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                      final double maxWidth = constraints.maxWidth;
                      const double targetTileWidth = 260;
                      const double gap = 12;

                      int columns = (maxWidth / (targetTileWidth + gap))
                          .floor();
                      if (columns < 1) columns = 1;
                      if (columns > 3) columns = 3;

                      final double computedWidth =
                          (maxWidth - gap * (columns - 1)) / columns;

                      Widget buildStatCard({
                        required String label,
                        required String value,
                        required IconData icon,
                        Color? color,
                        String? trend,
                        bool isPositiveTrend = true,
                        _EarningsRange? defaultRange,
                        VoidCallback? onTap,
                      }) {
                        final effectiveOnTap =
                            onTap ??
                            (defaultRange == null
                                ? null
                                : () => _showEarningsBreakdown(
                                    context,
                                    stats,
                                    initialRange: defaultRange,
                                  ));

                        return SizedBox(
                          width: computedWidth,
                          child: modern.StatCard(
                            label: label,
                            value: value,
                            icon: icon,
                            color: color,
                            trend: trend,
                            isPositiveTrend: isPositiveTrend,
                            onTap: effectiveOnTap,
                          ),
                        );
                      }

                      final jobList = jobQueue.maybeWhen<List<JobRequest>>(
                        data: (jobs) => jobs,
                        orElse: () => const <JobRequest>[],
                      );

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          buildStatCard(
                            label: 'Earnings Today',
                            value: '₹${stats.earningsToday.toStringAsFixed(0)}',
                            icon: Icons.account_balance_wallet,
                            color: Theme.of(context).colorScheme.primary,
                            trend: stats.earningsTrend > 0
                                ? '+${stats.earningsTrend.toStringAsFixed(1)}%'
                                : null,
                            isPositiveTrend: stats.earningsTrend >= 0,
                            defaultRange: _EarningsRange.today,
                          ),
                          buildStatCard(
                            label: 'Jobs Done',
                            value: '${stats.jobsCompleted}',
                            icon: Icons.check_circle,
                            color: Theme.of(context).colorScheme.secondary,
                            trend: stats.jobsTrend > 0
                                ? '+${stats.jobsTrend.toStringAsFixed(1)}%'
                                : null,
                            isPositiveTrend: stats.jobsTrend >= 0,
                            onTap: () => _showJobsSummary(context, jobList),
                          ),
                          buildStatCard(
                            label: 'Rating',
                            value: stats.currentRating.toStringAsFixed(1),
                            icon: Icons.star,
                            color: Theme.of(context).colorScheme.tertiary,
                            onTap: () => _showRatingInfo(context, stats),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                loading: () =>
                    const SliverToBoxAdapter(child: SizedBox(height: 150)),
                error: (Object error, StackTrace stackTrace) {
                  debugPrint('Stats grid load failed: $error');
                  return const SliverToBoxAdapter(child: SizedBox(height: 150));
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
                    Text(
                      'Job Queue',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: jobQueue.when(
                        data: (jobs) => Text(
                          '${jobs.length} pending',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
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
                  return SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: EmptyStateCard(
                          icon: Icons.inbox_outlined,
                          title: 'No Jobs in Queue',
                          message:
                              'When customers request your services, they will appear here. Make sure you are online to receive job requests!',
                        ),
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
                        child: JobQueueCard(
                          job: job,
                          onTap: () => _handleJobTap(context, job),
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
                      child: _JobCardSkeleton(),
                    ),
                    childCount: 3,
                  ),
                ),
              ),
              error: (error, _) => SliverFillRemaining(
                child: Center(child: Text('Error loading jobs: $error')),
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
            builder: (_) =>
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
            builder: (_) => ActiveJobDetailsScreen(job: job),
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

  void _handleJobTap(BuildContext context, JobRequest job) {
    // Navigate to job details
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Opening job: ${job.serviceName}')));
  }

  void _openNotifications(BuildContext context) {
    Navigator.of(context).pushNamed(ProviderNotificationsPage.routeName);
  }

  String _formatCurrency(double amount) {
    final int decimals = amount == amount.roundToDouble() ? 0 : 2;
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: decimals,
    ).format(amount);
  }

  Future<void> _showJobsSummary(
    BuildContext context,
    List<JobRequest> jobs,
  ) async {
    final statusCounts = <JobStatus, int>{};
    for (final job in jobs) {
      statusCounts[job.status] = (statusCounts[job.status] ?? 0) + 1;
    }

    String statusLabel(JobStatus status) {
      if (status == JobStatus.pending) return 'Awaiting response';
      if (status == JobStatus.accepted) return 'Accepted';
      if (status == JobStatus.inProgress) return 'In progress';
      if (status == JobStatus.completed) return 'Completed';
      return 'Cancelled';
    }

    final selectedJob = await showModalBottomSheet<JobRequest?>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (sheetContext) {
        final visibleJobs = jobs.take(3).toList();
        final safeBottom = MediaQuery.of(sheetContext).viewPadding.bottom;

        return SafeArea(
          top: false,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            minChildSize: 0.45,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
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
                      'Job queue overview',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: DesignTokens.spacing12),
                    if (statusCounts.isEmpty)
                      Text(
                        'You have no jobs waiting right now. Stay online to receive new requests!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      )
                    else ...[
                      Wrap(
                        spacing: DesignTokens.spacing8,
                        runSpacing: DesignTokens.spacing8,
                        children: statusCounts.entries.map((entry) {
                          final status = entry.key;
                          final count = entry.value;
                          return Chip(
                            label: Text(
                              '$count • ${statusLabel(status)}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                          );
                        }).toList(),
                      ),
                      SizedBox(height: DesignTokens.spacing16),
                      ...visibleJobs.map((job) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: DesignTokens.spacing12,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job.serviceName,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: DesignTokens.spacing4),
                                Text(
                                  'Customer: ${job.customerName}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                SizedBox(height: DesignTokens.spacing4),
                                Text(
                                  'Scheduled: ${DateFormat('MMM d • hh:mm a').format(job.scheduledAt)}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      if (jobs.length > visibleJobs.length)
                        Text(
                          '+${jobs.length - visibleJobs.length} more in queue',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                    SizedBox(height: DesignTokens.spacing20),
                    PrimaryButton(
                      label: statusCounts.isEmpty ? 'Close' : 'Manage queue',
                      onPressed: () {
                        final jobToOpen =
                            statusCounts.isNotEmpty && visibleJobs.isNotEmpty
                            ? visibleJobs.first
                            : null;
                        Navigator.of(sheetContext).pop(jobToOpen);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    if (!context.mounted || selectedJob == null) {
      return;
    }

    _handleJobTap(context, selectedJob);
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => EarningsDetailScreen(
          jobs: const <ProviderJob>[],
          totalRevenue: stats.allTimeEarnings,
        ),
      ),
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
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: CircularProgressIndicator(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
  }
}
