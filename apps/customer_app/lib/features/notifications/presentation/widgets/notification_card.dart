import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../domain/models/notification_model.dart';

class NotificationCard extends StatelessWidget {
  final HomigoeNotification notification;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: AppSpacing.md),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_rounded, color: colorScheme.onErrorContainer),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          elevation: notification.isRead ? 0 : 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: notification.isRead ? colorScheme.surface : colorScheme.surfaceContainer,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon and badge
                Row(
                  children: [
                    // Notification type icon
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _getBackgroundColor(colorScheme),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        notification.type.iconData,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    // Title and type
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xs),
                          Text(
                            notification.type.displayName,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Unread indicator
                    if (!notification.isRead)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                // Body text
                Text(
                  notification.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                // Time footer
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      _formatTime(notification.createdAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor(ColorScheme colorScheme) {
    switch (notification.type) {
      case NotificationType.bookingConfirmed:
      case NotificationType.jobCompleted:
        return const Color.fromARGB(255, 76, 175, 80).withValues(alpha: 0.1);
      case NotificationType.bookingCancelled:
      case NotificationType.paymentFailed:
        return colorScheme.error.withValues(alpha: 0.1);
      case NotificationType.providerAccepted:
      case NotificationType.providerOnWay:
      case NotificationType.providerArrived:
        return colorScheme.primary.withValues(alpha: 0.1);
      case NotificationType.paymentReceived:
        return const Color.fromARGB(255, 33, 150, 243).withValues(alpha: 0.1);
      case NotificationType.reviewReceived:
        return const Color.fromARGB(255, 255, 152, 0).withValues(alpha: 0.1);
      case NotificationType.promotionalOffer:
        return const Color.fromARGB(255, 233, 30, 99).withValues(alpha: 0.1);
      case NotificationType.serviceAnnouncement:
      case NotificationType.general:
        return colorScheme.surfaceContainerHighest;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.month}/${dateTime.day}';
    }
  }
}
