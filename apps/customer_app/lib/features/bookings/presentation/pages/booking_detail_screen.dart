import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/booking.dart';
import '../../data/booking_repository.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../chat/presentation/pages/chat_room_page.dart';
import '../../../chat/models/chat_message.dart';
import '../widgets/booking_widgets.dart';

/// Comprehensive booking detail screen with all information
class BookingDetailScreen extends ConsumerWidget {
  final Booking booking;

  const BookingDetailScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    
    // Watch for real-time updates
    final bookingAsync = ref.watch(bookingStreamProvider(booking.id));
    final currentBooking = bookingAsync.value ?? booking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        actions: [
          if (currentBooking.providerId != null)
            IconButton(
              onPressed: () => _openChat(context, currentBooking),
              icon: const Icon(Icons.chat_bubble_outline),
              tooltip: 'Chat with Provider',
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Status header
            BookingStatusHeader(booking: currentBooking),
            BookingQuickSummary(booking: currentBooking),
            
            // OTP Section (if confirmed)
            if (currentBooking.status == BookingStatus.confirmed && currentBooking.otp != null)
              BookingOTPSection(booking: currentBooking),
            
            // Provider card
            if (currentBooking.providerId != null)
              BookingProviderCard(
                booking: currentBooking,
                onCall: () => _callProvider(context, currentBooking),
                onChat: () => _openChat(context, currentBooking),
              ),
            
            // Service details
            BookingServiceDetails(booking: currentBooking),
            BookingStatusTimeline(booking: currentBooking),
            
            // Schedule details
            BookingScheduleDetails(booking: currentBooking),
            
            // Location details
            BookingLocationDetails(
              booking: currentBooking,
              onOpenMap: () => _openInMaps(context, currentBooking),
            ),
            
            // Payment summary
            BookingPaymentSummary(booking: currentBooking),

            // Concierge / support
            BookingSupportCard(
              booking: currentBooking,
              onNeedHelp: () => _handleNeedHelp(context, currentBooking),
              onCallSupport: () => _handleNeedHelp(context, currentBooking),
            ),
            
            // Action buttons
            if (currentBooking.isUpcoming)
              BookingActionButtons(
                booking: currentBooking,
                onReschedule: () => _handleReschedule(context, currentBooking),
                onCancel: () => _handleCancel(context, currentBooking),
                onNeedHelp: null,
              ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }



  void _callProvider(BuildContext context, Booking booking) {
    if (booking.providerPhone != null) {
      // Show a dialog with the phone number
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Call Provider'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(booking.providerName ?? "Provider"),
              const SizedBox(height: 8),
              SelectableText(
                booking.providerPhone!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: booking.providerPhone!));
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Phone number copied to clipboard'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy'),
            ),
          ],
        ),
      );
    }
  }

  void _openChat(BuildContext context, Booking booking) {
    if (booking.providerId == null) return;

    final args = ChatRoomPageArgs(
      jobId: booking.id,
      jobTitle: booking.serviceName,
      otherUserId: booking.providerId!,
      otherUserName: booking.providerName ?? 'Provider',
      otherUserRole: ChatParticipantRole.provider,
      otherUserAvatar: booking.providerPhoto,
      otherUserPhone: booking.providerPhone,
      otherUserRating: booking.providerRating,
      serviceIcon: booking.serviceIconData,
      currentUserRole: ChatParticipantRole.customer,
    );

    Navigator.of(context).pushNamed(RouteConstants.chatRoom, arguments: args);
  }

  void _openInMaps(BuildContext context, Booking booking) {
    final messenger = ScaffoldMessenger.of(context);
    final address = booking.address.trim();

    if (address.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No address available for this booking.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final encodedQuery = Uri.encodeComponent(address);
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encodedQuery');

    launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Unable to open maps for "$address" right now.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    });
  }

  void _handleReschedule(BuildContext context, Booking booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reschedule functionality coming soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleCancel(BuildContext context, Booking booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text(
          'Are you sure you want to cancel this booking? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('No, Keep It'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Booking cancelled'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _handleNeedHelp(BuildContext context, Booking booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Help center coming soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
