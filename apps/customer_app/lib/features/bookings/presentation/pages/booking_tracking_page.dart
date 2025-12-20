import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/booking_status_update.dart';
import '../../domain/models/booking_timeline.dart';
import '../../domain/models/booking_notification.dart';
import '../providers/booking_tracking_providers.dart';
import '../providers/bookings_provider.dart';
import '../../../tracking/presentation/pages/live_tracking_page.dart';

/// Displays real-time booking tracking with status timeline and notifications
class BookingTrackingPage extends ConsumerStatefulWidget {
  final String bookingId;

  const BookingTrackingPage({
    required this.bookingId,
    super.key,
  });

  @override
  ConsumerState<BookingTrackingPage> createState() => _BookingTrackingPageState();
}

class _BookingTrackingPageState extends ConsumerState<BookingTrackingPage> {
  @override
  Widget build(BuildContext context) {
    final timeline = ref.watch(bookingTimelineProvider(widget.bookingId));
    final notifications = ref.watch(bookingNotificationsProvider(widget.bookingId));
    final unreadCount = ref.watch(unreadCountProvider(widget.bookingId));

    // Check if we should show tracking button
    final currentStatus = timeline.whenData((data) => data.currentStatus).value;
    final showTracking = currentStatus == BookingStatusType.inProgress;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Status'),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (unreadCount > 0)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: showTracking
          ? FloatingActionButton.extended(
              onPressed: () async {
                // Navigate to tracking page
                 // We need to fetch the full booking object first, or pass ID.
                 // Ideally LiveTrackingPage takes a Booking object.
                 // For now, let's assume we can push it.
                 // Fetch booking first? Or assume we have it?
                 // The page widget has bookingId.
                 // We need to fetch the booking to pass to LiveTrackingPage.
                 
                 // Better approach: Use a ref.read to get the booking future or navigate with ID.
                 // LiveTrackingPage takes a Booking object. 
                 // Let's rely on valid navigation which normally would have the booking object.
                 // But here we are in a page that might have been opened via ID (e.g. from notification).
                 
                 // Let's resolve the booking first.
                 // Fetch booking asynchronously
                 final booking = await ref.read(bookingDetailProvider(widget.bookingId).future);
                 
                 if (!context.mounted) return;

                 Navigator.of(context).push(
                   MaterialPageRoute(
                     builder: (context) => LiveTrackingPage(booking: booking),
                   ),
                 );
              },
              backgroundColor: Colors.green,
              icon: const Icon(Icons.location_on),
              label: const Text('Track Live Location'),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: timeline.when(
        data: (timelineData) => SingleChildScrollView(
          child: Column(
            children: [
              // Status Card
              _StatusCard(timeline: timelineData),
              const SizedBox(height: 24),
              // Timeline Section
              _TimelineSection(
                events: timelineData.sortedEvents,
              ),
              const SizedBox(height: 24),
              // Notifications Section
              _NotificationsSection(
                bookingId: widget.bookingId,
                notifications: notifications,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Failed to load booking status'),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Displays current booking status
class _StatusCard extends StatelessWidget {
  final BookingTimeline timeline;

  const _StatusCard({required this.timeline});

  @override
  Widget build(BuildContext context) {
    final currentStatus = timeline.currentStatus;
    final colorCode = currentStatus.colorCode;
    final displayName = currentStatus.displayName;
    final lastEvent = timeline.sortedEvents.isNotEmpty ? timeline.sortedEvents.first : null;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Status Icon
          (currentStatus == BookingStatusType.pending || currentStatus == BookingStatusType.searching)
              ? _PulsingStatusIcon(
                  icon: _getStatusIcon(currentStatus),
                  color: Color(int.parse(colorCode.replaceFirst('#', '0xff'))),
                )
              : Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Color(int.parse(colorCode.replaceFirst('#', '0xff'))),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getStatusIcon(currentStatus),
                    color: Colors.white,
                    size: 40,
                  ),
                ),
          const SizedBox(height: 16),
          // Status Title
          Text(
            displayName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          // Status Message
          Text(
            currentStatus == BookingStatusType.searching
                ? 'Finding the best provider for you...'
                : (currentStatus == BookingStatusType.pending
                    ? 'Booking received, initiating search...'
                    : (lastEvent?.description ?? 'Waiting for updates')),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          // Timestamp
          Text(
            _formatTimestamp(lastEvent?.timestamp ?? DateTime.now()),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(BookingStatusType status) {
    switch (status) {
      case BookingStatusType.pending:
        return Icons.schedule;
      case BookingStatusType.searching:
        return Icons.radar;
      case BookingStatusType.confirmed:
        return Icons.check_circle;
      case BookingStatusType.inProgress:
        return Icons.hourglass_bottom;
      case BookingStatusType.completed:
        return Icons.verified;
      case BookingStatusType.cancelled:
        return Icons.cancel;
    }

  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}

/// Displays timeline of booking events
class _TimelineSection extends StatelessWidget {
  final List<TimelineEvent> events;

  const _TimelineSection({required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Timeline',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...events.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
            final isLast = index == events.length - 1;

            return _TimelineEventWidget(
              event: event,
              isLast: isLast,
              isFirst: index == 0,
            );
          }),
        ],
      ),
    );
  }
}

/// Single timeline event widget
class _TimelineEventWidget extends StatelessWidget {
  final TimelineEvent event;
  final bool isLast;
  final bool isFirst;

  const _TimelineEventWidget({
    required this.event,
    required this.isLast,
    required this.isFirst,
  });

  @override
  Widget build(BuildContext context) {
    final colorCode = event.status.colorCode;
    final statusColor = Color(int.parse(colorCode.replaceFirst('#', '0xff')));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline line and dot
        Column(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: 0.5),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 60,
                color: Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 16),
        // Event content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  event.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatTimestamp(event.timestamp),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}

/// Displays booking notifications
class _NotificationsSection extends ConsumerWidget {
  final String bookingId;
  final AsyncValue<List<BookingNotification>> notifications;

  const _NotificationsSection({
    required this.bookingId,
    required this.notifications,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return notifications.when(
      data: (notificationList) {
        if (notificationList.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...notificationList.take(5).map((notification) {
                return _NotificationTile(
                  notification: notification,
                  onMarkAsRead: () async {
                    await ref.read(
                      markNotificationAsReadProvider(notification.id).future,
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => SizedBox.shrink(),
    );
  }
}

/// Single notification tile
class _NotificationTile extends StatelessWidget {
  final BookingNotification notification;
  final VoidCallback onMarkAsRead;

  const _NotificationTile({
    required this.notification,
    required this.onMarkAsRead,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.grey.shade100 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: notification.isRead ? Colors.grey.shade200 : Colors.blue.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getNotificationIcon(notification.type),
                size: 20,
                color: Colors.blue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  notification.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!notification.isRead)
                GestureDetector(
                  onTap: onMarkAsRead,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Mark Read',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            notification.body,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getNotificationIcon(BookingNotificationType type) {
    switch (type) {
      case BookingNotificationType.statusUpdate:
        return Icons.info;
      case BookingNotificationType.providerMessage:
        return Icons.message;
      case BookingNotificationType.systemAlert:
        return Icons.warning;
      case BookingNotificationType.paymentConfirmation:
        return Icons.check_circle;
      case BookingNotificationType.reminder:
        return Icons.notifications;
      case BookingNotificationType.rescheduled:
        return Icons.edit;
      case BookingNotificationType.cancelled:
        return Icons.block;
    }

  }
}

class _PulsingStatusIcon extends StatefulWidget {
  final IconData icon;
  final Color color;

  const _PulsingStatusIcon({
    required this.icon,
    required this.color,
  });

  @override
  State<_PulsingStatusIcon> createState() => _PulsingStatusIconState();
}

class _PulsingStatusIconState extends State<_PulsingStatusIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.5, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120, // Give room for pulse
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse waves
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: _fadeAnimation.value),
                  ),
                ),
              );
            },
          ),
          // Main Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              widget.icon,
              color: Colors.white,
              size: 40,
            ),
          ),
        ],
      ),
    );
  }
}
