import 'dart:async';

import 'package:flutter/cupertino.dart';

import '../../../../shared/theme/theme.dart'
    show HomigoFrostedSurface, HomigoHaptics;
import '../../../jobs/presentation/pages/active_job_details_screen.dart';
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../shell/presentation/controllers/provider_shell_controller.dart';
import '../../data/services/job_alert_service.dart';
import '../../domain/models/provider_job.dart';

/// Provider dashboard designed around a focused, Cupertino-first workflow.
class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() => _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  final ProviderProfileService _profileService = ProviderProfileService();
  final JobAlertService _jobAlertService = JobAlertService();
  final JobFirestoreService _jobFirestoreService = JobFirestoreService();

  ProviderProfile? _profile;
  bool _isOnline = true;
  bool _isLoading = true;
  List<ProviderJob> _jobs = const <ProviderJob>[];
  StreamSubscription<ProviderJob>? _jobAlertSubscription;
  StreamSubscription<List<ProviderJob>>? _jobsStreamSubscription;

  String get _statusValue => _isOnline ? 'online' : 'offline';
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
        _isOnline = profile?.isOnline ?? _isOnline;
        _isLoading = false;
      });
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

  Future<void> _handleStatusChange(String? value) async {
    if (value == null) return;
    final bool nextOnline = value == 'online';
    if (nextOnline == _isOnline) return;

    await HomigoHaptics.toggleChanged(nextOnline);
    if (mounted) {
      setState(() => _isOnline = nextOnline);
    }

    final bool success = await _profileService.updateOnlineStatus(nextOnline);
    if (!success && mounted) {
      setState(() => _isOnline = !nextOnline);
      await _showErrorDialog('Unable to update your availability. Please try again.');
    }
  }

  Future<void> _showErrorDialog(String message) {
    return showCupertinoDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text('Status not changed'),
          content: Text(message),
          actions: <Widget>[
            CupertinoDialogAction(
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
    if (_isLoading) {
      return const CupertinoPageScaffold(
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: <Widget>[
          _buildNavigationBar(context),
          CupertinoSliverRefreshControl(onRefresh: _loadData),
          SliverToBoxAdapter(child: _buildStatusBanner(context)),
          SliverToBoxAdapter(
            child: _buildJobsSection(
              "Today's Jobs",
              _todayJobs,
              emptyLabel: 'No jobs scheduled today.',
            ),
          ),
          SliverToBoxAdapter(
            child: _buildJobsSection(
              'Incoming Requests',
              _incomingRequests,
              emptyLabel: 'No new requests right now.',
              isRequestSection: true,
            ),
          ),
          SliverSafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 24),
            sliver: SliverToBoxAdapter(
              child: _buildFooterActions(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationBar(BuildContext context) {
    final String name = _greetingName;
    return CupertinoSliverNavigationBar(
      largeTitle: Text('Hi, $name'),
      border: const Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.4)),
    );
  }

  Widget _buildStatusBanner(BuildContext context) {
    final CupertinoTextThemeData textTheme = CupertinoTheme.of(context).textTheme;
    final bool isOnline = _isOnline;
    final String headline = isOnline ? "You're online" : "You're offline";
    final String supporting = isOnline
        ? 'Stay ready—new requests will appear here instantly.'
        : "Go online when you're ready to receive bookings.";
    final Color statusColor = CupertinoDynamicColor.resolve(
      isOnline ? CupertinoColors.activeGreen : CupertinoColors.systemGrey,
      context,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: HomigoFrostedSurface(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isOnline ? CupertinoIcons.dot_radiowaves_right : CupertinoIcons.pause_solid,
                    color: statusColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(headline, style: textTheme.textStyle.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(
                        supporting,
                        style: textTheme.textStyle.copyWith(color: CupertinoColors.secondaryLabel),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double maxWidth = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : MediaQuery.sizeOf(context).width - 40; // account for padding

                return Align(
                  alignment: Alignment.center,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth, minWidth: 0),
                    child: CupertinoSlidingSegmentedControl<String>(
                      groupValue: _statusValue,
                      backgroundColor: CupertinoDynamicColor.resolve(CupertinoColors.systemFill, context),
                      thumbColor: statusColor,
                      children: const <String, Widget>{
                        'offline': Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Text('Go Offline'),
                        ),
                        'online': Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Text('Go Online'),
                        ),
                      },
                      onValueChanged: _handleStatusChange,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: _RevenueMetricCard(
                    label: 'Revenue today',
                    value: _formatCurrency(_todayRevenue),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _RevenueMetricCard(
                    label: 'Revenue this month',
                    value: _formatCurrency(_monthRevenue),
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
    String title,
    List<ProviderJob> jobs, {
    required String emptyLabel,
    bool isRequestSection = false,
  }) {
    final List<Widget> tiles = jobs.isEmpty
        ? <Widget>[
            CupertinoListTile.notched(
              leading: const Icon(CupertinoIcons.calendar_badge_minus, color: CupertinoColors.systemGrey),
              title: Text(emptyLabel),
            ),
          ]
        : jobs
            .map(
              (ProviderJob job) => _JobListTile(
                job: job,
                isRequest: isRequestSection,
                onTap: () => _handleJobTap(job),
              ),
            )
            .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: CupertinoListSection.insetGrouped(
        header: Text(title),
        children: tiles,
      ),
    );
  }

  Future<void> _handleJobTap(ProviderJob job) async {
    final bool? didComplete = await Navigator.of(context).push<bool>(
      CupertinoPageRoute<bool>(
        builder: (BuildContext context) => ActiveJobDetailsScreen(job: job),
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CupertinoButton(
            padding: const EdgeInsets.symmetric(vertical: 14),
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.activeBlue.withValues(alpha: 0.12),
              context,
            ),
            borderRadius: BorderRadius.circular(14),
            onPressed: () async {
              await HomigoHaptics.selectionChanged();
              ProviderShellController.tabIndex.value = 1;
            },
            child: const Text('Open Jobs Board'),
          ),
        ],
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
    final CupertinoTextThemeData textTheme = CupertinoTheme.of(context).textTheme;
    final String subtitle = isRequest
        ? '${job.serviceName} • ${job.formattedDate}'
        : '${job.timeSlot} • ${job.customerName}';
    final String trailing = job.formattedPrice;

    return CupertinoListTile(
      leading: _JobGlyph(icon: job.serviceIconData),
      title: Text(job.serviceName),
      subtitle: Text(
        subtitle,
        style: textTheme.textStyle.copyWith(color: CupertinoColors.secondaryLabel, fontSize: 15),
      ),
  additionalInfo: Text(trailing, style: textTheme.textStyle.copyWith(fontWeight: FontWeight.w600)),
      trailing: const Icon(CupertinoIcons.chevron_forward, color: CupertinoColors.systemGrey2, size: 16),
      onTap: () async {
        await HomigoHaptics.selectionChanged();
        onTap();
      },
    );
  }
}

class _JobGlyph extends StatelessWidget {
  const _JobGlyph({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final Color tint = CupertinoDynamicColor.resolve(CupertinoColors.activeBlue, context);
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: tint, size: 18),
    );
  }
}

class _RevenueMetricCard extends StatelessWidget {
  const _RevenueMetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final CupertinoTextThemeData textTheme = CupertinoTheme.of(context).textTheme;
    final TextStyle labelStyle = textTheme.tabLabelTextStyle.copyWith(
      color: CupertinoColors.secondaryLabel,
      fontWeight: FontWeight.w500,
    );
    final TextStyle valueStyle = textTheme.navTitleTextStyle.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(CupertinoColors.systemFill, context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: labelStyle),
          const SizedBox(height: 6),
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}
