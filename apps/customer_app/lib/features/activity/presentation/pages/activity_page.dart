import 'package:flutter/material.dart';

import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
import 'package:customer_app/shared/widgets/cards/modern_card.dart';
import 'package:customer_app/shared/widgets/states/empty_state_card.dart';
import 'package:customer_app/shared/theme/theme.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: <Widget>[
            SliverAppBar(
              floating: true,
              pinned: true,
              expandedHeight: 120,
              title: const Text('Your activity'),
              backgroundColor: colors.surface,
              surfaceTintColor: Colors.transparent,
            ),
            _ActivitySection(
              title: 'Today',
              activities: _todayActivities,
              emptyMessage: 'No activity yet today. New updates will appear here.',
            ),
            _ActivitySection(
              title: 'Upcoming',
              activities: _upcomingActivities,
              emptyMessage: 'Once you schedule more services, we’ll keep them here for you.',
            ),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivitySection extends StatelessWidget {
  const _ActivitySection({
    required this.title,
    required this.activities,
    required this.emptyMessage,
  });

  final String title;
  final List<BookingActivity> activities;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: <Widget>[
                      Text(title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if (activities.isNotEmpty)
                        GhostButton(
                          text: 'Filter',
                          icon: const Icon(Icons.filter_list_rounded),
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Filtering for $title is not available in this build.')),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (activities.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: EmptyStateCard(
                      icon: title == 'Today' 
                        ? Icons.event_available_outlined 
                        : Icons.calendar_month_outlined,
                      title: title == 'Today' ? 'No activity today' : 'No upcoming bookings',
                      message: emptyMessage,
                    ),
                  )
                else
                  ...activities.map((BookingActivity activity) => _ActivityListTile(activity: activity)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityListTile extends StatelessWidget {
  const _ActivityListTile({required this.activity});

  final BookingActivity activity;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: activity.statusColor.withValues(alpha: 0.15),
        child: Icon(activity.icon, color: activity.statusColor),
      ),
      title: Text(activity.title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(activity.subtitle),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.iconTheme.color?.withValues(alpha: 0.6),
      ),
      onTap: () async {
        await HomigoeHaptics.selectionChanged();
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ActivityDetailPage(activity: activity),
          ),
        );
      },
    );
  }
}

class ActivityDetailPage extends StatelessWidget {
  const ActivityDetailPage({super.key, required this.activity});

  final BookingActivity activity;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(activity.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            ListTile(
              leading: CircleAvatar(
                backgroundColor: activity.statusColor.withValues(alpha: 0.12),
                child: Icon(activity.icon, color: activity.statusColor),
              ),
              title: Text(activity.title, style: textTheme.titleMedium),
              subtitle: Text(activity.subtitle),
            ),
            const SizedBox(height: 16),
            ModernCard(
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.flag_circle_outlined),
                    title: const Text('Status'),
                    subtitle: Text(activity.statusLabel),
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule_outlined),
                    title: const Text('Scheduled time'),
                    subtitle: Text(activity.timeLabel),
                  ),
                  if (activity.address != null)
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: const Text('Address'),
                      subtitle: Text(activity.address!),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: activity.primaryActionLabel,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${activity.primaryActionLabel} is not available right now.')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookingActivity {
  const BookingActivity({
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.timeLabel,
    required this.primaryActionLabel,
    required this.icon,
    required this.statusColor,
    this.address,
  });

  final String title;
  final String subtitle;
  final String statusLabel;
  final String timeLabel;
  final String primaryActionLabel;
  final IconData icon;
  final Color statusColor;
  final String? address;
}

const List<BookingActivity> _todayActivities = <BookingActivity>[
  BookingActivity(
    title: 'Premium Home Cleaning',
    subtitle: 'Confirmed · 10:00 AM',
    statusLabel: 'Confirmed',
    timeLabel: 'Today · 10:00 AM',
    primaryActionLabel: 'Track professional',
    icon: Icons.cleaning_services_outlined,
    statusColor: Colors.green,
    address: '221B Baker Street',
  ),
  BookingActivity(
    title: 'Expert Plumbing',
    subtitle: 'In transit · 2:30 PM',
    statusLabel: 'In transit',
    timeLabel: 'Today · 2:30 PM',
    primaryActionLabel: 'Message professional',
    icon: Icons.plumbing,
    statusColor: Colors.blue,
    address: 'Apartment 12C • Riverside',
  ),
];

const List<BookingActivity> _upcomingActivities = <BookingActivity>[
  BookingActivity(
    title: 'AC Service & Repair',
    subtitle: 'Scheduled · Tomorrow',
    statusLabel: 'Scheduled',
    timeLabel: 'Tomorrow · 9:00 AM',
    primaryActionLabel: 'Reschedule',
    icon: Icons.ac_unit,
    statusColor: Colors.orange,
  ),
  BookingActivity(
    title: 'Furniture Assembly',
    subtitle: 'Awaiting confirmation',
    statusLabel: 'Awaiting confirmation',
    timeLabel: 'Sat · 4:00 PM',
    primaryActionLabel: 'View details',
    icon: Icons.chair_outlined,
    statusColor: Colors.grey,
  ),
];
