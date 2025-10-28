import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart'
    show HomigoFrostedSurface, HomigoHaptics;
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../jobs/presentation/pages/active_job_details_screen.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../shell/presentation/controllers/provider_shell_controller.dart';
import '../../data/services/job_alert_service.dart';
import '../../domain/models/provider_job.dart';
import '../providers/provider_status_provider.dart';
import 'earnings_detail_screen.dart';

/// Material-focused provider dashboard with job insights and quick actions.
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

      if (profile != null) {
        ref.read(providerStatusProvider.notifier).initializeFromProfile(profile.isOnline);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _handleIncomingJob(ProviderJob job) {
    if (!mounted) return;
    setState(() {
      _jobs = <ProviderJob>[job, ..._jobs];
    });
  }

  Future<void> _handleStatusChange(bool nextOnline) async {
    final bool currentOnline = ref.read(providerStatusProvider);
    if (nextOnline == currentOnline) return;

    await HomigoHaptics.toggleChanged(nextOnline);

    final bool success = await ref.read(providerStatusProvider.notifier).updateStatus(nextOnline);

    if (!success && mounted) {
      await _showErrorDialog('Unable to update your availability. Please try again.');
    }
  }

  Future<void> _showErrorDialog(String message) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Status not changed'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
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
    final bool isOnline = ref.watch(providerStatusProvider);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, $_greetingName'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  isOnline ? 'Online' : 'Offline',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isOnline
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: isOnline,
                  onChanged: _handleStatusChange,
                ),
              ],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: <Widget>[
            const SizedBox(height: 16),
            _buildStatusBanner(context, isOnline),
            _buildJobsSection(
              context,
              "Today's Jobs",
              _todayJobs,
              emptyLabel: 'No jobs scheduled today.',
            ),
            _buildJobsSection(
              context,
              'Incoming Requests',
              _incomingRequests,
              emptyLabel: 'No new requests right now.',
              isRequestSection: true,
            ),
            _buildFooterActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner(BuildContext context, bool isOnline) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final Color statusColor = isOnline ? colorScheme.primary : colorScheme.outline;
    final IconData statusIcon = isOnline ? Icons.wifi_tethering : Icons.pause_circle_filled;
    final String supporting = isOnline
        ? 'Stay ready—new requests will appear here instantly.'
        : "Go online when you're ready to receive bookings.";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: HomigoFrostedSurface(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.12),
                        blurRadius: 14,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        isOnline ? "You're online" : "You're offline",
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        supporting,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HomigoHaptics.selectionChanged();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext routeContext) =>
                              EarningsDetailScreen(
                                jobs: _jobs,
                                totalRevenue: _monthRevenue,
                              ),
                        ),
                      );
                    },
                    child: _RevenueMetricCard(
                      label: 'Revenue today',
                      value: _formatCurrency(_todayRevenue),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HomigoHaptics.selectionChanged();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext routeContext) =>
                              EarningsDetailScreen(
                                jobs: _jobs,
                                totalRevenue: _monthRevenue,
                              ),
                        ),
                      );
                    },
                    child: _RevenueMetricCard(
                      label: 'Revenue this month',
                      value: _formatCurrency(_monthRevenue),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobsSection(
    BuildContext context,
    String title,
    List<ProviderJob> jobs, {
    required String emptyLabel,
    bool isRequestSection = false,
  }) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (jobs.isEmpty)
            Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                leading: Icon(
                  isRequestSection ? Icons.inbox_outlined : Icons.event_busy,
                  color: theme.colorScheme.outline,
                ),
                title: Text(emptyLabel),
              ),
            )
          else
            ...jobs
                .map(
                  (ProviderJob job) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _JobListTile(
                      job: job,
                      isRequest: isRequestSection,
                      onTap: () => _handleJobTap(job),
                    ),
                  ),
                )
                ,
        ],
      ),
    );
  }

  Future<void> _handleJobTap(ProviderJob job) async {
    final bool? didComplete = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext routeContext) => ActiveJobDetailsScreen(job: job),
      ),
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

  Widget _buildFooterActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: FilledButton.tonal(
        onPressed: () async {
          await HomigoHaptics.selectionChanged();
          ProviderShellController.tabIndex.value = 1;
        },
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Text('Open Jobs Board'),
      ),
    );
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

class _JobListTile extends StatelessWidget {
  const _JobListTile({
    required this.job,
    required this.isRequest,
    required this.onTap,
  });

  final ProviderJob job;
  final bool isRequest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final String subtitle = isRequest
        ? '${job.serviceName} • ${job.formattedDate}'
        : '${job.timeSlot} • ${job.customerName}';
    final String trailing = job.formattedPrice;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: _JobGlyph(icon: job.serviceIconData),
        title: Text(
          job.serviceName,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_buildMatchChips(theme, job).isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _buildMatchChips(theme, job),
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              trailing,
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Icon(Icons.chevron_right, color: theme.colorScheme.outline, size: 20),
          ],
        ),
        onTap: () async {
          await HomigoHaptics.selectionChanged();
          onTap();
        },
      ),
    );
  }

  List<Widget> _buildMatchChips(ThemeData theme, ProviderJob job) {
    final ColorScheme colorScheme = theme.colorScheme;
    final List<Widget> chips = <Widget>[];

    final String? strategy = job.providerMatchStrategy;
    final String? strategyLabel = _strategyLabel(strategy);
    if (strategyLabel != null && strategy != null) {
      chips.add(
        _buildChip(
          theme,
          icon: _strategyIcon(strategy),
          label: strategyLabel,
          color: _strategyColor(strategy, colorScheme),
        ),
      );
    }

    final String? matchedServiceKey = job.providerMatchedServiceKey;
    if (matchedServiceKey != null && matchedServiceKey.isNotEmpty) {
      chips.add(
        _buildChip(
          theme,
          icon: Icons.verified,
          label: 'Match • ${_formatServiceKey(matchedServiceKey)}',
          color: colorScheme.secondary,
        ),
      );
    }

    final Iterable<String> additionalKeys = (job.providerServiceKeys ?? const <String>[])
        .where((String key) => key.isNotEmpty)
        .where((String key) => key != matchedServiceKey)
        .take(4);

    for (final String key in additionalKeys) {
      chips.add(
        _buildChip(
          theme,
          icon: Icons.label_outline,
          label: _formatServiceKey(key),
          color: colorScheme.outline,
          textColor: colorScheme.onSurfaceVariant,
          backgroundColor: colorScheme.surfaceContainerHighest.withOpacity(0.35),
          borderColor: colorScheme.outline.withOpacity(0.35),
        ),
      );
    }

    return chips;
  }

  String? _strategyLabel(String? strategy) {
    if (strategy == null || strategy.isEmpty) {
      return null;
    }
    switch (strategy) {
      case 'preferred':
        return 'Preferred match';
      case 'auto':
        return 'Auto match';
      default:
        return _titleCase(strategy);
    }
  }

  IconData _strategyIcon(String strategy) {
    switch (strategy) {
      case 'preferred':
        return Icons.favorite;
      case 'auto':
        return Icons.auto_awesome;
      default:
        return Icons.bolt;
    }
  }

  Color _strategyColor(String strategy, ColorScheme colorScheme) {
    switch (strategy) {
      case 'preferred':
        return Colors.pinkAccent;
      case 'auto':
        return colorScheme.primary;
      default:
        return colorScheme.tertiary;
    }
  }

  String _formatServiceKey(String raw) {
    return raw
        .split(RegExp(r'[-_\s]+'))
        .where((String segment) => segment.isNotEmpty)
        .map((String segment) => segment[0].toUpperCase() + segment.substring(1))
        .join(' ');
  }

  String _titleCase(String value) {
    final String lower = value.toLowerCase();
    if (lower.isEmpty) {
      return value;
    }
    return lower[0].toUpperCase() + lower.substring(1);
  }

  Widget _buildChip(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required Color color,
    Color? textColor,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    final TextStyle? baseStyle = theme.textTheme.labelSmall;
    final Color resolvedTextColor = textColor ?? color;
    final Color resolvedBackgroundColor = backgroundColor ?? color.withOpacity(0.12);
    final Color resolvedBorderColor = borderColor ?? color.withOpacity(0.2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: resolvedBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: resolvedBorderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: resolvedTextColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: baseStyle?.copyWith(
              color: resolvedTextColor,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _JobGlyph extends StatelessWidget {
  const _JobGlyph({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final Color tint = Theme.of(context).colorScheme.primary;
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: tint.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: tint, size: 22),
    );
  }
}

class _RevenueMetricCard extends StatelessWidget {
  const _RevenueMetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.35),
          width: 0.8,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
