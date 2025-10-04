import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../chat/presentation/pages/chat_room_page.dart';
import '../../../chat/models/chat_message.dart';
import '../../../reviews/presentation/widgets/rating_review_bottom_sheet.dart';
import '../../../reviews/services/review_service.dart';
import '../../../reviews/models/review.dart';
import '../widgets/enhanced_booking_card.dart';
import '../widgets/filter_tabs.dart';
import '../../models/booking.dart';
import '../../data/booking_repository.dart';
import 'booking_detail_screen.dart';

/// My Bookings screen with filter tabs and rich booking cards
class MyBookingsPage extends ConsumerStatefulWidget {
  const MyBookingsPage({super.key});

  @override
  ConsumerState<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends ConsumerState<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Set<String> _reviewPromptedBookings = <String>{};

  // Services
  final ReviewService _reviewService = ReviewService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Booking> _filteredBookings(List<Booking> allBookings) {
    if (_tabController.index == 0) {
      return allBookings
          .where((booking) => booking.isUpcoming)
          .toList()
        ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    }
    return allBookings
        .where((booking) => booking.isPast)
        .toList()
      ..sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
  }

  @override
  Widget build(BuildContext context) {
    final bookingsState = ref.watch(userBookingsProvider);

  bookingsState.whenData(_checkForUnratedBookings);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: bookingsState.when(
        data: (bookings) => Column(
          children: [
            FilterTabs(
              tabController: _tabController,
              onTabChanged: (index) => setState(() {}),
            ),
            Expanded(child: _buildBookingsList(bookings)),
          ],
        ),
        loading: () => Column(
          children: [
            FilterTabs(
              tabController: _tabController,
              onTabChanged: (index) => setState(() {}),
            ),
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
        error: (error, stackTrace) => _buildErrorState(error),
      ),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      title: Text(
        'My Bookings',
        style: AppTextStyles.h3.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: false,
      actions: [
        IconButton(
          icon: Icon(
            Icons.search,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            // TODO: Implement search functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Search functionality coming soon!'),
              ),
            );
          },
        ),
        IconButton(
          icon: Icon(
            Icons.filter_list,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            // TODO: Implement filter options
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Filter options coming soon!'),
              ),
            );
          },
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.border,
        ),
      ),
    );
  }

  /// Build the bookings list
  Widget _buildBookingsList(List<Booking> allBookings) {
    final bookings = _filteredBookings(allBookings);
    
    if (bookings.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        ref.invalidate(userBookingsProvider);
        await ref.read(userBookingsProvider.future);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: EnhancedBookingCard(
              booking: booking,
              onTap: () => _handleViewDetails(booking),
              onCall: booking.providerPhone != null ? () => _handleCall(booking) : null,
              onChat: booking.providerId != null ? () => _handleChat(booking) : null,
              onReschedule: booking.isUpcoming ? () => _handleReschedule(booking) : null,
              onNeedHelp: () => _handleNeedHelp(booking),
              onRate: booking.status == BookingStatus.completed ? () => _handleRate(booking) : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 56, color: AppColors.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text(
              'Unable to load your bookings',
              style: AppTextStyles.h5.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(userBookingsProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState() {
    final isUpcoming = _tabController.index == 0;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUpcoming ? Icons.event_available : Icons.history,
              size: 80,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            
            const SizedBox(height: 24),
            
            Text(
              isUpcoming ? 'No Upcoming Bookings' : 'No Past Bookings',
              style: AppTextStyles.h4.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: 12),
            
            Text(
              isUpcoming
                  ? 'Book a service to see your upcoming appointments here'
                  : 'Your completed bookings will appear here',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            
            if (isUpcoming) ...[
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: () {
                  // Navigate back to home to book a service
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Book a Service',
                  style: AppTextStyles.buttonMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Handle reschedule action
  void _handleReschedule(Booking booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Booking'),
        content: Text('Reschedule ${booking.serviceName} appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Navigate to reschedule flow
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reschedule functionality coming soon!'),
                ),
              );
            },
            child: const Text('Reschedule'),
          ),
        ],
      ),
    );
  }

  /// Handle chat action
  void _handleChat(Booking booking) {
    if (booking.providerId == null || booking.providerName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Provider information not available'),
        ),
      );
      return;
    }

    final args = ChatRoomPageArgs(
      jobId: booking.id,
      jobTitle: booking.serviceName,
      otherUserId: booking.providerId!,
      otherUserName: booking.providerName!,
      otherUserRole: ChatParticipantRole.provider,
      otherUserAvatar: booking.providerPhoto,
      otherUserPhone: booking.providerPhone,
      otherUserRating: booking.providerRating,
      serviceIcon: booking.serviceIconData,
      currentUserRole: ChatParticipantRole.customer,
    );

    Navigator.of(context).pushNamed(RouteConstants.chatRoom, arguments: args);
  }

  /// Handle view details action
  void _handleViewDetails(Booking booking) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BookingDetailScreen(booking: booking),
      ),
    );
  }

  /// Handle call action
  void _handleCall(Booking booking) {
    if (booking.providerPhone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Provider phone number not available'),
        ),
      );
      return;
    }

    // Show dialog with phone number
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Call Provider'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${booking.providerName ?? "Provider"}'),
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
        ],
      ),
    );
  }

  /// Handle need help action
  void _handleNeedHelp(Booking booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Help center coming soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Handle rate action
  void _handleRate(Booking booking) {
    RatingReviewBottomSheet.show(
      context: context,
      booking: booking,
      onSubmitReview: (review) => _onReviewSubmitted(review),
    );
  }

  /// Handle review submission
  void _onReviewSubmitted(Review review) async {
    try {
      await _reviewService.submitReview(review);
      
      // Show success message is already handled in the bottom sheet
      // Optionally refresh the bookings to update any UI
      setState(() {});
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit review: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  /// Check and show rating modal for unrated completed bookings
  void _checkForUnratedBookings(List<Booking> bookings) {
    final completedBookings = bookings.where(
      (booking) => booking.status == BookingStatus.completed,
    );

    for (final booking in completedBookings) {
      if (_reviewPromptedBookings.contains(booking.id)) continue;
      if (_reviewService.hasBookingBeenReviewed(booking.id)) continue;

      _reviewPromptedBookings.add(booking.id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        RatingReviewBottomSheet.show(
          context: context,
          booking: booking,
          onSubmitReview: (review) => _onReviewSubmitted(review),
        );
      });
      break;
    }
  }
}