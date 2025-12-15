import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/booking.dart';
import '../../data/booking_repository.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../chat/presentation/pages/chat_room_page.dart';
import '../../../chat/models/chat_message.dart';
import '../../../help/presentation/pages/help_center_screen.dart';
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
              )
            else
              _ProviderPlaceholderCard(),
            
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
                onReschedule: () => _handleReschedule(context, ref, currentBooking),
                onCancel: () => _handleCancel(context, ref, currentBooking),
                onNeedHelp: null,
              ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }



  Future<void> _callProvider(BuildContext context, Booking booking) async {
    final phone = booking.providerPhone?.trim();
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No phone number available for this provider'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone);
    final messenger = ScaffoldMessenger.of(context);

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (launched != true) {
      Clipboard.setData(ClipboardData(text: phone));
      messenger.showSnackBar(
        SnackBar(
          content: Text('Could not start a call. Number copied: $phone'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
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

  Future<void> _handleReschedule(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
  ) async {
    final DateTime initialDate = booking.scheduledDate;
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (pickedDate == null) {
      return;
    }
    
    // Check if widget is still in tree before showing next dialog
    if (!context.mounted) return;

    final TimeOfDay initialTime = TimeOfDay.fromDateTime(initialDate);
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (pickedTime == null) {
      return;
    }

    final DateTime newSchedule = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final String formattedSlot = DateFormat('hh:mm a').format(newSchedule);
    
    // Check context again before showing snackbar
    if (!context.mounted) return;
    
    final messenger = ScaffoldMessenger.of(context);

    try {
      await ref.read(bookingRepositoryProvider).rescheduleBooking(
            booking.id,
            newSchedule,
            formattedSlot,
          );

      messenger.showSnackBar(
        SnackBar(
          content: Text('Booking rescheduled to ${DateFormat('EEE, d MMM hh:mm a').format(newSchedule)}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Could not reschedule right now: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleCancel(BuildContext context, WidgetRef ref, Booking booking) {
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
            onPressed: () async {
              Navigator.of(context).pop();

              try {
                await ref
                    .read(bookingRepositoryProvider)
                    .cancelBooking(
                      booking.id,
                      reason: 'Customer cancelled via app',
                    );
                
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Booking cancelled'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Cancellation failed: $error'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _handleNeedHelp(BuildContext context, Booking booking) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const HelpCenterScreen(),
      ),
    );
  }
}

class _ProviderPlaceholderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Provider',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.person_outline,
                  size: 28,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Provider not yet assigned',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'We will notify you as soon as a provider is assigned.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Router-friendly wrapper that loads a booking by ID then shows [BookingDetailScreen].
class BookingDetailScreenRoute extends ConsumerWidget {
  const BookingDetailScreenRoute({
    super.key,
    required this.bookingId,
  });

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingStreamProvider(bookingId));

    return bookingAsync.when(
      data: (booking) {
        if (booking == null) {
          return _BookingLoadError(message: 'Booking not found');
        }
        return BookingDetailScreen(booking: booking);
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => _BookingLoadError(
        message: 'Could not load booking: $error',
      ),
    );
  }
}

class _BookingLoadError extends StatelessWidget {
  const _BookingLoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
