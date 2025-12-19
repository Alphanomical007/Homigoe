import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../bookings/data/booking_repository.dart';
import '../../../bookings/models/booking.dart';
import '../../services/review_service.dart';
import 'rating_review_bottom_sheet.dart';

/// Manages the display of review prompts for completed bookings.
/// Wraps the application shell to ensure prompts can appear globally.
class ReviewPromptManager extends ConsumerStatefulWidget {
  final Widget child;

  const ReviewPromptManager({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<ReviewPromptManager> createState() => _ReviewPromptManagerState();
}

class _ReviewPromptManagerState extends ConsumerState<ReviewPromptManager> {
  // Prevent multiple sheets from stacking
  bool _isSheetOpen = false;

  // Track prompted booking IDs in this session to avoid loop if dismiss fails slightly
  final Set<String> _sessionPromptedIds = {};

  @override
  Widget build(BuildContext context) {
    // Listen to bookings stream for changes
    ref.listen(userBookingsProvider, (previous, next) {
      next.whenData((bookings) {
        _checkForReviewableBookings(bookings);
      });
    });

    return widget.child;
  }

  void _checkForReviewableBookings(List<Booking> bookings) {
    if (_isSheetOpen) return;

    // Find the most relevant booking to review
    // Criteria: Completed, Not Submitted, Not Dismissed
    try {
      final reviewableBooking = bookings.firstWhere((booking) {
        if (booking.status != BookingStatus.completed) return false;
        
        // Skip if we already prompted this session (optional, but good for safety)
        if (_sessionPromptedIds.contains(booking.id)) return false;

        final status = booking.reviewStatus;
        if (status == null) return true; // No status means not reviewed/dismissed

        final isSubmitted = status['submitted'] == true;
        final isDismissed = status['dismissed'] == true;

        return !isSubmitted && !isDismissed;
      });

      // If found, show sheet
      _showReviewSheet(reviewableBooking);
    } catch (e) {
      // No matching elements found - do nothing
    }
  }

  Future<void> _showReviewSheet(Booking booking) async {
    if (_isSheetOpen) return;
    
    // Mark as pending show to prevent race conditions
    _isSheetOpen = true;
    _sessionPromptedIds.add(booking.id);

    // Schedule post frame to ensure context is valid
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _isSheetOpen = false;
        return;
      }

      try {
        await RatingReviewBottomSheet.show(
          context: context,
          booking: booking,
          onSubmitReview: (review) async {
            try {
              await ReviewService().submitReview(review);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Thanks for your review!')),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error submitting review: $e')),
                );
              }
            }
          },
          onDismiss: () async {
            try {
              await ReviewService().dismissReview(booking.id);
            } catch (e) {
              // Silent failure on dismiss
            }
          },
        );
      } finally {
        if (mounted) {
          _isSheetOpen = false;
        }
      }
    });
  }
}
