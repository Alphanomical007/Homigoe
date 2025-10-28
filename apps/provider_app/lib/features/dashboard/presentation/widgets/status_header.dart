import 'package:flutter/material.dart';

/// Header displaying provider online/offline status with toggle
class StatusHeader extends StatelessWidget {
  const StatusHeader({
    super.key,
    required this.isOnline,
    required this.onStatusChanged,
  });

  final bool isOnline;
  final ValueChanged<bool> onStatusChanged;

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
                  const Color(0xFF2563EB),
                  const Color(0xFF3B82F6),
                ]
              : [
                  const Color(0xFF6B7280),
                  const Color(0xFF9CA3AF),
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: (isOnline ? const Color(0xFF2563EB) : Colors.grey)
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
                        color: Colors.white.withValues(alpha: 0.5),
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
                  color: Colors.white,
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
                  color: isOnline ? const Color(0xFF10B981) : Colors.grey,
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
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOnline
                      ? 'Ready to receive job requests'
                      : 'Toggle to start accepting jobs',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Status Toggle Switch
          Transform.scale(
            scale: 1.2,
            child: Switch(
              value: isOnline,
              onChanged: onStatusChanged,
              activeThumbColor: const Color(0xFF10B981),
              activeTrackColor: Colors.white,
              inactiveThumbColor: Colors.grey[400],
              inactiveTrackColor: Colors.grey[300],
            ),
          ),
        ],
      ),
    );
  }
}
