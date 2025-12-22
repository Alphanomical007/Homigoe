import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/notifications/services/job_alert_service.dart';

import '../../features/bookings/presentation/pages/active_order_tracking_page.dart';
import '../../features/bookings/presentation/providers/bookings_provider.dart';
import '../../core/constants/route_constants.dart';
import '../../features/chat/presentation/pages/chat_room_page.dart';
import '../../features/chat/models/chat_message.dart';


class GlobalActivityPill extends ConsumerWidget {
  const GlobalActivityPill({super.key});

  bool _isProbablyHttpUrl(String? value) {
    if (value == null) return false;
    final v = value.trim();
    return v.startsWith('http://') || v.startsWith('https://');
  }

  String _normalizePhoneNumber(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';

    final buf = StringBuffer();
    for (var i = 0; i < trimmed.length; i++) {
      final ch = trimmed[i];
      if (ch == '+' && buf.isEmpty) {
        buf.write(ch);
        continue;
      }
      if (RegExp(r'[0-9]').hasMatch(ch)) {
        buf.write(ch);
      }
    }
    return buf.toString();
  }

  Future<void> _showCopyPhoneDialog(BuildContext context, String phoneNumber) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Call provider'),
          content: Text(phoneNumber),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: phoneNumber));
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Number copied')),
                  );
                }
              },
              child: const Text('Copy'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleCall(BuildContext context, String phoneNumber) async {
    final normalized = _normalizePhoneNumber(phoneNumber);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (normalized.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Phone number not available')),
      );
      return;
    }

    if (kIsWeb) {
      if (!context.mounted) return;
      await _showCopyPhoneDialog(context, normalized);
      return;
    }

    final uri = Uri(scheme: 'tel', path: normalized);
    final canLaunch = await canLaunchUrl(uri);
    if (!context.mounted) return;
    if (canLaunch) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }

    if (!context.mounted) return;
    await _showCopyPhoneDialog(context, normalized);
  }

  void _handleChat(BuildContext context, WidgetRef ref, String bookingId) async {
    try {
      final booking = await ref.read(bookingDetailProvider(bookingId).future);
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      final providerId = booking.providerId?.trim();
      if (providerId == null || providerId.isEmpty) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Provider not assigned yet')),
        );
        return;
      }

      final args = ChatRoomPageArgs(
        jobId: booking.id,
        jobTitle: booking.serviceName,
        otherUserId: providerId,
        otherUserName: (booking.providerName?.trim().isNotEmpty ?? false)
            ? booking.providerName!.trim()
            : 'Provider',
        otherUserRole: ChatParticipantRole.provider,
        currentUserRole: ChatParticipantRole.customer,
        otherUserAvatar: booking.providerPhoto,
        otherUserPhone: booking.providerPhone,
        otherUserRating: booking.providerRating,
        serviceIcon: booking.serviceIconData,
      );

      navigator.pushNamed(RouteConstants.chatRoom, arguments: args);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open chat: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(activeJobAlertsProvider);

    return alertsAsync.when(
      data: (alerts) {
        if (alerts.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 72, // Fixed height for consistency
          child: PageView.builder(
            // No side peeking: keeps the lane clean when swiping.
            controller: PageController(viewportFraction: 1.0),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final alert = alerts[index];
              return _buildAlertCard(
                context,
                ref,
                alert,
                index: index,
                total: alerts.length,
              );
            },
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    WidgetRef ref,
    JobAlert alert, {
    required int index,
    required int total,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: () => _openBooking(context, ref, alert),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Stack(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                // Service Icon / Animation
                // Service Icon / Provider Photo
                if (_isProbablyHttpUrl(alert.providerPhoto))
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.network(
                      alert.providerPhoto!.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return Container(
                          color: Colors.orange.shade50.withValues(alpha: 0.8),
                          child: Icon(alert.icon ?? Icons.work_outline,
                              color: Colors.orange, size: 24),
                        );
                      },
                    ),
                  )
                else
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(alert.icon ?? Icons.work_outline,
                        color: Colors.orange, size: 24),
                  ),
                const SizedBox(width: 12),
      
                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        alert.title,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      if ((alert.providerName ?? '').trim().isNotEmpty) ...[
                        Text(
                          'with ${alert.providerName!.trim()}',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        alert.message.isNotEmpty
                            ? alert.message
                            : 'Your service is in progress',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
      
                // Quick actions + VIEW
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _handleChat(context, ref, alert.bookingId),
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        tooltip: 'Chat',
                      ),
                      IconButton(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            final booking = await ref.read(bookingDetailProvider(alert.bookingId).future);
                            final phone = booking.providerPhone;
                            if (phone == null || phone.trim().isEmpty) {
                              messenger.showSnackBar(
                                const SnackBar(content: Text('Phone number not available')),
                              );
                              return;
                            }
                            if (!context.mounted) return;
                            await _handleCall(context, phone);
                          } catch (e) {
                            if (!context.mounted) return;
                            messenger.showSnackBar(
                              SnackBar(content: Text('Failed to start call: $e')),
                            );
                          }
                        },
                        icon: const Icon(Icons.call, size: 18),
                        tooltip: 'Call',
                      ),
                      TextButton(
                        onPressed: () => _openBooking(context, ref, alert),
                        style: TextButton.styleFrom(
                          foregroundColor: colorScheme.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'VIEW',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                  ],
                ),
              ),
              if (total > 1)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      '${index + 1}/$total',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openBooking(
      BuildContext context, WidgetRef ref, JobAlert alert) async {
    try {
      // Just for cache warming, but we go to page anyway
      ref.read(bookingDetailProvider(alert.bookingId));
      
      if (!context.mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ActiveOrderTrackingPage(bookingId: alert.bookingId),
        ),
      );
    } catch (e) {
      debugPrint('Error opening booking: $e');
    }
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.0).animate(_controller),
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Colors.greenAccent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
