import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';
import '../providers/notification_providers.dart';
import '../pages/notification_center_page.dart';

class NotificationBadgeButton extends ConsumerWidget {
  final VoidCallback? onTap;
  final Color? badgeColor;

  const NotificationBadgeButton({
    super.key,
    this.onTap,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadCountProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Stack(
      alignment: Alignment.topRight,
      children: [
        Semantics(
          label: 'Notifications button',
          button: true,
          enabled: true,
          child: IconButton(
            icon: const Icon(Icons.notifications_rounded),
            onPressed: onTap ??
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const NotificationCenterPage(),
                    ),
                  );
                },
            tooltip: 'Notifications',
          ),
        ),
        if (unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Semantics(
              label: '$unreadCount unread notifications',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor ?? colorScheme.error,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: (badgeColor ?? colorScheme.error).withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  unreadCount > 99 ? '99+' : unreadCount.toString(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Widget to display unread notification count
class UnreadNotificationBadge extends ConsumerWidget {
  final bool showText;

  const UnreadNotificationBadge({super.key, this.showText = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadCountProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (unreadCount == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.notifications_active_rounded, size: 14, color: Colors.white),
          SizedBox(width: AppSpacing.xs),
          Text(
            unreadCount > 99 ? '99+' : unreadCount.toString(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (showText) ...[
            SizedBox(width: AppSpacing.xs),
            const Text(
              'new',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
