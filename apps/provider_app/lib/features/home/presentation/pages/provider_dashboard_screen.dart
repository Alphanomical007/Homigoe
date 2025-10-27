import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../jobs/presentation/pages/active_job_details_screen.dart';
import '../../../jobs/presentation/widgets/incoming_transmission_alert.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../shell/presentation/controllers/provider_shell_controller.dart';
import '../../data/services/job_alert_service.dart';
import '../../domain/models/provider_job.dart';
import '../providers/provider_status_provider.dart';

/// Provider dashboard redesigned with a modern material-first experience.
class ProviderDashboardScreen extends ConsumerStatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  ConsumerState<ProviderDashboardScreen> createState() => _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends ConsumerState<ProviderDashboardScreen> {
  final ProviderProfileService _profileService = ProviderProfileService();
  final JobAlertService _jobAlertService = JobAlertService();
  final JobFirestoreService _jobFirestoreService = JobFirestoreService();

  ProviderProfile? _profile;
  bool _isLoading = true;
  List<ProviderJob> _jobs = const <ProviderJob>[];
  StreamSubscription<ProviderJob>? _jobAlertSubscription;
  StreamSubscription<List<ProviderJob>>? _jobsStreamSubscription;

  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  String get _greetingName {
    final String? fullName = _profile?.name;
    if (fullName == null) return 'Provider';
    final String trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Provider';
    final List<String> parts = trimmed.split(RegExp(r'\s+'));
    return parts.isEmpty ? 'Provider' : parts.first;
  }

  double get _todayRevenue {
    final DateTime now = DateTime.now();
    return _jobs
        .where((ProviderJob job) => _shouldCountRevenue(job))
        .where((ProviderJob job) => _isSameDay(_effectiveRevenueDate(job), now))
        .fold(0, (double total, ProviderJob job) => total + job.price);
  }

  double get _monthRevenue {
    final DateTime now = DateTime.now();
    return _jobs
        .where((ProviderJob job) => _shouldCountRevenue(job))
        .where((ProviderJob job) => _isSameMonth(_effectiveRevenueDate(job), now))
        .fold(0, (double total, ProviderJob job) => total + job.price);
  }

  @override
  void initState() {
    super.initState();
    _jobAlertSubscription = _jobAlertService.jobAlerts.listen(_handleIncomingJob);
    _loadData();
  }

  @override
  void dispose() {
    _jobAlertSubscription?.cancel();
    _jobsStreamSubscription?.cancel();
    _jobAlertService.detachContext();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }
    try {
      final ProviderProfile? profile = await _profileService.getCurrentProfile();
      if (!mounted) return;

      if (profile != null) {
        await _jobAlertService.initialize(context: context, providerId: profile.id);
        await _jobsStreamSubscription?.cancel();
        _jobsStreamSubscription = _jobFirestoreService
            .getUpcomingJobs(profile.id)
            .listen((List<ProviderJob> jobs) {
          if (!mounted) return;
          setState(() {
            _jobs = List<ProviderJob>.from(jobs)
              ..sort((ProviderJob a, ProviderJob b) => a.scheduledDate.compareTo(b.scheduledDate));
          });
        });
      }

      if (!mounted) return;
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
      
      // Initialize the status provider with profile data
      if (profile != null) {
        ref.read(providerStatusProvider.notifier).initializeFromProfile(profile.isOnline);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleStatusChange(bool nextOnline) async {
    final currentOnline = ref.read(providerStatusProvider);
    if (nextOnline == currentOnline) return;

    await HomigoHaptics.toggleChanged(nextOnline);
    
    final success = await ref.read(providerStatusProvider.notifier).updateStatus(nextOnline);
    
    if (!success && mounted) {
      await _showErrorDialog('Unable to update your availability. Please try again.');
    }
  }

  Future<void> _showErrorDialog(String message) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Status not changed'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  List<ProviderJob> get _todayJobs {
    return _jobs
        .where((ProviderJob job) => job.isToday)
        .toList()
      ..sort((ProviderJob a, ProviderJob b) => a.scheduledDate.compareTo(b.scheduledDate));
  }

  List<ProviderJob> get _incomingRequests {
    return _jobs
        .where((ProviderJob job) => job.status == JobStatus.pending)
        .toList()
      ..sort((ProviderJob a, ProviderJob b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final bool isOnline = ref.watch(providerStatusProvider);
    final List<double> earningsLastWeek = _earningsForLastSevenDays;
    final double chartMax = earningsLastWeek.isEmpty
        ? 1000
        : (earningsLastWeek.reduce((a, b) => a > b ? a : b) * 1.2).clamp(500, double.infinity);

    return ScaffoldMessenger(
      key: _scaffoldMessengerKey,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              await _loadData();
            },
            color: AppColors.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
              children: [
                _buildHeader(theme, isOnline),
                SizedBox(height: AppSpacing.lg),
                _buildEarningsChart(theme, earningsLastWeek, chartMax),
                SizedBox(height: AppSpacing.lg),
                _buildStatGrid(theme),
                SizedBox(height: AppSpacing.xl),
                _buildSectionHeader('Today\'s Job Queue', trailing: '${_todayJobs.length} jobs'),
                SizedBox(height: AppSpacing.md),
                if (_todayJobs.isEmpty)
                  _buildEmptyState('No jobs scheduled for today. Stay online to get more requests.'),
                ..._todayJobs.map((job) => Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: _JobCard(
                        job: job,
                        onTap: () => _handleJobTap(job),
                        onPrimaryAction: () => _handleJobTap(job),
                        primaryLabel: 'View details',
                        secondaryLabel: 'Navigate',
                        onSecondaryAction: () => _showSnack('Navigation launched for ${job.serviceName}'),
                      ),
                    )),
                if (_incomingRequests.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.xl),
                  _buildSectionHeader('Incoming Requests', trailing: '${_incomingRequests.length} waiting'),
                  SizedBox(height: AppSpacing.md),
                  ..._incomingRequests.map((job) => Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.md),
                        child: _JobCard(
                          job: job,
                          highlight: true,
                          onTap: () => _handleJobTap(job),
                          primaryLabel: 'Accept',
                          secondaryLabel: 'Decline',
                          onPrimaryAction: () => _handleRequestAction(job, accepted: true),
                          onSecondaryAction: () => _handleRequestAction(job, accepted: false),
                        ),
                      )),
                ],
                SizedBox(height: AppSpacing.xl),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.grid_view_rounded),
                  label: const Text('Open Jobs Board'),
                  onPressed: () async {
                    await HomigoHaptics.selectionChanged();
                    ProviderShellController.tabIndex.value = 1;
                  },
                ),
                SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isOnline) {
    final statusColor = isOnline ? AppColors.primary : AppColors.border;
    final name = _greetingName;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: isOnline
              ? [AppColors.primary.withValues(alpha: 0.18), theme.colorScheme.surface]
              : [theme.colorScheme.surface, theme.colorScheme.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: isOnline ? 0.28 : 0.12),
            blurRadius: isOnline ? 30 : 16,
            spreadRadius: isOnline ? 2 : 0,
          ),
        ],
        border: Border.all(color: statusColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hi, $name',
                      style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      isOnline
                          ? 'You\'re visible to customers. Stay ready for new requests.'
                          : 'You\'re currently offline. Go online to start receiving jobs.',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isOnline ? Icons.wifi_tethering : Icons.power_settings_new,
                          color: statusColor,
                          size: 18,
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Text(
                          isOnline ? 'You are Online' : 'You are Offline',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Switch.adaptive(
                    value: isOnline,
                    activeColor: AppColors.primary,
                    onChanged: _handleStatusChange,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _MetricChip(
                  label: 'Revenue today',
                  value: _formatCurrency(_todayRevenue),
                  icon: Icons.payments_outlined,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: _MetricChip(
                  label: 'Revenue this month',
                  value: _formatCurrency(_monthRevenue),
                  icon: Icons.calendar_month,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsChart(ThemeData theme, List<double> earnings, double maxY) {
    if (earnings.every((value) => value == 0)) {
  return _buildEmptyChartCard(theme);
    }

    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Earnings Overview', style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w700)),
                    SizedBox(height: AppSpacing.xs),
                    Text('Last 7 days', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up, size: 18, color: AppColors.success),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      '+${_weekOverWeekGrowth.toStringAsFixed(1)}%',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.border.withValues(alpha: 0.2),
                    dashArray: [6, 10],
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      interval: (maxY / 4).clamp(200, double.infinity),
                      getTitlesWidget: (value, _) => Text(
                        '₹${value.toInt()}',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= earnings.length) {
                          return const SizedBox.shrink();
                        }
                        final DateTime day = DateTime.now().subtract(Duration(days: 6 - index));
                        final labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(labels[day.weekday % 7], style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (int i = 0; i < earnings.length; i++) FlSpot(i.toDouble(), earnings[i])
                    ],
                    isCurved: true,
                    barWidth: 5,
                    gradient: LinearGradient(colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.2)]),
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (FlSpot spot, __, ___, ____) => FlDotCirclePainter(
                        radius: 5.5,
                        color: AppColors.primary,
                        strokeWidth: 3,
                        strokeColor: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.primary.withValues(alpha: 0.28),
                          AppColors.primary.withValues(alpha: 0.02),
                        ],
                      ),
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

  Widget _buildEmptyChartCard(ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Earnings Overview', style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w700)),
          SizedBox(height: AppSpacing.sm),
          Text(
            'We\'ll start plotting your performance once you complete a few jobs.',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          SizedBox(height: AppSpacing.lg),
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Icon(Icons.show_chart, color: AppColors.textSecondary, size: 40),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid(ThemeData theme) {
    final stats = [
      _StatItem('Earnings Today', _formatCurrency(_todayRevenue), Icons.payments_outlined, AppColors.primary),
      _StatItem('Jobs Completed', _completedJobsToday.toString(), Icons.check_circle_outline, AppColors.success),
      _StatItem('Current Rating', (_profile?.rating ?? 0).toStringAsFixed(1), Icons.star_rounded, Colors.amber),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 700 ? 3 : 1;
        return GridView.builder(
          itemCount: stats.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: crossAxisCount > 1 ? 1.9 : 3.5,
          ),
          itemBuilder: (context, index) {
            final stat = stats[index];
            return Container(
              padding: EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: stat.accent.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: stat.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(stat.icon, color: stat.accent, size: 24),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(stat.title, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                        SizedBox(height: AppSpacing.xs),
                        Text(stat.value, style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, {String? trailing}) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w700)),
        ),
        if (trailing != null)
          Text(trailing, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_today_outlined, color: AppColors.primary),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleJobTap(ProviderJob job) async {
    final bool? didComplete = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (context) => ActiveJobDetailsScreen(job: job)),
    );

    if (didComplete == true && mounted) {
      setState(() {
        _jobs = _jobs
            .map((ProviderJob existing) => existing.id == job.id
                ? existing.copyWith(
                    status: JobStatus.completed,
                    completedAt: DateTime.now(),
                    requiresRating: true,
                  )
                : existing)
            .toList();
      });
    }
  }

  Future<void> _handleRequestAction(ProviderJob job, {required bool accepted}) async {
    await HomigoHaptics.selectionChanged();
    final String message = accepted
        ? 'Accepted ${job.serviceName}.'
        : 'Declined ${job.serviceName}.';
    _showSnack(message);
    if (accepted) {
      // TODO: integrate backend accept flow.
      setState(() {
        _jobs = _jobs
            .map((ProviderJob existing) => existing.id == job.id
                ? existing.copyWith(status: JobStatus.confirmed)
                : existing)
            .toList();
      });
    } else {
      setState(() {
        _jobs = _jobs.where((ProviderJob existing) => existing.id != job.id).toList();
      });
    }
  }

  void _handleIncomingJob(ProviderJob job) {
    if (!mounted) return;
    final bool alreadyExists = _jobs.any((ProviderJob existing) => existing.id == job.id);
    if (alreadyExists) {
      return;
    }

    setState(() {
      _jobs = <ProviderJob>[job, ..._jobs];
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      IncomingTransmissionAlert.show(
        context,
        jobTitle: job.serviceName,
        customerName: job.customerName,
        distance: 'Nearby',
        payout: job.formattedPrice,
        timeLimit: const Duration(seconds: 20),
      ).then((accepted) {
        if (accepted == true) {
          _handleRequestAction(job, accepted: true);
        }
      });
    });
  }

  void _showSnack(String message) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  List<double> get _earningsForLastSevenDays {
    final now = DateTime.now();
    final List<double> buckets = List<double>.filled(7, 0);
    for (final ProviderJob job in _jobs.where(_shouldCountRevenue)) {
      final DateTime date = _effectiveRevenueDate(job);
      final DateTime dayOnly = DateTime(date.year, date.month, date.day);
      final int difference = now.difference(dayOnly).inDays;
      if (difference >= 0 && difference < 7) {
        buckets[6 - difference] += job.price;
      }
    }
    return buckets;
  }

  double get _weekOverWeekGrowth {
    final now = DateTime.now();
    double currentWeek = 0;
    double previousWeek = 0;
    for (final ProviderJob job in _jobs.where(_shouldCountRevenue)) {
      final DateTime date = _effectiveRevenueDate(job);
      final int diff = now.difference(DateTime(date.year, date.month, date.day)).inDays;
      if (diff >= 0 && diff < 7) {
        currentWeek += job.price;
      } else if (diff >= 7 && diff < 14) {
        previousWeek += job.price;
      }
    }
    if (previousWeek == 0) {
      return currentWeek == 0 ? 0 : 100;
    }
    return ((currentWeek - previousWeek) / previousWeek) * 100;
  }

  int get _completedJobsToday {
    final now = DateTime.now();
    return _jobs
        .where((ProviderJob job) => job.status == JobStatus.completed)
        .where((ProviderJob job) => _isSameDay(_effectiveRevenueDate(job), now))
        .length;
  }

  bool _shouldCountRevenue(ProviderJob job) {
    return job.status == JobStatus.completed || job.status == JobStatus.confirmed;
  }

  DateTime _effectiveRevenueDate(ProviderJob job) {
    return job.completedAt ?? job.scheduledDate;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      final double inLakhs = amount / 100000;
      return '₹${inLakhs.toStringAsFixed(inLakhs >= 10 ? 0 : 1)}L';
    }
    if (amount >= 1000) {
      final double inThousands = amount / 1000;
      return '₹${inThousands.toStringAsFixed(inThousands >= 10 ? 0 : 1)}K';
    }
    return '₹${amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2)}';
  }
}

class _StatItem {
  const _StatItem(this.title, this.value, this.icon, this.accent);
  final String title;
  final String value;
  final IconData icon;
  final Color accent;
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.job,
    required this.onTap,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimaryAction,
    required this.onSecondaryAction,
    this.highlight = false,
  });

  final ProviderJob job;
  final VoidCallback onTap;
  final VoidCallback onPrimaryAction;
  final VoidCallback onSecondaryAction;
  final String primaryLabel;
  final String secondaryLabel;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final Color accent = highlight ? AppColors.warning : AppColors.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accent.withValues(alpha: 0.22)),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 12),
            ),
          ],
          color: Colors.white,
        ),
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(job.serviceIconData, color: accent),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.serviceName, style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w700)),
                      SizedBox(height: AppSpacing.xs),
                      Text('${job.formattedDate} • ${job.timeSlot}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(job.formattedPrice, style: AppTextStyles.labelMedium.copyWith(color: accent, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.place_outlined, size: 16, color: AppColors.textSecondary),
                SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(job.address, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Divider(color: AppColors.border.withValues(alpha: 0.25)),
            SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: highlight ? AppColors.warning.withValues(alpha: 0.2) : AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    highlight ? 'Incoming request' : job.statusText,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: highlight ? AppColors.warning : AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                OutlinedButton(
                  onPressed: onSecondaryAction,
                  child: Text(secondaryLabel),
                ),
                SizedBox(width: AppSpacing.sm),
                FilledButton(
                  onPressed: onPrimaryAction,
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
                  child: Text(primaryLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                SizedBox(height: AppSpacing.xs),
                Text(value, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
