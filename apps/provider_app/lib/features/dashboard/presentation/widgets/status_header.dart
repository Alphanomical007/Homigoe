import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Header displaying provider online/offline status with toggle
class StatusHeader extends StatelessWidget {
  const StatusHeader({
    super.key,
    required this.isOnline,
    required this.onStatusChanged,
    this.greetingLine,
    this.onEmergencyTap,
    this.onProfileTap,
  });

  final bool isOnline;
  final ValueChanged<bool> onStatusChanged;
  final String? greetingLine;
  final VoidCallback? onEmergencyTap;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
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
                if (greetingLine != null && greetingLine!.trim().isNotEmpty)
                  Text(
                    greetingLine!,
                    style: DesignTokens.titleLarge.copyWith(
                      color: DesignTokens.textOnPrimary,
                    ),
                  )
                else
                Text(
                  isOnline ? 'You are Online' : 'You are Offline',
                  style: DesignTokens.titleLarge.copyWith(
                    color: DesignTokens.textOnPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                if (greetingLine != null && greetingLine!.trim().isNotEmpty) ...[
                  Text(
                    isOnline ? 'You are Online' : 'You are Offline',
                    style: TextStyle(
                      color: DesignTokens.textOnPrimary.withValues(alpha: 0.92),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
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

          if (onEmergencyTap != null) ...[
             IconButton(
              onPressed: onEmergencyTap,
              icon: const Icon(Icons.support_agent),
              color: DesignTokens.textOnPrimary,
              style: IconButton.styleFrom(
                backgroundColor: DesignTokens.error,
              ),
              splashRadius: 24,
              tooltip: 'Emergency SOS',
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
