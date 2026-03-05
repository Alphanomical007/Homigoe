import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../../../shared/utils/format_utils.dart';
import '../../models/booking.dart';
import 'package:action_helpers/action_helpers.dart';
import '../../data/booking_repository.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../chat/presentation/pages/chat_room_page.dart';
import '../../../chat/models/chat_message.dart';
import '../../../help/presentation/pages/help_center_screen.dart';
import '../widgets/booking_widgets.dart';
import '../../../reviews/presentation/widgets/rating_review_bottom_sheet.dart';
import '../../../reviews/services/review_service.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;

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

    ref.listen(bookingStreamProvider(booking.id), (previous, next) {
      final prevBooking = previous?.value;
      final nextBooking = next.value;

      if (prevBooking != null && nextBooking != null) {
        if (prevBooking.status != BookingStatus.completed &&
            nextBooking.status == BookingStatus.completed) {
          
          final status = nextBooking.reviewStatus;
          final isSubmitted = status?['submitted'] == true;
          final isDismissed = status?['dismissed'] == true;

          if (!isSubmitted && !isDismissed) {
             WidgetsBinding.instance.addPostFrameCallback((_) {
               if (!context.mounted) return;
               
               RatingReviewBottomSheet.show(
                 context: context,
                 booking: nextBooking,
                 onSubmitReview: (review) {
                   ReviewService().submitReview(review);
                 },
                 onDismiss: () {
                   ReviewService().dismissReview(booking.id);
                 },
               );
             });
          }
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        actions: [
          IconButton(
            onPressed: () => _copyBookingId(context, currentBooking),
            icon: const Icon(Icons.copy_all_outlined),
            tooltip: 'Copy Booking ID',
          ),
          if (currentBooking.providerId != null)
            IconButton(
              onPressed: () => _openChat(context, currentBooking),
              icon: const Icon(Icons.chat_bubble_outline),
              tooltip: 'Chat with Provider',
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(bookingStreamProvider(booking.id));
          await Future<void>.delayed(const Duration(milliseconds: 250));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                children: [
                  // Status header
                  BookingStatusHeader(booking: currentBooking),
                  BookingQuickSummary(booking: currentBooking),
                  _BookingQuickActions(
                    bookingId: currentBooking.id,
                    onCopyId: () => _copyBookingId(context, currentBooking),
                    onNeedHelp: () => _handleNeedHelp(context, currentBooking),
                  ),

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
          ),
        ),
      ),
    );
  }


  Future<void> _copyBookingId(BuildContext context, Booking booking) async {
    await HomigoeHaptics.lightImpact();
    await Clipboard.setData(ClipboardData(text: booking.id));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking ID copied'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }



  Future<void> _callProvider(BuildContext context, Booking booking) async {
    await HomigoeHaptics.lightImpact();
    if (!context.mounted) return;
    await ActionHelpers.makePhoneCall(context, booking.providerPhone, errorMessage: 'No phone number available for this provider');
  }

  void _openChat(BuildContext context, Booking booking) {
    HomigoeHaptics.lightImpact();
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
    HomigoeHaptics.lightImpact();
    ActionHelpers.openMap(context, booking.address, errorMessage: 'Unable to open maps for "${booking.address}" right now.');
  }

  Future<void> _handleReschedule(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
  ) async {
    await HomigoeHaptics.lightImpact();
    if (!context.mounted) return;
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

    final String formattedSlot = FormatUtils.formatTime(newSchedule);
    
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
          content: Text('Booking rescheduled to ${FormatUtils.formatDateTime(newSchedule)}'),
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
    HomigoeHaptics.lightImpact();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.cancel_outlined, color: colorScheme.error, size: 22),
            const SizedBox(width: 8),
            const Text('Cancel Booking'),
          ],
        ),
        content: const Text(
          'Are you sure you want to cancel this booking? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('No, Keep It'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogCtx).pop();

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
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _handleNeedHelp(BuildContext context, Booking booking) {
    HomigoeHaptics.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HelpCenterScreen(),
        transitionsBuilder: (_, a, __, c) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: c,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }
}

class _BookingQuickActions extends StatelessWidget {
  const _BookingQuickActions({
    required this.bookingId,
    required this.onCopyId,
    required this.onNeedHelp,
  });

  final String bookingId;
  final VoidCallback onCopyId;
  final VoidCallback onNeedHelp;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isNarrow = constraints.maxWidth < 360;
          final double itemWidth = isNarrow
              ? constraints.maxWidth
              : (constraints.maxWidth - 12) / 2;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: itemWidth,
                child: OutlinedButton.icon(
                  onPressed: onCopyId,
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy booking ID'),
                ),
              ),
              SizedBox(
                width: itemWidth,
                child: OutlinedButton.icon(
                  onPressed: onNeedHelp,
                  icon: const Icon(Icons.support_agent_rounded),
                  label: const Text('Get help'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  'ID: $bookingId',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          );
        },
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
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
