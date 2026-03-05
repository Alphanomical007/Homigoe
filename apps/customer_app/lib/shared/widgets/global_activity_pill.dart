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


class GlobalActivityPill extends ConsumerStatefulWidget {
  const GlobalActivityPill({super.key});

  @override
  ConsumerState<GlobalActivityPill> createState() => _GlobalActivityPillState();
}

class _GlobalActivityPillState extends ConsumerState<GlobalActivityPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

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

  /// Status-aware accent color
  Color _alertAccentColor(JobAlert alert) {
    final msg = alert.message.toLowerCase();
    if (msg.contains('searching') || msg.contains('finding')) return const Color(0xFFFF9800);
    if (msg.contains('confirmed') || msg.contains('assigned')) return const Color(0xFF1BA672);
    if (msg.contains('en route') || msg.contains('on the way')) return const Color(0xFF2196F3);
    if (msg.contains('progress') || msg.contains('working')) return const Color(0xFF3F51B5);
    return const Color(0xFF1BA672);
  }

  IconData _alertStatusIcon(JobAlert alert) {
    final msg = alert.message.toLowerCase();
    if (msg.contains('searching') || msg.contains('finding')) return Icons.radar;
    if (msg.contains('en route') || msg.contains('on the way')) return Icons.navigation;
    if (msg.contains('progress') || msg.contains('working')) return Icons.build_circle;
    return Icons.check_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    final alertsAsync = ref.watch(activeJobAlertsProvider);

    return alertsAsync.when(
      data: (alerts) {
        if (alerts.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 76,
          child: PageView.builder(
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
    final accent = _alertAccentColor(alert);
    final isSearching = alert.message.toLowerCase().contains('searching') ||
        alert.message.toLowerCase().contains('finding');

    return GestureDetector(
      onTap: () => _openBooking(context, ref, alert),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final pulseValue = isSearching ? _pulseController.value : 0.0;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: theme.colorScheme.surface,
              border: Border.all(
                color: accent.withValues(alpha: 0.25 + pulseValue * 0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.08 + pulseValue * 0.06),
                  blurRadius: 12 + pulseValue * 6,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Status icon with accent ring
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.1),
                    border: Border.all(color: accent.withValues(alpha: 0.3), width: 2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _isProbablyHttpUrl(alert.providerPhoto)
                      ? Image.network(
                          alert.providerPhoto!.trim(),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(_alertStatusIcon(alert), color: accent, size: 20),
                        )
                      : Icon(_alertStatusIcon(alert), color: accent, size: 20),
                ),
                const SizedBox(width: 12),

                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              alert.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (total > 1)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${index + 1}/$total',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (isSearching)
                            Padding(
                              padding: const EdgeInsets.only(right: 5),
                              child: SizedBox(
                                width: 10,
                                height: 10,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: accent,
                                ),
                              ),
                            ),
                          Expanded(
                            child: Text(
                              alert.message.isNotEmpty
                                  ? alert.message
                                  : 'Your service is in progress',
                              style: TextStyle(
                                color: accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Action buttons — compact
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _miniActionButton(
                      Icons.chat_bubble_outline,
                      () => _handleChat(context, ref, alert.bookingId),
                    ),
                    const SizedBox(width: 4),
                    _miniActionButton(
                      Icons.call,
                      () async {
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
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _openBooking(context, ref, alert),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'TRACK',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.arrow_forward_ios, size: 10, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _miniActionButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }

  Future<void> _openBooking(
      BuildContext context, WidgetRef ref, JobAlert alert) async {
    try {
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
