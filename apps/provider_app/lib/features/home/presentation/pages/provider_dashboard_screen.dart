import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../main.dart' show kDemoMode;
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../../../shared/widgets/buttons/primary_button_v2.dart'
  show SecondaryButton;
import '../../../../shared/widgets/cards/modern_card.dart' as modern;
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../jobs/data/services/job_service.dart' show demoCompletedJobs;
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
  ConsumerState<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState
    extends ConsumerState<ProviderDashboardScreen> {
  final ProviderProfileService _profileService = ProviderProfileService();
  final JobAlertService _jobAlertService = JobAlertService();
  final JobFirestoreService _jobFirestoreService = JobFirestoreService();

  ProviderProfile? _profile;
  bool _isLoading = true;
  List<ProviderJob> _jobs = const <ProviderJob>[];
  StreamSubscription<ProviderJob>? _jobAlertSubscription;
  StreamSubscription<List<ProviderJob>>? _jobsStreamSubscription;
  StreamSubscription<ProviderProfile?>? _profileSubscription;
  bool _usingDemoJobs = false;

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
        .where(
          (ProviderJob job) => _isSameMonth(_effectiveRevenueDate(job), now),
        )
        .fold(0, (double total, ProviderJob job) => total + job.price);
  }

  @override
  void initState() {
    super.initState();
    _jobAlertSubscription = _jobAlertService.jobAlerts.listen(
      _handleIncomingJob,
    );
    _loadData();
  }

  @override
  void dispose() {
    _jobAlertSubscription?.cancel();
    _jobsStreamSubscription?.cancel();
    _profileSubscription?.cancel();
    _jobAlertService.detachContext();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    final String providerUid = ref.read(currentProviderIdProvider);

    if (kDemoMode || providerUid.isEmpty) {
      _applyDemoFallback();
      return;
    }

    try {
      ProviderProfile? profile = await _profileService.getProfileByUserId(providerUid);

      profile ??= await _profileService.getCurrentProfile(
        providerId: providerUid,
        userId: providerUid,
      );

      if (!mounted) return;

      if (profile == null) {
        _applyDemoFallback();
        return;
      }

      _profileSubscription?.cancel();
      _profileSubscription = _profileService
          .watchProfile(providerId: profile.id)
          .listen((ProviderProfile? updated) {
        if (!mounted || updated == null) {
          return;
        }
        setState(() {
          _profile = updated;
        });
      });

      await _jobAlertService.initialize(
        context: context,
        providerId: profile.id,
      );

      debugPrint('🔍 ProviderDashboard: Setting up jobs stream for provider: ${profile.id}');
      await _jobsStreamSubscription?.cancel();
      _jobsStreamSubscription = _jobFirestoreService
          .getProviderJobs(profile.id)
          .listen((List<ProviderJob> jobs) {
        if (!mounted) return;
        debugPrint('✅ ProviderDashboard: Received ${jobs.length} jobs for dashboard');
        setState(() {
          _jobs = List<ProviderJob>.from(jobs)
            ..sort(
              (ProviderJob a, ProviderJob b) =>
                  a.scheduledDate.compareTo(b.scheduledDate),
            );
          _usingDemoJobs = false;
          _isLoading = false;
        });
      }, onError: (error) {
        debugPrint('❌ ProviderDashboard: Error loading jobs: $error');
        if (!mounted) return;
        setState(() => _isLoading = false);
      });

      if (!mounted) return;
      setState(() {
        _profile = profile;
        _usingDemoJobs = false;
        _isLoading = false;
      });

      ref
          .read(providerStatusProvider.notifier)
          .initializeFromProfile(profile.isOnline);
    } catch (_) {
      if (!mounted) return;
      _applyDemoFallback();
    }
  }

  void _handleIncomingJob(ProviderJob job) {
    if (!mounted || _usingDemoJobs) return;
    setState(() {
      final List<ProviderJob> updated = List<ProviderJob>.from(_jobs);
      final int existingIndex =
          updated.indexWhere((ProviderJob element) => element.id == job.id);
      if (existingIndex == -1) {
        updated.add(job);
      } else {
        updated[existingIndex] = job;
      }
      updated.sort(
        (ProviderJob a, ProviderJob b) =>
            a.scheduledDate.compareTo(b.scheduledDate),
      );
      _jobs = updated;
    });
  }

  Future<void> _handleStatusChange(bool nextOnline) async {
    final bool currentOnline = ref.read(providerStatusProvider);
    if (nextOnline == currentOnline) return;

    await HomigoHaptics.toggleChanged(nextOnline);

    final bool success = await ref
        .read(providerStatusProvider.notifier)
        .updateStatus(nextOnline);

    if (!success && mounted) {
      await _showErrorDialog(
        'Unable to update your availability. Please try again.',
      );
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
    return _jobs.where((ProviderJob job) => job.isToday).toList()..sort(
      (ProviderJob a, ProviderJob b) =>
          a.scheduledDate.compareTo(b.scheduledDate),
    );
  }

  List<ProviderJob> get _incomingRequests {
    return _jobs
        .where((ProviderJob job) => job.status == JobStatus.pending)
        .toList()
      ..sort(
        (ProviderJob a, ProviderJob b) => a.createdAt.compareTo(b.createdAt),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bool isOnline = ref.watch(providerStatusProvider);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text('Hi, $_greetingName'),
        actions: <Widget>[
          Padding(
            padding: EdgeInsets.only(right: DesignTokens.spacing12),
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
                SizedBox(width: DesignTokens.spacing12),
                Switch(value: isOnline, onChanged: _handleStatusChange),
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
            SizedBox(height: DesignTokens.spacing16),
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
    final Color statusColor = isOnline
        ? colorScheme.primary
        : colorScheme.outline;
    final IconData statusIcon = isOnline
        ? Icons.wifi_tethering
        : Icons.pause_circle_filled;
    final String supporting = isOnline
        ? 'Stay ready—new requests will appear here instantly.'
        : "Go online when you're ready to receive bookings.";

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: DesignTokens.spacing20),
      child: modern.ModernCard(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.fromLTRB(
          DesignTokens.spacing20,
          DesignTokens.spacing20,
          DesignTokens.spacing20,
          DesignTokens.spacing24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 26),
                ),
                SizedBox(width: DesignTokens.spacing16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        isOnline ? "You're online" : "You're offline",
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: DesignTokens.spacing4),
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
            SizedBox(height: DesignTokens.spacing20),
            Row(
              children: <Widget>[
                Expanded(
                  child: _RevenueMetricCard(
                    label: 'Revenue today',
                    value: _formatCurrency(_todayRevenue),
                    onTap: () {
                      unawaited(HomigoHaptics.selectionChanged());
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
                  ),
                ),
                SizedBox(width: DesignTokens.spacing12),
                Expanded(
                  child: _RevenueMetricCard(
                    label: 'Revenue this month',
                    value: _formatCurrency(_monthRevenue),
                    onTap: () {
                      unawaited(HomigoHaptics.selectionChanged());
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
      padding: EdgeInsets.fromLTRB(
        DesignTokens.spacing20,
        DesignTokens.spacing20,
        DesignTokens.spacing20,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: DesignTokens.spacing12),
          if (jobs.isEmpty)
            modern.ModernCard(
              margin: EdgeInsets.zero,
              padding: EdgeInsets.symmetric(
                horizontal: DesignTokens.spacing16,
                vertical: DesignTokens.spacing20,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary
                          .withValues(alpha: 0.1),
                      borderRadius:
                          BorderRadius.circular(DesignTokens.radiusMd),
                    ),
                    child: Icon(
                      isRequestSection
                          ? Icons.inbox_outlined
                          : Icons.event_busy,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: DesignTokens.spacing16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          emptyLabel,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: DesignTokens.spacing8),
                        Text(
                          isRequestSection
                              ? 'Stay online to receive new booking requests.'
                              : 'Confirmed jobs will appear here once customers schedule your services.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            ...jobs.map(
              (ProviderJob job) => Padding(
                padding: EdgeInsets.only(
                  bottom: DesignTokens.spacing12,
                ),
                child: _JobListTile(
                  job: job,
                  isRequest: isRequestSection,
                  onTap: () => _handleJobTap(job),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleJobTap(ProviderJob job) async {
    final bool? didComplete = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext routeContext) =>
            ActiveJobDetailsScreen(job: job),
      ),
    );

    if (didComplete == true && mounted && _usingDemoJobs) {
      setState(() {
        _jobs = _jobs
            .map(
              (ProviderJob existing) => existing.id == job.id
                  ? existing.copyWith(
                      status: JobStatus.completed,
                      completedAt: DateTime.now(),
                      requiresRating: true,
                    )
                  : existing,
            )
            .toList();
      });
    }
  }

  void _applyDemoFallback() {
    if (!mounted) return;
    _jobsStreamSubscription?.cancel();
    _profileSubscription?.cancel();
    _jobsStreamSubscription = null;
    _profileSubscription = null;
    setState(() {
      _profile = _profile ?? ProviderProfile.demo();
      _jobs = <ProviderJob>[...demoUpcomingJobs, ...demoCompletedJobs]
        ..sort(
          (ProviderJob a, ProviderJob b) =>
              a.scheduledDate.compareTo(b.scheduledDate),
        );
      _usingDemoJobs = true;
      _isLoading = false;
    });
  }

  Widget _buildFooterActions(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DesignTokens.spacing20,
        DesignTokens.spacing24,
        DesignTokens.spacing20,
        DesignTokens.spacing24,
      ),
      child: SecondaryButton(
        label: 'Open Jobs Board',
        onPressed: () {
          unawaited(HomigoHaptics.selectionChanged());
          ProviderShellController.tabIndex.value = 1;
        },
      ),
    );
  }

  bool _shouldCountRevenue(ProviderJob job) {
    return job.status == JobStatus.completed ||
        job.status == JobStatus.confirmed;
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
    final List<Widget> chips = _buildMatchChips(theme, job);

    return modern.ModernCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        onTap: () {
          unawaited(HomigoHaptics.selectionChanged());
          onTap();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.spacing16,
            vertical: DesignTokens.spacing16,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _JobGlyph(icon: job.serviceIconData),
              SizedBox(width: DesignTokens.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      job.serviceName,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: DesignTokens.spacing8),
                    Text(
                      subtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (chips.isNotEmpty) ...<Widget>[
                      SizedBox(height: DesignTokens.spacing8),
                      Wrap(
                        spacing: DesignTokens.spacing8,
                        runSpacing: DesignTokens.spacing8,
                        children: chips,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: DesignTokens.spacing12),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    trailing,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: DesignTokens.spacing8),
                  Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.outline,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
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

    final Iterable<String> additionalKeys =
        (job.providerServiceKeys ?? const <String>[])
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
          backgroundColor: colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.35,
          ),
          borderColor: colorScheme.outline.withValues(alpha: 0.35),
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
        .map(
          (String segment) => segment[0].toUpperCase() + segment.substring(1),
        )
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
    final Color resolvedBackgroundColor =
        backgroundColor ?? color.withValues(alpha: 0.12);
    final Color resolvedBorderColor =
        borderColor ?? color.withValues(alpha: 0.2);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing12,
        vertical: DesignTokens.spacing4,
      ),
      decoration: BoxDecoration(
        color: resolvedBackgroundColor,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        border: Border.all(color: resolvedBorderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: resolvedTextColor),
          SizedBox(width: DesignTokens.spacing4),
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
      width: DesignTokens.spacing48,
      height: DesignTokens.spacing48,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: tint.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: tint, size: 24),
    );
  }
}

class _RevenueMetricCard extends StatelessWidget {
  const _RevenueMetricCard({
    required this.label,
    required this.value,
    this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return modern.ModernCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing16,
        vertical: DesignTokens.spacing20,
      ),
      onTap: onTap,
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
          SizedBox(height: DesignTokens.spacing12),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
