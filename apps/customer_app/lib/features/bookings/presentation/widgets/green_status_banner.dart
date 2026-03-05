import 'package:flutter/material.dart';

class GreenStatusBanner extends StatelessWidget {
  final String status;
  final String subStatus;
  final VoidCallback? onTap;

  const GreenStatusBanner({
    super.key,
    required this.status,
    required this.subStatus,
    this.onTap,
  });

  Color get _bannerColor {
    final s = status.toLowerCase();
    if (s.contains('finding') || s.contains('searching')) return const Color(0xFFE65100);
    if (s.contains('en route') || s.contains('on the way')) return const Color(0xFF1565C0);
    if (s.contains('progress') || s.contains('working')) return const Color(0xFF283593);
    if (s.contains('payment')) return const Color(0xFF1565C0);
    return const Color(0xFF2E7D32);
  }

  IconData get _bannerIcon {
    final s = status.toLowerCase();
    if (s.contains('finding') || s.contains('searching')) return Icons.radar;
    if (s.contains('en route') || s.contains('on the way')) return Icons.navigation;
    if (s.contains('progress') || s.contains('working')) return Icons.build_circle_outlined;
    if (s.contains('payment')) return Icons.payment;
    return Icons.check_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    final color = _bannerColor;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.85)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(_bannerIcon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subStatus,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onTap != null)
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14),
              onPressed: onTap,
            ),
        ],
      ),
    );
  }
}
