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
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              child: Row(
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
                          'Ongoing order · ${booking.statusText}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurface
                                .withValues(alpha: 0.75),
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          booking.serviceName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w900,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: 'Chat',
                    onPressed: () => _openChat(context, ref, booking.id),
                    icon: Icon(
                      Icons.chat_bubble_outline,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Call',
                    onPressed: () => _callProvider(context, ref, booking.id),
                    icon: Icon(
                      Icons.call,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
