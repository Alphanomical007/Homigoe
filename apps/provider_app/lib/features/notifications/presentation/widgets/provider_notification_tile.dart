import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../domain/models/provider_notification.dart';

class ProviderNotificationTile extends StatelessWidget {
  const ProviderNotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    this.onMarkAsRead,
  });

  final ProviderNotification notification;
  final VoidCallback onTap;
  final VoidCallback? onMarkAsRead;

  @override
  Widget build(BuildContext context) {
    final IconData icon = _iconFor(notification.type);
    final Color accent = _accentColorFor(notification.type);
    final bool isUnread = notification.isUnread;
    final DateTime createdAt = notification.createdAt;
    final String relativeTime = _relativeTime(createdAt, DateTime.now());

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnread ? DesignTokens.surface : DesignTokens.surfaceElevated,
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          border: Border.all(
            color: isUnread
                ? DesignTokens.primary.withValues(alpha: 0.18)
                : DesignTokens.borderSubtle,
          ),
          boxShadow: isUnread ? DesignTokens.shadowSm : <BoxShadow>[],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: DesignTokens.body.copyWith(
                            fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                            color: DesignTokens.textHigh,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: DesignTokens.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification.body,
                    style: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.textMedium,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _formatType(notification.type),
                          style: DesignTokens.caption.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        relativeTime,
                        style: DesignTokens.caption.copyWith(
                          color: DesignTokens.textMuted,
                        ),
                      ),
                      const Spacer(),
                      if (onMarkAsRead != null && isUnread)
                        TextButton(
                          onPressed: onMarkAsRead,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Mark as read'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(String type) {
    switch (type) {
      case 'order_update':
        return Icons.event_available;
      case 'payout_update':
        return Icons.payments_outlined;
      case 'system_alert':
        return Icons.info_outline;
      case 'job_alert':
        return Icons.assignment_turned_in_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  static Color _accentColorFor(String type) {
    switch (type) {
      case 'order_update':
        return DesignTokens.primary;
      case 'payout_update':
        return DesignTokens.success;
      case 'system_alert':
        return DesignTokens.warning;
      case 'job_alert':
        return DesignTokens.accentPurple;
      default:
        return DesignTokens.textMuted;
    }
  }

  static String _relativeTime(DateTime time, DateTime now) {
    final Duration difference = now.difference(time);
    if (difference.inMinutes < 1) {
      return 'Just now';
    }
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }
    if (difference.inDays == 1) {
      return 'Yesterday';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }
    return DateFormat('d MMM').format(time);
  }

  static String _formatType(String raw) {
    if (raw.isEmpty) {
      return 'General';
    }
    final String spaced = raw.replaceAll('_', ' ');
    return spaced[0].toUpperCase() + spaced.substring(1);
  }
}
