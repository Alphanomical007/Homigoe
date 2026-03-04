import 'dart:ui';

import 'package:action_helpers/action_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/bookings/data/booking_repository.dart';
import '../../features/bookings/presentation/pages/active_order_tracking_page.dart';
import '../../features/bookings/presentation/providers/bookings_provider.dart';
import '../../core/constants/route_constants.dart';
import '../../features/chat/models/chat_message.dart';
import '../../features/chat/presentation/pages/chat_room_page.dart';

class GlobalActiveBookingPill extends ConsumerWidget {
  const GlobalActiveBookingPill({super.key});

  Future<void> _openChat(BuildContext context, WidgetRef ref, String bookingId) async {
    try {
      final booking = await ref.read(bookingDetailProvider(bookingId).future);
      if (!context.mounted) return;

      final providerId = booking.providerId?.trim();
      if (providerId == null || providerId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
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

      Navigator.of(context).pushNamed(RouteConstants.chatRoom, arguments: args);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open chat: $e')),
      );
    }
  }

  Future<void> _callProvider(BuildContext context, WidgetRef ref, String bookingId) async {
    try {
      final booking = await ref.read(bookingDetailProvider(bookingId).future);
      if (!context.mounted) return;

      await ActionHelpers.makePhoneCall(
        context,
        booking.providerPhone,
        errorMessage: 'No phone number available for this provider',
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start call: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(activeOngoingBookingProvider);
    if (booking == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ActiveOrderTrackingPage(bookingId: booking.id),
                ),
              );
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 82),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 430;

                  Widget actionIcon({
                    required String tooltip,
                    required IconData icon,
                    required VoidCallback onTap,
                  }) {
                    return Container(
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: IconButton(
                        tooltip: tooltip,
                        onPressed: onTap,
                        constraints: BoxConstraints.tightFor(
                          width: compact ? 30 : 34,
                          height: compact ? 30 : 34,
                        ),
                        padding: EdgeInsets.zero,
                        visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
                        icon: Icon(icon, size: compact ? 16 : 18, color: colorScheme.primary),
                      ),
                    );
                  }

                  return Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: booking.statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              booking.serviceName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w900,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    booking.statusText,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: colorScheme.onSurface.withValues(alpha: 0.75),
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if ((booking.providerName ?? '').trim().isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '· ${booking.providerName!.trim()}',
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: colorScheme.onSurface.withValues(alpha: 0.68),
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 1),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 12,
                                  color: colorScheme.primary.withValues(alpha: 0.85),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    compact
                                        ? '${booking.formattedDate} · ${booking.timeSlot}'
                                        : '${booking.formattedDate} · ${booking.timeSlot} · Tap to track',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.primary.withValues(alpha: 0.9),
                                      fontWeight: FontWeight.w700,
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
                      const SizedBox(width: 6),
                      if (!compact) ...[
                        actionIcon(
                          tooltip: 'Chat',
                          icon: Icons.chat_bubble_outline,
                          onTap: () => _openChat(context, ref, booking.id),
                        ),
                        const SizedBox(width: 6),
                      ],
                      actionIcon(
                        tooltip: compact ? 'Track' : 'Call',
                        icon: compact ? Icons.navigation_rounded : Icons.call,
                        onTap: compact
                            ? () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ActiveOrderTrackingPage(bookingId: booking.id),
                                  ),
                                );
                              }
                            : () => _callProvider(context, ref, booking.id),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: colorScheme.primary.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Track',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
