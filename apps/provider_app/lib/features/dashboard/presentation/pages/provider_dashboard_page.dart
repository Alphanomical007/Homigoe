import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:provider_app/shared/widgets/cards/modern_card.dart' as modern;

import 'package:provider_app/features/location/services/location_service.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';


import '../../../jobs/domain/models/provider_job.dart';

import '../../../jobs/presentation/pages/active_job_details_screen.dart';
import '../../../jobs/presentation/pages/provider_history_page.dart';
import '../../../jobs/presentation/widgets/job_offer_alert.dart';
import '../../../notifications/domain/models/provider_notification.dart';
import '../../../notifications/presentation/pages/provider_notifications_page.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../notifications/presentation/widgets/provider_notification_alert.dart';
import '../../../shell/presentation/controllers/provider_shell_controller.dart';

import '../../domain/models/dashboard_stats.dart';
import '../../domain/models/job_request.dart' as request_model;
import '../providers/dashboard_providers.dart';
import 'package:provider_app/features/emergency/presentation/pages/emergency_page.dart';
import '../widgets/status_header.dart';

import '../../../profile/presentation/providers/profile_providers.dart';

import '../../../payouts/presentation/providers/payout_providers.dart';
import '../../../payouts/domain/models/provider_payout_request.dart';
import '../../../payouts/presentation/widgets/provider_withdraw_sheet.dart';


enum _EarningsRange { today, week, month, allTime }
enum _ProgressRange { today, week }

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

  _ProgressRange _progressRange = _ProgressRange.today;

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

  Widget _buildMiniMetric(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final borderRadius = BorderRadius.circular(DesignTokens.radiusLg);

    return Material(
      color: colorScheme.surfaceContainerHighest,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  color: colorScheme.onSurfaceVariant,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final providerStatus = ref.watch(providerStatusProvider);
    final dashboardStats = ref.watch(dashboardStatsProvider);
    final completedEarningsAsync = ref.watch(providerCompletedEarningsProvider);
    final profileAsync = ref.watch(providerProfileStreamProvider);
    ref.watch(providerNotificationInboxProvider);
    ref.watch(providerNotificationsProvider);

    String greetingForNow() {
      final hour = DateTime.now().hour;
      if (hour < 12) return 'Good morning';
      if (hour < 17) return 'Good afternoon';
      return 'Good evening';
    }

    String providerDisplayName() {
      final name = profileAsync.valueOrNull?.name.trim() ?? '';
      if (name.isEmpty) return '';
      final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      return parts.isEmpty ? name : parts.first;
    }

    String formatWorked(int minutes) {
      if (minutes <= 0) return '0m';
      final h = minutes ~/ 60;
      final m = minutes % 60;
      if (h <= 0) return '${m}m';
      if (m == 0) return '${h}h';
      return '${h}h ${m}m';
    }

    // Listen for provider status changes to toggle location tracking
    ref.listen(providerStatusProvider, (previous, next) async {
      if (next.isOnline) {
        try {
          await ref.read(locationServiceProvider).startTracking();
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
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
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('New job alert: ${next.serviceName}'),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  duration: const Duration(seconds: 2),
                ),
              );
              _showJobOfferAlert(context, next);
            }
          });
        }
      },
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Global activity pill is rendered by ProviderAppShell.
          // This page only renders its own scroll content.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: CustomScrollView(
                slivers: [
    
              // Status Header
              SliverToBoxAdapter(
                child: StatusHeader(
                  isOnline: providerStatus.isOnline,
                  onStatusChanged: (value) {
                    ref.read(providerStatusProvider.notifier).toggleStatus(value);
                  },
                  greetingLine: (() {
                    final displayName = providerDisplayName();
                    final base = greetingForNow();
                    return displayName.isNotEmpty ? '$base, $displayName' : base;
                  })(),
                  onEmergencyTap: () {
                     Navigator.of(context).push(
                       MaterialPageRoute(builder: (_) => const EmergencyPage()),
                     );
                  },
                ),
              ),

              // My Progress (no chart here; chart lives in Earnings page)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: modern.ModernCard(
                    padding: const EdgeInsets.all(20),
                    margin: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Progress',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<_ProgressRange>(
                          segments: const [
                            ButtonSegment<_ProgressRange>(
                              value: _ProgressRange.today,
                              label: Text('Today'),
                              icon: Icon(Icons.today_rounded),
                            ),
                            ButtonSegment<_ProgressRange>(
                              value: _ProgressRange.week,
                              label: Text('This Week'),
                              icon: Icon(Icons.date_range_rounded),
                            ),
                          ],
                          selected: <_ProgressRange>{_progressRange},
                          onSelectionChanged: (selection) {
                            if (selection.isEmpty) return;
                            setState(() => _progressRange = selection.first);
                          },
                        ),
                        const SizedBox(height: 16),
                        dashboardStats.when(
                          data: (stats) {
                            final bool isToday = _progressRange == _ProgressRange.today;
                            final String earnings = isToday
                                ? '₹${stats.earningsToday.toStringAsFixed(0)}'
                                : '₹${stats.weeklyEarnings.toStringAsFixed(0)}';
                            final String jobs = isToday
                                ? stats.jobsCompletedToday.toString()
                                : stats.jobsCompleted.toString();

                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final bool compact = constraints.maxWidth < 560;
                                if (compact) {
                                  return Column(
                                    children: [
                                      _buildMiniMetric(
                                        context,
                                        label: isToday ? 'Earnings today' : 'Earnings this week',
                                        value: earnings,
                                        icon: Icons.account_balance_wallet_outlined,
                                        onTap: () {
                                          ProviderShellController.tabIndex.value = 1;
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      _buildMiniMetric(
                                        context,
                                        label: isToday ? 'Jobs today' : 'Jobs done',
                                        value: jobs,
                                        icon: Icons.task_alt_rounded,
                                        onTap: () {
                                          Navigator.of(context, rootNavigator: true).push(
                                            MaterialPageRoute(
                                              builder: (_) => const ProviderHistoryPage(),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  );
                                }

                                return Row(
                                  children: [
                                    Expanded(
                                      child: _buildMiniMetric(
                                        context,
                                        label: isToday ? 'Earnings today' : 'Earnings this week',
                                        value: earnings,
                                        icon: Icons.account_balance_wallet_outlined,
                                        onTap: () {
                                          ProviderShellController.tabIndex.value = 1;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildMiniMetric(
                                        context,
                                        label: isToday ? 'Jobs today' : 'Jobs done',
                                        value: jobs,
                                        icon: Icons.task_alt_rounded,
                                        onTap: () {
                                          Navigator.of(context, rootNavigator: true).push(
                                            MaterialPageRoute(
                                              builder: (_) => const ProviderHistoryPage(),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          error: (_, __) => const Text('Failed to load progress'),
                        ),
                        const SizedBox(height: 12),
                        completedEarningsAsync.when(
                          data: (_) {
                            // The worked-minutes computation happens in the stats builder above; this
                            // widget ensures a stable layout while entries stream is loading.
                            // We still show a single metric row here so the user can see Time Worked.
                            final entries = completedEarningsAsync.valueOrNull ?? const [];
                            final now = DateTime.now();
                            final startOfToday = DateTime(now.year, now.month, now.day);
                            final startOfWeek = startOfToday.subtract(
                              Duration(days: startOfToday.weekday - DateTime.monday),
                            );

                            int minutesWorked = 0;
                            for (final e in entries) {
                              final d = DateTime(
                                e.completedAt.year,
                                e.completedAt.month,
                                e.completedAt.day,
                              );
                              if (_progressRange == _ProgressRange.today) {
                                if (d == startOfToday) minutesWorked += e.durationMinutes;
                              } else {
                                if (!d.isBefore(startOfWeek)) minutesWorked += e.durationMinutes;
                              }
                            }

                            return _buildMiniMetric(
                              context,
                              label: _progressRange == _ProgressRange.today
                                  ? 'Time worked today'
                                  : 'Time worked this week',
                              value: formatWorked(minutesWorked),
                              icon: Icons.schedule_rounded,
                              onTap: () {
                                Navigator.of(context, rootNavigator: true).push(
                                  MaterialPageRoute(
                                    builder: (_) => const ProviderHistoryPage(),
                                  ),
                                );
                              },
                            );
                          },
                          loading: () => _buildMiniMetric(
                            context,
                            label: _progressRange == _ProgressRange.today
                                ? 'Time worked today'
                                : 'Time worked this week',
                            value: '--',
                            icon: Icons.schedule_rounded,
                          ),
                          error: (_, __) => _buildMiniMetric(
                            context,
                            label: _progressRange == _ProgressRange.today
                                ? 'Time worked today'
                                : 'Time worked this week',
                            value: '--',
                            icon: Icons.schedule_rounded,
                          ),
                        ),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = constraints.maxWidth < 360;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                SizedBox(
                                  width: isNarrow
                                      ? constraints.maxWidth
                                      : (constraints.maxWidth - 12) / 2,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      ProviderShellController.tabIndex.value = 1;
                                    },
                                    icon: const Icon(Icons.show_chart_rounded),
                                    label: const Text('View earnings'),
                                  ),
                                ),
                                SizedBox(
                                  width: isNarrow
                                      ? constraints.maxWidth
                                      : (constraints.maxWidth - 12) / 2,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.of(context, rootNavigator: true).push(
                                        MaterialPageRoute(
                                          builder: (_) => const ProviderHistoryPage(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.history_rounded),
                                    label: const Text('Job history'),
                                  ),
                                ),
                              ],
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
                        final double spacing = 20;
                        final double maxWidth = constraints.maxWidth;
                        final double cardWidth =
                            maxWidth > spacing ? (maxWidth - spacing) / 2 : maxWidth;
                        return Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          children: [
                            _buildStatCard(
                              label: 'Today',
                              value: '₹${stats.earningsToday.toStringAsFixed(0)}',
                              icon: Icons.today,
                              color: Theme.of(context).colorScheme.tertiary,
                              onTap: () => _showEarningsBreakdown(
                                context,
                                stats,
                                initialRange: _EarningsRange.today,
                              ),
                              cardWidth: cardWidth,
                            ),
                            _buildStatCard(
                              label: 'Jobs Done',
                              value: stats.jobsCompletedToday.toString(),
                              icon: Icons.check_circle_outline,
                              color: Theme.of(context).colorScheme.secondary,
                              onTap: () {
                                Navigator.of(context, rootNavigator: true).push(
                                  MaterialPageRoute(
                                    builder: (_) => const ProviderHistoryPage(),
                                  ),
                                );
                              },
                              cardWidth: cardWidth,
                            ),
                            _buildStatCard(
                              label: 'Rating',
                              value: stats.currentRating.toStringAsFixed(1),
                              icon: Icons.star_outline,
                              color: DesignTokens.warning,
                              onTap: () => _showRatingInfo(context, stats),
                              cardWidth: cardWidth,
                            ),
                            _buildStatCard(
                              label: 'Response',
                              value: '${(stats.responseRate * 100).toStringAsFixed(0)}%',
                              icon: Icons.timer_outlined,
                              color: Theme.of(context).colorScheme.primary,
                              onTap: () {
                                // Response rate is impacted by how quickly you react to alerts & job offers.
                                ProviderShellController.tabIndex.value = 3;
                              },
                              cardWidth: cardWidth,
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
    
              // Wallet Balance Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                       modern.ModernCard(
                         padding: const EdgeInsets.all(24),
                         child: Column(
                           children: [
                             Text(
                               'Total Balance',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                             ),
                             const SizedBox(height: 8),
                             dashboardStats.when(
                                data: (stats) => Text(
                                  '₹${stats.earningsToday.toStringAsFixed(0)}',
                                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                loading: () => const Text('...'),
                                error: (_,__) => const Text('₹0'),
                             ),
                             const SizedBox(height: 16),
                             PrimaryButton(
                               label: 'Withdraw', 
                               icon: Icons.account_balance_wallet_outlined,
                               onPressed: () async {
                                  debugPrint('DEBUG: Dashboard Withdraw pressed');
                                  try {
                                    final stats = dashboardStats.valueOrNull ?? DashboardStats.empty();

                                    final List<ProviderPayoutRequest> payouts =
                                      ref.read(providerPayoutRequestsProvider).valueOrNull ??
                                        const <ProviderPayoutRequest>[];
                                  final now = DateTime.now();
                                  final weekStart = DateTime(now.year, now.month, now.day)
                                      .subtract(Duration(days: now.weekday - DateTime.monday));
                                  final weekEnd = weekStart.add(const Duration(days: 6));
                                    final reserved = payouts
                                      .where((ProviderPayoutRequest p) =>
                                          p.periodStart.isAtSameMomentAs(weekStart) &&
                                          p.periodEnd.isAtSameMomentAs(weekEnd) &&
                                          (p.status == ProviderPayoutStatus.pending ||
                                              p.status == ProviderPayoutStatus.approved ||
                                              p.status == ProviderPayoutStatus.paid))
                                      .fold<double>(0, (sum, p) => sum + p.amount);

                                    final alreadyRequested = payouts.any((ProviderPayoutRequest p) =>
                                      p.periodStart.isAtSameMomentAs(weekStart) &&
                                      p.periodEnd.isAtSameMomentAs(weekEnd) &&
                                      (p.status == ProviderPayoutStatus.pending ||
                                          p.status == ProviderPayoutStatus.approved ||
                                          p.status == ProviderPayoutStatus.paid));

                                    final double computedAvailable =
                                      (stats.weeklyEarnings - reserved)
                                        .clamp(0.0, double.infinity)
                                        .toDouble();

                                    // Always open the sheet so the provider can see details/payout accounts.
                                    // If already requested, disable request by passing available=0.
                                    final double available = alreadyRequested ? 0.0 : computedAvailable;

                                    if (alreadyRequested) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('This week payout is already requested'),
                                        ),
                                      );
                                    } else if (available <= 0) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('No withdrawable amount for this week'),
                                        ),
                                      );
                                    }

                                    debugPrint('DEBUG: Dashboard Withdraw modal opening (available=$available)');
                                    final bool? requested = await showModalBottomSheet<bool>(
                                      context: context,
                                      useRootNavigator: true,
                                      isScrollControlled: true,
                                      useSafeArea: true,
                                      showDragHandle: true,
                                      backgroundColor: Theme.of(context).colorScheme.surface,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(24),
                                        ),
                                      ),
                                      builder: (_) => ProviderWithdrawSheet(
                                        availableAmount: available,
                                        periodStart: weekStart,
                                        periodEnd: weekEnd,
                                      ),
                                    );

                                    if (!context.mounted) return;
                                    if (requested == true) {
                                      ref.invalidate(providerPayoutRequestsProvider);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Payout request submitted'),
                                        ),
                                      );
                                    }
                                  } catch (e, st) {
                                    debugPrint('ERROR: Dashboard Withdraw failed: $e\n$st');
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Withdraw failed: $e'),
                                        ),
                                      );
                                    }
                                  }
                               },
                             ),
                             ],
                         ),
                       ),
                    ],
                  ),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
    
              // Shortcut to Shifts
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () {
                      ProviderShellController.tabIndex.value = 2;
                    }, 
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_month, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'View your Active & Upcoming Shifts',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.primary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.of(context).padding.bottom +
                      70 +
                      16 +
                      DesignTokens.spacing12 +
                      200 +
                      24,
                ),
              ),
                ],
              ),
            ),
          ),
        ],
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


  




  String _formatCurrency(double value) {
    return NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(value);
  }

  Future<void> _showJobOfferAlert(BuildContext context, ProviderJob job) async {
    // Show the dialog
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // Force User to interact
      builder: (dialogContext) {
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
            Navigator.of(dialogContext).pop(); // Close dialog
            
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text('Accepting job...')),
              );
            }

            await ref.read(incomingJobProvider.notifier).acceptJob(job.id);
          },
          onReject: () async {
            Navigator.of(dialogContext).pop();
            await ref.read(incomingJobProvider.notifier).declineJob(job.id);
          },
        );
      },
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
    double? cardWidth,
  }) {
    final double resolvedWidth = cardWidth ?? (MediaQuery.of(context).size.width - 60) / 2;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: resolvedWidth,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
             color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


