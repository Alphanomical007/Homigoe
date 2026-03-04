
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:provider_app/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:provider_app/features/dashboard/presentation/pages/incentives_page.dart';
import 'package:provider_app/features/dashboard/presentation/pages/rate_card_page.dart';
import 'package:provider_app/features/dashboard/domain/models/dashboard_stats.dart';
import 'package:provider_app/features/dashboard/domain/models/completed_earning_entry.dart';
import 'package:provider_app/features/jobs/presentation/pages/provider_history_page.dart';
import 'package:provider_app/features/payouts/domain/models/provider_payout_request.dart';
import 'package:provider_app/features/payouts/presentation/providers/payout_providers.dart';
import 'package:provider_app/features/payouts/presentation/widgets/provider_withdraw_sheet.dart';
import 'package:provider_app/features/settings/presentation/pages/floating_cash_page.dart';
import 'package:provider_app/features/settings/presentation/pages/help_support_page.dart';
import 'package:provider_app/shared/theme/design_tokens.dart';

enum _EarningsView { day, week }

class ProviderEarningsPage extends ConsumerStatefulWidget {
  const ProviderEarningsPage({super.key});

  @override
  ConsumerState<ProviderEarningsPage> createState() =>
      _ProviderEarningsPageState();
}

class _ProviderEarningsPageState extends ConsumerState<ProviderEarningsPage> {
  _EarningsView _view = _EarningsView.week;
  late DateTime _selectedWeekStart;

  @override
  void initState() {
    super.initState();
    _selectedWeekStart = _startOfWeek(DateTime.now());
  }

  static DateTime _startOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime _startOfWeek(DateTime value) {
    final day = _startOfDay(value);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  static ({DateTime start, DateTime end}) _weekRange(DateTime weekStart) {
    final start = _startOfDay(weekStart);
    final end = start.add(const Duration(days: 6));
    return (start: start, end: end);
  }

  static List<double> _weeklySeries(
    List<CompletedEarningEntry> entries,
    DateTime weekStart,
  ) {
    final start = _startOfDay(weekStart);
    final totals = List<double>.filled(7, 0);
    for (final e in entries) {
      final d = _startOfDay(e.completedAt);
      final idx = d.difference(start).inDays;
      if (idx >= 0 && idx < 7) {
        totals[idx] += e.amount;
      }
    }
    return List<double>.unmodifiable(totals);
  }

  static double _sumForRange(
    List<CompletedEarningEntry> entries,
    DateTime start,
    DateTime end,
  ) {
    final startDay = _startOfDay(start);
    final endDay = _startOfDay(end);
    double total = 0;
    for (final e in entries) {
      final d = _startOfDay(e.completedAt);
      if (!d.isBefore(startDay) && !d.isAfter(endDay)) {
        total += e.amount;
      }
    }
    return total;
  }

  static double _growthPercent(double current, double previous) {
    if (previous <= 0) {
      return current > 0 ? 100.0 : 0.0;
    }
    return ((current - previous) / previous) * 100.0;
  }

  @override
  Widget build(BuildContext context) {
    final dashboardStats = ref.watch(dashboardStatsProvider);
    final payoutsAsync = ref.watch(providerPayoutRequestsProvider);
    final completedEarningsAsync = ref.watch(providerCompletedEarningsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalInset = screenWidth >= 1200
        ? 32.0
        : screenWidth >= 900
            ? 24.0
            : 16.0;

    Widget centeredContent(Widget child) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: child,
        ),
      );
    }

    Future<void> showRatingInfo(DashboardStats stats) async {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Rating'),
            content: Text(
              'Your current rating is ${stats.currentRating.toStringAsFixed(2)} out of 5.\n\n'
              'Keep delivering great service to maintain and improve your rating.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    }

    Future<void> showEarningsBreakdown(
      DashboardStats stats, {
      _EarningsBreakdownRange initialRange = _EarningsBreakdownRange.week,
    }) async {
      if (!context.mounted) return;

      var selectedRange = initialRange;

      double valueForRange(_EarningsBreakdownRange range) {
        switch (range) {
          case _EarningsBreakdownRange.today:
            return stats.earningsToday;
          case _EarningsBreakdownRange.week:
            return stats.weeklyEarnings;
          case _EarningsBreakdownRange.month:
            return stats.monthlyEarnings;
          case _EarningsBreakdownRange.allTime:
            return stats.allTimeEarnings;
        }
      }

      String labelForRange(_EarningsBreakdownRange range) {
        switch (range) {
          case _EarningsBreakdownRange.today:
            return 'Today';
          case _EarningsBreakdownRange.week:
            return 'This Week';
          case _EarningsBreakdownRange.month:
            return 'This Month';
          case _EarningsBreakdownRange.allTime:
            return 'All Time';
        }
      }

      String formatCurrency(double value) {
        return NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(value);
      }

      await showModalBottomSheet<void>(
        context: context,
        backgroundColor: theme.colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        isScrollControlled: true,
        builder: (bottomSheetContext) {
          final safeBottom = MediaQuery.of(bottomSheetContext).viewPadding.bottom;

          return SafeArea(
            top: false,
            child: StatefulBuilder(
              builder: (context, setModalState) {
                final formatted = formatCurrency(valueForRange(selectedRange));
                return Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + safeBottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Earnings breakdown',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _EarningsBreakdownRange.values.map((range) {
                          final isSelected = range == selectedRange;
                          return ChoiceChip(
                            label: Text(labelForRange(range)),
                            selected: isSelected,
                            onSelected: (_) {
                              setModalState(() {
                                selectedRange = range;
                              });
                            },
                            selectedColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                            backgroundColor: theme.colorScheme.surfaceContainerHighest,
                            side: BorderSide(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        formatted,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tip: Withdrawals are processed weekly.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                );
              },
            ),
          );
        },
      );
    }

    ({DateTime start, DateTime end}) currentWeekRange() {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - DateTime.monday));
      final end = start.add(const Duration(days: 6));
      return (start: start, end: end);
    }

    Future<void> showLoadError(String title, Object error) async {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(title),
            content: Text(error.toString()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    }

    double weekReservedAmount(List<ProviderPayoutRequest> payouts) {
      final range = currentWeekRange();
      return payouts
          .where((p) =>
              p.periodStart.isAtSameMomentAs(range.start) &&
              p.periodEnd.isAtSameMomentAs(range.end) &&
              (p.status == ProviderPayoutStatus.pending ||
                  p.status == ProviderPayoutStatus.approved ||
                  p.status == ProviderPayoutStatus.paid))
          .fold<double>(0, (sum, p) => sum + p.amount);
    }

    bool hasBlockingWeekRequest(List<ProviderPayoutRequest> payouts) {
      final range = currentWeekRange();
      return payouts.any((p) =>
          p.periodStart.isAtSameMomentAs(range.start) &&
          p.periodEnd.isAtSameMomentAs(range.end) &&
          (p.status == ProviderPayoutStatus.pending ||
              p.status == ProviderPayoutStatus.approved ||
              p.status == ProviderPayoutStatus.paid));
    }

    String statusLabel(ProviderPayoutStatus status) {
      switch (status) {
        case ProviderPayoutStatus.pending:
          return 'Pending';
        case ProviderPayoutStatus.approved:
          return 'Approved';
        case ProviderPayoutStatus.paid:
          return 'Paid';
        case ProviderPayoutStatus.rejected:
          return 'Rejected';
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          // Header
           SliverAppBar(
            backgroundColor: DesignTokens.background,
            title: const Text('Earnings', style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: false,
            floating: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.help_outline_rounded),
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(builder: (_) => const HelpSupportPage()),
                  );
                },
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: centeredContent(
              Padding(
                padding: EdgeInsets.fromLTRB(horizontalInset, 8, horizontalInset, 4),
                child: SegmentedButton<_EarningsView>(
                segments: const [
                  ButtonSegment<_EarningsView>(
                    value: _EarningsView.day,
                    label: Text('Day'),
                    icon: Icon(Icons.today_rounded),
                  ),
                  ButtonSegment<_EarningsView>(
                    value: _EarningsView.week,
                    label: Text('Week'),
                    icon: Icon(Icons.date_range_rounded),
                  ),
                ],
                selected: <_EarningsView>{_view},
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  setState(() => _view = selection.first);
                },
                ),
              ),
            ),
          ),

          if (_view == _EarningsView.week)
            SliverToBoxAdapter(
              child: centeredContent(
                Padding(
                  padding: EdgeInsets.fromLTRB(horizontalInset, 8, horizontalInset, 4),
                  child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedWeekStart =
                              _selectedWeekStart.subtract(const Duration(days: 7));
                        });
                      },
                      icon: const Icon(Icons.chevron_left_rounded),
                      tooltip: 'Previous week',
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          (() {
                            final range = _weekRange(_selectedWeekStart);
                            return '${DateFormat('d MMM').format(range.start)} – ${DateFormat('d MMM').format(range.end)}';
                          })(),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    Builder(
                      builder: (context) {
                        final currentWeekStart = _startOfWeek(DateTime.now());
                        final canGoNext =
                            !_startOfDay(_selectedWeekStart).isAtSameMomentAs(currentWeekStart);
                        return IconButton(
                          onPressed: canGoNext
                              ? () {
                                  setState(() {
                                    final next = _selectedWeekStart
                                        .add(const Duration(days: 7));
                                    _selectedWeekStart = next.isAfter(currentWeekStart)
                                        ? currentWeekStart
                                        : next;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                          tooltip: 'Next week',
                        );
                      },
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedWeekStart = _startOfWeek(DateTime.now());
                        });
                      },
                      child: const Text('This week'),
                    ),
                  ],
                  ),
                ),
              ),
            ),

          // Main Earnings Summary & Chart
          SliverToBoxAdapter(
            child: dashboardStats.when(
              data: (stats) => completedEarningsAsync.when(
                data: (entries) {
                  final selectedRange = _weekRange(_selectedWeekStart);
                  final selectedWeekTotal = _view == _EarningsView.week
                      ? _sumForRange(entries, selectedRange.start, selectedRange.end)
                      : stats.earningsToday;

                  final prevRange = _weekRange(
                    _selectedWeekStart.subtract(const Duration(days: 7)),
                  );
                  final previousWeekTotal = _sumForRange(
                    entries,
                    prevRange.start,
                    prevRange.end,
                  );
                  final selectedGrowth = _growthPercent(
                    selectedWeekTotal,
                    previousWeekTotal,
                  );

                  final series = _weeklySeries(entries, _selectedWeekStart);

                  Future<void> openWithdrawSheet() async {
                    debugPrint('DEBUG: Earnings Withdraw action');
                    try {
                      final range = currentWeekRange();
                      final payouts = payoutsAsync.valueOrNull ??
                          const <ProviderPayoutRequest>[];

                      final bool isBlocked = hasBlockingWeekRequest(payouts);

                      final reserved = weekReservedAmount(payouts);
                      final double computedAvailable = (stats.weeklyEarnings - reserved)
                          .clamp(0.0, double.infinity)
                          .toDouble();

                      // Always open the sheet so users can see details and payout accounts.
                      // If blocked (already requested) we disable the request action.
                      final double available = isBlocked ? 0.0 : computedAvailable;

                      if (isBlocked && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('This week payout is already requested'),
                          ),
                        );
                      } else if (available <= 0 && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No withdrawable amount for this week'),
                          ),
                        );
                      }

                      debugPrint(
                        'DEBUG: Earnings Withdraw modal opening (available=$available)',
                      );
                      final bool? requested = await showModalBottomSheet<bool>(
                        context: context,
                        useRootNavigator: true,
                        isScrollControlled: true,
                        useSafeArea: true,
                        showDragHandle: true,
                        backgroundColor: theme.colorScheme.surface,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        builder: (_) => ProviderWithdrawSheet(
                          availableAmount: available,
                          periodStart: range.start,
                          periodEnd: range.end,
                        ),
                      );

                      if (requested == true && context.mounted) {
                        ref.invalidate(providerPayoutRequestsProvider);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Payout request submitted'),
                          ),
                        );
                      }
                    } catch (e, st) {
                      debugPrint('ERROR: Earnings Withdraw failed: $e\n$st');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Withdraw failed: $e'),
                          ),
                        );
                      }
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                    // Total Earnings Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary,
                            colorScheme.primary.withValues(alpha: 0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _view == _EarningsView.day ? 'Today' : 'Week',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.onPrimary.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _view == _EarningsView.day
                                ? DateFormat('EEE, MMM d').format(DateTime.now())
                                : (() {
                                    final range = selectedRange;
                                    return '${DateFormat('d MMM').format(range.start)} – ${DateFormat('d MMM').format(range.end)}';
                                  })(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onPrimary.withValues(alpha: 0.75),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            NumberFormat.currency(symbol: '₹', decimalDigits: 0)
                                .format(selectedWeekTotal),
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                               color: colorScheme.onPrimary.withValues(alpha: 0.16),
                               borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_view == _EarningsView.week) ...[
                                  Icon(
                                    selectedGrowth >= 0
                                        ? Icons.trending_up
                                        : Icons.trending_down,
                                    color: colorScheme.onPrimary,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '${selectedGrowth >= 0 ? '+' : ''}${selectedGrowth.toStringAsFixed(1)}% vs last week',
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: colorScheme.onPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ] else ...[
                                  Icon(
                                    Icons.task_alt_rounded,
                                    color: colorScheme.onPrimary,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '${stats.jobsCompletedToday} jobs today • ${(stats.responseRate * 100).toStringAsFixed(0)}% response',
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: colorScheme.onPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Withdraw summary
                    Material(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () async {
                          debugPrint('DEBUG: Earnings Withdraw card tapped');
                          await openWithdrawSheet();
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Withdrawable (this week)',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Builder(
                                  builder: (context) {
                                    final payouts = payoutsAsync.valueOrNull ?? const <ProviderPayoutRequest>[];
                                    final reserved = weekReservedAmount(payouts);
                                    final available =
                                        (stats.weeklyEarnings - reserved)
                                            .clamp(0.0, double.infinity)
                                            .toDouble();
                                    return Text(
                                      NumberFormat.currency(symbol: '₹', decimalDigits: 0)
                                          .format(available),
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Requests are processed weekly',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              FilledButton.icon(
                                onPressed: () async {
                                  debugPrint('DEBUG: Earnings Withdraw button pressed');
                                  await openWithdrawSheet();
                                },
                                icon: const Icon(Icons.account_balance_wallet_outlined),
                                label: const Text('Withdraw'),
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final payouts = payoutsAsync.valueOrNull ??
                                      const <ProviderPayoutRequest>[];
                                  final reserved = weekReservedAmount(payouts);
                                  final available = (stats.weeklyEarnings - reserved)
                                      .clamp(0.0, double.infinity)
                                      .toDouble();
                                  final summary = StringBuffer()
                                    ..writeln('Week earnings: ₹${stats.weeklyEarnings.toStringAsFixed(0)}')
                                    ..writeln('Reserved for payout: ₹${reserved.toStringAsFixed(0)}')
                                    ..writeln('Withdrawable now: ₹${available.toStringAsFixed(0)}');
                                  await Clipboard.setData(ClipboardData(text: summary.toString()));
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Earnings summary copied')),
                                  );
                                },
                                icon: const Icon(Icons.copy_rounded),
                                label: const Text('Copy summary'),
                              ),
                            ],
                          ),
                        ],
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Chart
                    if (_view == _EarningsView.week)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Earnings trend',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 16),
                            AspectRatio(
                              aspectRatio: 1.5,
                              child: _EarningsChart(dailyEarnings: series),
                            ),
                          ],
                        ),
                      ),
                      ],
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(child: Text('Error loading earnings: $err')),
                ),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, stack) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(child: Text('Error loading stats: $err')),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Stats Grid
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontalInset),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.crossAxisExtent;
                final crossAxisCount = maxWidth >= 960 ? 4 : 2;
                final aspectRatio = maxWidth >= 960 ? 1.6 : 1.4;
                return SliverGrid.count(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: aspectRatio,
                  children: [
                 dashboardStats.when(
                  data: (stats) => _StatCard(
                    label: 'Today',
                    value: '₹${stats.earningsToday.toStringAsFixed(0)}',
                    icon: Icons.today,
                      color: colorScheme.tertiary,
                      onTap: () => showEarningsBreakdown(
                        stats,
                        initialRange: _EarningsBreakdownRange.today,
                      ),
                  ),
                  loading: () => _StatCard(
                    label: 'Today',
                    value: '…',
                    icon: Icons.today,
                    color: colorScheme.tertiary,
                    onTap: null,
                  ),
                  error: (e,__) => _StatCard(
                    label: 'Today',
                    value: '—',
                    icon: Icons.today,
                    color: colorScheme.tertiary,
                    onTap: () => showLoadError('Failed to load earnings', e),
                  ),
                ),
                dashboardStats.when(
                   data: (stats) => _StatCard(
                    label: 'This Month',
                    value: '₹${stats.monthlyEarnings.toStringAsFixed(0)}',
                    icon: Icons.calendar_view_month,
                      color: colorScheme.secondary,
                      onTap: () => showEarningsBreakdown(
                        stats,
                        initialRange: _EarningsBreakdownRange.month,
                      ),
                  ),
                   loading: () => _StatCard(
                     label: 'This Month',
                     value: '…',
                     icon: Icons.calendar_view_month,
                     color: colorScheme.secondary,
                   ),
                  error: (e,__) => _StatCard(
                    label: 'This Month',
                    value: '—',
                    icon: Icons.calendar_view_month,
                    color: colorScheme.secondary,
                    onTap: () => showLoadError('Failed to load earnings', e),
                  ),
                ),
                 dashboardStats.when(
                   data: (stats) => _StatCard(
                    label: 'Jobs Done',
                    value: '${stats.jobsCompleted}',
                    icon: Icons.work_outline,
                      color: colorScheme.primary,
                      onTap: () {
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                            builder: (_) => const ProviderHistoryPage(),
                          ),
                        );
                      },
                  ),
                   loading: () => _StatCard(
                     label: 'Jobs Done',
                     value: '…',
                     icon: Icons.work_outline,
                     color: colorScheme.primary,
                   ),
                  error: (e,__) => _StatCard(
                    label: 'Jobs Done',
                    value: '—',
                    icon: Icons.work_outline,
                    color: colorScheme.primary,
                    onTap: () => showLoadError('Failed to load stats', e),
                  ),
                ),
                 dashboardStats.when(
                   data: (stats) => _StatCard(
                    label: 'Rating',
                    value: stats.currentRating.toStringAsFixed(1),
                    icon: Icons.star_outline,
                      color: DesignTokens.warning,
                      onTap: () => showRatingInfo(stats),
                  ),
                   loading: () => _StatCard(
                     label: 'Rating',
                     value: '…',
                     icon: Icons.star_outline,
                     color: DesignTokens.warning,
                   ),
                  error: (e,__) => _StatCard(
                    label: 'Rating',
                    value: '—',
                    icon: Icons.star_outline,
                    color: DesignTokens.warning,
                    onTap: () => showLoadError('Failed to load stats', e),
                  ),
                ),
              ],
                );
              },
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),

          // Incentives + Rate Card (already existed as full pages)
          SliverToBoxAdapter(
            child: centeredContent(
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalInset),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Incentives & rate card',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 640;
                      final cards = <Widget>[
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const IncentivesPage(),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme
                                    .colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.local_activity_outlined,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Incentives',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'View bonuses',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme
                                                .onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const RateCardPage(),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme
                                    .colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Rate card',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'View pricing',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme
                                                .onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ];

                      if (isCompact) {
                        return Column(
                          children: [
                            cards[0],
                            const SizedBox(height: 12),
                            cards[1],
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: cards[0]),
                          const SizedBox(width: 12),
                          Expanded(child: cards[1]),
                        ],
                      );
                    },
                  ),
                ],
                ),
              ),
            ),
          ),

          // Recent Activity Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Payouts',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(builder: (_) => const FloatingCashPage()),
                      );
                    },
                    child: const Text('See All'),
                  ),
                ],
              ),
            ),
          ),

          // Highlight card for most recent payout (if any)
          payoutsAsync.when<Widget>(
            data: (payouts) {
              if (payouts.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
              final recent = payouts.first;

              Color statusColor(ProviderPayoutStatus status) {
                switch (status) {
                  case ProviderPayoutStatus.paid:
                    return DesignTokens.success;
                  case ProviderPayoutStatus.approved:
                    return DesignTokens.info;
                  case ProviderPayoutStatus.rejected:
                    return DesignTokens.error;
                  case ProviderPayoutStatus.pending:
                    return DesignTokens.warning;
                }
              }

              final color = statusColor(recent.status);
              final amount = NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(recent.amount);
              final period = '${DateFormat('d MMM').format(recent.periodStart)} – ${DateFormat('d MMM').format(recent.periodEnd)}';
              final processed = recent.processedAt;

              String subtitle;
              if (recent.status == ProviderPayoutStatus.paid && processed != null) {
                subtitle = 'Transferred on ${DateFormat('MMM d, h:mm a').format(processed)}';
              } else if (processed != null) {
                subtitle = 'Updated on ${DateFormat('MMM d, h:mm a').format(processed)}';
              } else {
                subtitle = 'Weekly payout • ${statusLabel(recent.status)}';
              }

              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Material(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(builder: (_) => const FloatingCashPage()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                recent.status == ProviderPayoutStatus.paid
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.account_balance_wallet_outlined,
                                color: color,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    amount,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    subtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    period,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
            error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
          ),
          
          // Recent payouts list
          payoutsAsync.when<Widget>(
            data: (payouts) {
              if (payouts.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: Text(
                      'No payout requests yet',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final payout = payouts[index];
                    final Color statusColor;
                    switch (payout.status) {
                      case ProviderPayoutStatus.paid:
                        statusColor = DesignTokens.success;
                        break;
                      case ProviderPayoutStatus.approved:
                        statusColor = DesignTokens.info;
                        break;
                      case ProviderPayoutStatus.rejected:
                        statusColor = DesignTokens.error;
                        break;
                      case ProviderPayoutStatus.pending:
                        statusColor = DesignTokens.warning;
                        break;
                    }

                    final amount = NumberFormat.currency(symbol: '₹', decimalDigits: 0)
                        .format(payout.amount);
                    final period =
                        '${DateFormat('MMM d').format(payout.periodStart)} – ${DateFormat('MMM d').format(payout.periodEnd)}';
                    final processed = payout.processedAt;

                    final String subtitle = processed == null
                        ? period
                      : '$period • ${DateFormat('MMM d, h:mm a').format(processed)}';

                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                      child: Material(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(builder: (_) => const FloatingCashPage()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    payout.status == ProviderPayoutStatus.paid
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.account_balance_wallet_outlined,
                                    color: statusColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Weekly payout • ${statusLabel(payout.status)}',
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  amount,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: payouts.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (err, stack) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Failed to load payouts: $err'),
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
    );
  }
}

class _EarningsChart extends StatelessWidget {
  final List<double> dailyEarnings;

  const _EarningsChart({required this.dailyEarnings});

  @override
  Widget build(BuildContext context) {
    if (dailyEarnings.isEmpty) {
        return const Center(child: Text("No data available"));
    }

    // Identify max for scaling
    double maxY = 100;
    if (dailyEarnings.isNotEmpty) {
      maxY = dailyEarnings.reduce((curr, next) => curr > next ? curr : next);
      if (maxY == 0) maxY = 100;
    }
    // Add some buffer
    maxY = maxY * 1.2;

    final colorScheme = Theme.of(context).colorScheme;
    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            // tooltipBgColor: colorScheme.surfaceVariant, // Deprecated in some versions? Checks...
            // Using modern API if possible, else generic
             getTooltipItem: (group, groupIndex, rod, rodIndex) {
               return BarTooltipItem(
                 '₹${rod.toY.toInt()}',
                 TextStyle(
                   color: Theme.of(context).colorScheme.onInverseSurface,
                   fontWeight: FontWeight.bold,
                 ),
               );
             },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= dayLabels.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    dayLabels[index],
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(dailyEarnings.length, (index) {
           return BarChartGroupData(
             x: index,
             barRods: [
               BarChartRodData(
                 toY: dailyEarnings[index],
                 color: colorScheme.primary,
                 width: 12,
                 borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                 backDrawRodData: BackgroundBarChartRodData(
                   show: true,
                   toY: maxY,
                   color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                 ),
               ),
             ],
           );
        }),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16);

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _EarningsBreakdownRange { today, week, month, allTime }
