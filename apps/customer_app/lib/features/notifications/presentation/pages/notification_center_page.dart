import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../../shared/widgets/states/error_card.dart';
import '../../domain/models/notification_model.dart';
import '../providers/notification_providers.dart';
import '../widgets/notification_card.dart';
import '../../../bookings/data/booking_repository.dart';
import '../../../bookings/presentation/pages/booking_detail_screen.dart';

class NotificationCenterPage extends ConsumerStatefulWidget {
  const NotificationCenterPage({super.key});

  @override
  ConsumerState<NotificationCenterPage> createState() => _NotificationCenterPageState();
}

class _NotificationCenterPageState extends ConsumerState<NotificationCenterPage> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: false,
        elevation: 1,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        actions: [
          Consumer(
            builder: (context, ref, _) {
              return Padding(
                padding: EdgeInsets.only(right: AppSpacing.md),
                child: Semantics(
                  label: 'Mark all as read button',
                  button: true,
                  enabled: true,
                  child: IconButton(
                    icon: const Icon(Icons.done_all_rounded),
                    onPressed: () async {
                      await ref.read(notificationStateProvider.notifier).markAllAsRead();
                      if (mounted) {
                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All notifications marked as read'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    tooltip: 'Mark all as read',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            // Tab Bar
            Container(
              color: colorScheme.surface,
              child: TabBar(
                tabs: [
                  Tab(
                    child: Consumer(
                      builder: (context, ref, _) {
                        final count = ref.watch(unreadCountProvider);
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('All'),
                            if (count > 0) ...[
                              SizedBox(width: AppSpacing.xs),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  count.toString(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  const Tab(text: 'Unread'),
                ],
                indicatorSize: TabBarIndicatorSize.tab,
                labelStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            // Tab Views
            Expanded(
              child: TabBarView(
                children: [
                  // All Notifications Tab
                  _buildNotificationsList(context, allNotificationsProvider),
                  // Unread Notifications Tab
                  _buildNotificationsList(context, unreadNotificationsProvider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsList(
    BuildContext context,
    ProviderListenable<AsyncValue<List<HomigoeNotification>>> provider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer(
      builder: (context, ref, _) {
        final notificationsAsync = ref.watch(provider);

        return notificationsAsync.when(
          loading: () => Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: colorScheme.primary),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    'Loading notifications...',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: ErrorCard(
                title: 'Failed to Load Notifications',
                description: 'Unable to fetch your notifications. Please check your connection and try again.',
                onRetry: () => ref.invalidate(notificationStateProvider),
              ),
            ),
          ),
          data: (notifications) {
            if (notifications.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: EmptyStateCard(
                    icon: Icons.notifications_none_rounded,
                    title: 'No Notifications Yet',
                    message: 'When you get updates, they\'ll show up here. Stay tuned for booking updates and special offers!',
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.all(AppSpacing.md),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return NotificationCard(
                  notification: notification,
                  onTap: () => _handleNotificationTap(notification),
                  onDismiss: () => _handleNotificationDismiss(ref, notification),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _handleNotificationTap(HomigoeNotification notification) async {
    // Mark as read
    await ref.read(notificationStateProvider.notifier).markAsRead(notification.id);

    // Navigate based on notification type
    if (!mounted) return;

    final bookingId = notification.data?['bookingId'];

    switch (notification.type) {
      case NotificationType.bookingConfirmed:
      case NotificationType.bookingCancelled:
      case NotificationType.jobCompleted:
        if (bookingId != null) {
            // Show loading indicator or simple transition
            final booking = await ref.read(bookingRepositoryProvider).getBooking(bookingId);
            if (mounted && booking != null) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => BookingDetailScreen(booking: booking),
                ),
              );
            }
        }
        break;
      case NotificationType.promotionalOffer:
         // For now just show details, or navigate to Home if we had a specific offer page
         if (mounted) {
           _showNotificationDetails(notification);
         }
        break;
      default:
        // Show notification details in dialog
        if (mounted) {
          _showNotificationDetails(notification);
        }
    }
  }

  Future<void> _handleNotificationDismiss(
    WidgetRef ref,
    HomigoeNotification notification,
  ) async {
    await ref.read(notificationStateProvider.notifier).deleteNotification(notification.id);
  }

  void _showNotificationDetails(HomigoeNotification notification) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  notification.type.displayName,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (!notification.isRead)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              notification.title,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              notification.body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            if (notification.imageUrl != null) ...[
              SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  notification.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    color: colorScheme.surfaceContainerHighest,
                    child: Icon(Icons.image_not_supported_outlined, color: colorScheme.onSurfaceVariant),
                  ),
                ),
              ),
            ],
            SizedBox(height: AppSpacing.md),
            Text(
              notification.createdAt.toString(),
              style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
