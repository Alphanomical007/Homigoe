import 'package:flutter/material.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
import '../../../bookings/models/booking.dart';
import '../../models/review.dart';
import '../widgets/star_rating.dart';

/// Rating and review modal bottom sheet
class RatingReviewBottomSheet extends StatefulWidget {
  final Booking booking;
  final Function(Review) onSubmitReview;

  const RatingReviewBottomSheet({
    super.key,
    required this.booking,
    required this.onSubmitReview,
  });

  /// Show the rating modal
  static Future<void> show({
    required BuildContext context,
    required Booking booking,
    required Function(Review) onSubmitReview,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RatingReviewBottomSheet(
        booking: booking,
        onSubmitReview: onSubmitReview,
      ),
    );
  }

  @override
  State<RatingReviewBottomSheet> createState() =>
      _RatingReviewBottomSheetState();
}

class _RatingReviewBottomSheetState extends State<RatingReviewBottomSheet>
    with SingleTickerProviderStateMixin {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();

  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  int _rating = 5;
  bool _isSubmitting = false;
  bool _showCommentField = false;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Start animation
    _animationController.forward();

    // Show comment field after rating animation
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _showCommentField = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onRatingChanged(int rating) {
    setState(() {
      _rating = rating;
    });

    // Haptic feedback
    // HapticFeedback.selectionClick();
  }

  Future<void> _submitReview() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    // Create review
    final review = Review(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      bookingId: widget.booking.id,
      customerId: widget.booking.userId,
      providerId: widget.booking.providerId ?? 'provider_${widget.booking.id}',
      providerName: widget.booking.providerName ?? 'Service Provider',
      serviceName: widget.booking.serviceName,
      rating: _rating,
      comment: _commentController.text.trim().isEmpty
          ? null
          : _commentController.text.trim(),
      createdAt: DateTime.now(),
    );

    // Capture context before async operations
    final navigator = Navigator.of(context);

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    // Close sheet with animation and submit
    await _animationController.reverse();
    widget.onSubmitReview(review);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            0,
            MediaQuery.of(context).size.height * _slideAnimation.value,
          ),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: SafeArea(
              top: false,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: const BoxDecoration(
                    color: DesignTokens.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(DesignTokens.radiusXl),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Handle bar
                          Container(
                            margin: const EdgeInsets.only(top: DesignTokens.spacing12),
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: DesignTokens.textMedium.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.spacing24),

                          // Header
                          _buildHeader(),

                          const SizedBox(height: 32),

                          // Provider info
                          _buildProviderInfo(),

                          const SizedBox(height: 32),

                          // Rating section
                          _buildRatingSection(),

                          const SizedBox(height: 32),

                          // Comment section
                          if (_showCommentField) _buildCommentSection(),

                          const SizedBox(height: 32),

                          // Action buttons
                          _buildActionButtons(),

                          const SizedBox(height: DesignTokens.spacing24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  DesignTokens.primary,
                  DesignTokens.primary.withValues(alpha: 1.0),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.rate_review,
              color: Colors.white,
              size: 30,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Rate Your Experience',
            style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            'How was your ${widget.booking.serviceName} service?',
            style: DesignTokens.bodyMedium.copyWith(
              color: DesignTokens.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProviderInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing24),
      padding: const EdgeInsets.all(DesignTokens.spacing20),
      decoration: BoxDecoration(
        color: DesignTokens.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        border: Border.all(color: DesignTokens.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          // Provider photo
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: DesignTokens.primary.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: widget.booking.providerPhoto != null
                ? ClipOval(
                    child: Image.network(
                      widget.booking.providerPhoto!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildProviderAvatar();
                      },
                    ),
                  )
                : _buildProviderAvatar(),
          ),

          const SizedBox(width: 16),

          // Provider details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.booking.providerName ?? 'Service Provider',
                  style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 4),

                if (widget.booking.providerRating != null) ...[
                  DisplayStarRating(
                    rating: widget.booking.providerRating!,
                    showRating: true,
                    size: 16,
                    textStyle: DesignTokens.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 4),
                ],

                Text(
                  'Service Provider',
                  style: DesignTokens.bodyMedium.copyWith(
                    color: DesignTokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProviderAvatar() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: DesignTokens.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, color: DesignTokens.primary, size: 30),
    );
  }

  Widget _buildRatingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            'Rate the service quality',
            style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 16),

          // Star rating
          StarRating(
            rating: _rating,
            onRatingChanged: _onRatingChanged,
            size: 40,
            activeColor: Colors.amber[600]!,
            inactiveColor: DesignTokens.textDisabled,
          ),

          const SizedBox(height: 12),

          // Rating description
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              _getRatingDescription(_rating),
              key: ValueKey(_rating),
              style: DesignTokens.bodyMedium.copyWith(
                color: _getRatingColor(_rating),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentSection() {
    return AnimatedSlide(
      offset: _showCommentField ? Offset.zero : const Offset(0, 0.3),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: _showCommentField ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Leave a comment (optional)',
                style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: DesignTokens.background,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  border: Border.all(
                    color: _commentFocusNode.hasFocus
                        ? DesignTokens.primary.withValues(alpha: 0.5)
                        : DesignTokens.borderSubtle,
                  ),
                ),
                child: TextField(
                  controller: _commentController,
                  focusNode: _commentFocusNode,
                  maxLines: 4,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  style: DesignTokens.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Share your experience with other customers...',
                    hintStyle: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.textMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(DesignTokens.spacing16),
                    counterStyle: DesignTokens.caption.copyWith(
                      color: DesignTokens.textMuted,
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

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Submit button
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              onPressed: _isSubmitting ? null : _submitReview,
              text: 'Submit Review',
              isLoading: _isSubmitting,
            ),
          ),

          const SizedBox(height: 12),

          // Skip button
          TextButton(
            onPressed: _isSubmitting ? null : _skipReview,
            style: TextButton.styleFrom(
              foregroundColor: DesignTokens.textMuted,
              padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacing12),
            ),
            child: Text(
              'Skip for now',
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _skipReview() {
    Navigator.of(context).pop();
  }

  String _getRatingDescription(int rating) {
    switch (rating) {
      case 1:
        return 'Poor - Needs improvement';
      case 2:
        return 'Fair - Below expectations';
      case 3:
        return 'Good - Met expectations';
      case 4:
        return 'Very Good - Above expectations';
      case 5:
        return 'Excellent - Outstanding service!';
      default:
        return 'Rate the service';
    }
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 1:
      case 2:
        return Colors.red[600]!;
      case 3:
        return Colors.orange[600]!;
      case 4:
      case 5:
        return Colors.green[600]!;
      default:
        return DesignTokens.textMuted;
    }
  }
}
