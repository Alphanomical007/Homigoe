import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

import '../../domain/models/shift_slot.dart';
import '../../domain/models/shift_booking.dart';
import '../providers/shift_providers.dart';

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

  static const Map<String, String> _fullWeekDayNames = <String, String>{
    'Mon': 'Monday',
    'Tue': 'Tuesday',
    'Wed': 'Wednesday',
    'Thu': 'Thursday',
    'Fri': 'Friday',
    'Sat': 'Saturday',
    'Sun': 'Sunday',
  };

  // Identify today's index (0=Mon, 6=Sun) based on current date
  int get _todayIndex => DateTime.now().weekday - 1;

  // Job Queue State
  int _selectedMainTab = 0; // 0=Shifts, 1=Jobs
  int _selectedJobsSubTab = 1; // 0=Requests, 1=Active, 2=Upcoming, 3=History
  final TextEditingController _jobsSearchController = TextEditingController();
  String _jobsSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = _todayIndex;
  }

  double _queueListBottomPadding(BuildContext context) {
    // Lift list content above the floating activity pill and glass bottom bar.
    // ProviderActivityPill is ~200px tall, and the GlassBottomBar visually consumes
    // ~70px height + 16px margin + safe-area.
    final bottomSafe = MediaQuery.of(context).padding.bottom;
    return bottomSafe + 70 + 16 + DesignTokens.spacing12 + 200 + 24;
  }

  double _contentInset(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1200) return 36;
    if (width >= 900) return 24;
    return 16;
  }

  Future<void> _toggleAvailability(
    ProviderProfile profile,
    String day,
    bool newValue,
  ) async {
    final Map<String, bool> newAvailability = Map.from(profile.availability);

    // Support both seeded key styles (Mon/Tue/...) and (Monday/Tuesday/...).
    final String full = _fullWeekDayNames[day] ?? day;
    newAvailability[day] = newValue;
    newAvailability[full] = newValue;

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
  void dispose() {
    _jobsSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(providerProfileStreamProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    final String selectedDate = _dateForIndex(_selectedDayIndex);
    final slotsAsync = ref.watch(shiftSlotsForDateProvider(selectedDate));
    final bookingsAsync = ref.watch(shiftBookingsForDateProvider(selectedDate));

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('My Shifts'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          _buildDaySelector(colorScheme),
          Padding(
            padding: EdgeInsets.fromLTRB(_contentInset(context), 6, _contentInset(context), 0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Expanded(
                          child: _topTab(
                            context,
                            label: 'Shifts',
                            selected: _selectedMainTab == 0,
                            onTap: () => setState(() => _selectedMainTab = 0),
                          ),
                        ),
                        Expanded(
                          child: _topTab(
                            context,
                            label: 'Jobs',
                            selected: _selectedMainTab == 1,
                            onTap: () => setState(() => _selectedMainTab = 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _selectedMainTab == 0
                ? _buildShiftSlots(
                    context: context,
                    selectedDate: selectedDate,
                    profileAsync: profileAsync,
                    slotsAsync: slotsAsync,
                    bookingsAsync: bookingsAsync,
                  )
                : _buildJobsSection(context),
          ),
        ],
      ),
    );
  }

  Widget _buildJobsSection(BuildContext context) {
    final activeJobs = ref.watch(activeJobsProvider);
    final upcomingJobs = ref.watch(upcomingJobsProvider);
    final historyJobs = ref.watch(completedJobsProvider);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(_contentInset(context), 0, _contentInset(context), 10),
          child: TextField(
            controller: _jobsSearchController,
            onChanged: (value) {
              setState(() => _jobsSearchQuery = value);
            },
            decoration: InputDecoration(
              hintText: 'Search jobs by customer, service, or ID',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _jobsSearchQuery.trim().isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _jobsSearchController.clear();
                        setState(() => _jobsSearchQuery = '');
                      },
                    ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(_contentInset(context), 0, _contentInset(context), 12),
          child: _buildJobsSubTabBar(context),
        ),
        Expanded(
          child: _buildJobQueueList(activeJobs, upcomingJobs, historyJobs),
        ),
      ],
    );
  }

  Widget _buildJobsSubTabBar(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            SizedBox(
              width: 112,
              child: _topTab(
                context,
                label: 'Requests',
                selected: _selectedJobsSubTab == 0,
                onTap: () => setState(() => _selectedJobsSubTab = 0),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 112,
              child: _topTab(
                context,
                label: 'Active',
                selected: _selectedJobsSubTab == 1,
                onTap: () => setState(() => _selectedJobsSubTab = 1),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 112,
              child: _topTab(
                context,
                label: 'Upcoming',
                selected: _selectedJobsSubTab == 2,
                onTap: () => setState(() => _selectedJobsSubTab = 2),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 112,
              child: _topTab(
                context,
                label: 'History',
                selected: _selectedJobsSubTab == 3,
                onTap: () => setState(() => _selectedJobsSubTab = 3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topTab(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1), width: 1)
              : Border.all(color: Colors.transparent),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: selected
                ? theme.colorScheme.onSurface
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildShiftSlots({
    required BuildContext context,
    required String selectedDate,
    required AsyncValue<ProviderProfile?> profileAsync,
    required AsyncValue<List<ShiftSlot>> slotsAsync,
    required AsyncValue<List<ShiftBooking>> bookingsAsync,
  }) {
    final theme = Theme.of(context);
    final userId = ref.watch(currentProviderIdProvider);

    final bottomPad = _queueListBottomPadding(context);
    final bookings = bookingsAsync.valueOrNull ?? const <ShiftBooking>[];
    final Set<String> bookedSlotIds =
      bookings.map((b) => b.slotId).where((s) => s.isNotEmpty).toSet();

    return ListView(
      padding: EdgeInsets.fromLTRB(_contentInset(context), 0, _contentInset(context), bottomPad),
      children: [
        profileAsync.when(
          data: (profile) {
            if (profile == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildShiftAvailabilityCard(profile, theme),
            );
          },
          loading: () => const SizedBox(height: 2, child: LinearProgressIndicator()),
          error: (_, __) => const SizedBox.shrink(),
        ),
        slotsAsync.when(
          data: (slots) {
            if (slots.isEmpty) {
              return const EmptyStateCard(
                title: 'No shifts available',
                message: 'No shifts are available right now.',
                icon: Icons.calendar_month_rounded,
              );
            }

            final Map<String, List<ShiftSlot>> grouped = <String, List<ShiftSlot>>{};
            for (final slot in slots) {
              grouped.putIfAbsent(slot.category, () => <ShiftSlot>[]).add(slot);
            }

            final categories = grouped.keys.toList(growable: false);

            return Column(
              children: [
                for (final cat in categories) ...[
                  _sectionHeader(context, cat),
                  const SizedBox(height: 10),
                  ...grouped[cat]!.map((slot) {
                    final bool booked = bookedSlotIds.contains(slot.id);
                    final bool disabled = slot.isFull && !booked;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _shiftRow(
                        context: context,
                        slot: slot,
                        booked: booked,
                        disabled: disabled,
                        onChanged: disabled || userId.isEmpty
                            ? null
                            : (value) async {
                                try {
                                  await ref.read(providerShiftServiceProvider).toggleBooking(
                                        providerId: userId,
                                        slot: slot,
                                        shouldBook: value == true,
                                      );
                                } catch (e) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('$e')),
                                  );
                                }
                              },
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.only(top: 32),
            child: EmptyStateCard(
              title: 'Unable to load shifts',
              message: '$e',
              icon: Icons.error_outline_rounded,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _shiftRow({
    required BuildContext context,
    required ShiftSlot slot,
    required bool booked,
    required bool disabled,
    required ValueChanged<bool?>? onChanged,
  }) {
    final theme = Theme.of(context);
    final time = _formatMinutesRange(slot.startMinutes, slot.endMinutes);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: disabled
              ? theme.colorScheme.outlineVariant.withValues(alpha: 0.25)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (slot.demand != null && slot.demand!.isNotEmpty)
                      _badge(
                        context,
                        label: slot.demand!.toUpperCase(),
                        tone: theme.colorScheme.primaryContainer,
                        text: theme.colorScheme.onPrimaryContainer,
                      ),
                    if (slot.isPeak)
                      _badge(
                        context,
                        label: 'PEAK',
                        tone: theme.colorScheme.tertiaryContainer,
                        text: theme.colorScheme.onTertiaryContainer,
                      ),
                    if (slot.capacity > 0)
                      _badge(
                        context,
                        label: '${slot.bookedCount}/${slot.capacity}',
                        tone: theme.colorScheme.surfaceContainerHighest,
                        text: theme.colorScheme.onSurfaceVariant,
                      ),
                    if (disabled)
                      _badge(
                        context,
                        label: 'FULL',
                        tone: theme.colorScheme.errorContainer,
                        text: theme.colorScheme.onErrorContainer,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Checkbox(
            value: booked,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _badge(
    BuildContext context, {
    required String label,
    required Color tone,
    required Color text,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tone,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w900,
          color: text,
        ),
      ),
    );
  }

  String _dateForIndex(int index) {
    final today = DateTime.now();
    final delta = index - _todayIndex;
    final date = DateTime(today.year, today.month, today.day).add(Duration(days: delta));
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String _formatMinutesRange(int startMinutes, int endMinutes) {
    String fmt(int minutes) {
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return DateFormat('h:mm a').format(DateTime(2000, 1, 1, h, m));
    }

    return '${fmt(startMinutes)} – ${fmt(endMinutes)}';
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
    final String full = _fullWeekDayNames[currentDay] ?? currentDay;
    final isAvailable =
        profile.availability[currentDay] ?? profile.availability[full] ?? false;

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

  Widget _buildJobQueueList(
    AsyncValue<List<ProviderJob>> activeJobs,
    AsyncValue<List<ProviderJob>> upcomingJobs,
    AsyncValue<List<ProviderJob>> historyJobs,
  ) {
      if (_selectedJobsSubTab == 0) {
        // Requests
        return ref.watch(jobRequestsStreamProvider).when(
            data: (requests) {
          final filtered = _filterJobs(requests);
          if (filtered.isEmpty) {
                    return _buildEmptyState('No new requests', 'No new job requests right now.');
                }
                final providerId = ref.read(currentProviderIdProvider);
                return ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      _queueListBottomPadding(context),
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (itemContext, index) {
                      final job = filtered[index];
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
      } else if (_selectedJobsSubTab == 1) {
          // Active Jobs
          return activeJobs.when(
            data: (jobs) {
            final filtered = _filterJobs(jobs);
            if (filtered.isEmpty) {
                    return _buildEmptyState('No Active Jobs', 'No active jobs in progress.');
                }
                return ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      _queueListBottomPadding(context),
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (itemContext, index) {
                      final job = filtered[index];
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
      } else if (_selectedJobsSubTab == 2) {
          // Upcoming 
          return upcomingJobs.when(
               data: (jobs) {
              final filtered = _filterJobs(jobs);
              if (filtered.isEmpty) {
                    return _buildEmptyState('No Upcoming Jobs', 'No upcoming scheduled jobs.');
                 }
                 return ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      _queueListBottomPadding(context),
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (itemContext, index) {
                      final job = filtered[index];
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
            final filtered = _filterJobs(jobs);
            if (filtered.isEmpty) {
              return _buildEmptyState('No Job History', 'No completed jobs yet.');
            }
            return ListView.builder(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                _queueListBottomPadding(context),
              ),
              itemCount: filtered.length,
              itemBuilder: (itemContext, index) {
                final job = filtered[index];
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

  List<ProviderJob> _filterJobs(List<ProviderJob> jobs) {
    final query = _jobsSearchQuery.trim().toLowerCase();
    if (query.isEmpty) return jobs;

    return jobs.where((job) {
      return job.customerName.toLowerCase().contains(query) ||
          job.serviceName.toLowerCase().contains(query) ||
          job.id.toLowerCase().contains(query);
    }).toList(growable: false);
  }
  
  void _handleJobTap(BuildContext context, ProviderJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActiveJobDetailsScreen(job: job),
      ),
    );
  }

}
