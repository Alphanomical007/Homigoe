import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Header displaying provider online/offline status with toggle
class StatusHeader extends StatelessWidget {
  const StatusHeader({
    super.key,
    required this.isOnline,
    required this.onStatusChanged,
    this.unreadCount,
    this.onNotificationsTap,
    this.onProfileTap,
  });

  final bool isOnline;
  final ValueChanged<bool> onStatusChanged;
  final int? unreadCount;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final bool showNotificationsButton = onNotificationsTap != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isOnline
              ? [
                  DesignTokens.primaryDark,
                  DesignTokens.primary,
                ]
              : [
                  DesignTokens.textMuted,
                  DesignTokens.textDisabled,
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: (isOnline ? DesignTokens.primary : DesignTokens.textMuted)
                .withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Status Indicator with Glow
          Stack(
            alignment: Alignment.center,
            children: [
              // Glow effect
              if (isOnline)
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: DesignTokens.textOnPrimary.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
              // Main circle
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: DesignTokens.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Icon(
                  isOnline ? Icons.power_rounded : Icons.power_off_rounded,
                  color: isOnline ? DesignTokens.success : DesignTokens.textMuted,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          
          // Status Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOnline ? 'You are Online' : 'You are Offline',
                  style: DesignTokens.titleLarge.copyWith(
                    color: DesignTokens.textOnPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOnline
                      ? 'Ready to receive job requests'
                      : 'Toggle to start accepting jobs',
                  style: TextStyle(
                    color: DesignTokens.textOnPrimary.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          if (showNotificationsButton) ...[
            _NotificationButton(
              onPressed: onNotificationsTap,
              badgeCount: unreadCount ?? 0,
              isLoading: unreadCount == null,
            ),
            const SizedBox(width: 8),
          ],
            
          if (onProfileTap != null) ...[
            IconButton(
              onPressed: onProfileTap,
              icon: const Icon(Icons.person_rounded),
              color: DesignTokens.textOnPrimary,
              splashRadius: 24,
              tooltip: 'Profile',
            ),
            const SizedBox(width: 8),
          ],

          // Status Toggle Switch
          Transform.scale(
            scale: 1.2,
            child: Switch(
              value: isOnline,
              onChanged: onStatusChanged,
              activeThumbColor: DesignTokens.success,
              activeTrackColor: DesignTokens.surface,
              inactiveThumbColor: DesignTokens.textDisabled,
              inactiveTrackColor: DesignTokens.surfaceMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({
    this.onPressed,
    required this.badgeCount,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final int badgeCount;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final bool hasBadge = badgeCount > 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: onPressed,
          icon: const Icon(Icons.notifications_none_rounded),
          color: DesignTokens.textOnPrimary,
          splashRadius: 24,
          tooltip: 'Open notifications',
        ),
        if (isLoading)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: const AlwaysStoppedAnimation<Color>(DesignTokens.textOnPrimary),
                    backgroundColor: DesignTokens.textOnPrimary.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
          )
        else if (hasBadge)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: DesignTokens.error,
                borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
              ),
              child: Text(
                badgeCount > 9 ? '9+' : badgeCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
