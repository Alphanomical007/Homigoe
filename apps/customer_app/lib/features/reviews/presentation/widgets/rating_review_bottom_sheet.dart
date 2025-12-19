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
  final VoidCallback? onDismiss;

  const RatingReviewBottomSheet({
    super.key,
    required this.booking,
    required this.onSubmitReview,
    this.onDismiss,
  });

  /// Show the rating modal
  static Future<void> show({
    required BuildContext context,
    required Booking booking,
    required Function(Review) onSubmitReview,
    VoidCallback? onDismiss,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RatingReviewBottomSheet(
        booking: booking,
        onSubmitReview: onSubmitReview,
        onDismiss: onDismiss,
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
  bool _showDetailedRatings = false;
  
  // Detailed ratings (optional)
  int? _qualityRating;
  int? _punctualityRating;
  int? _communicationRating;
  int? _professionalismRating;
  int? _valueForMoneyRating;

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
      // Include detailed ratings if provided
      qualityRating: _qualityRating,
      punctualityRating: _punctualityRating,
      communicationRating: _communicationRating,
      professionalismRating: _professionalismRating,
      valueForMoneyRating: _valueForMoneyRating,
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

                          const SizedBox(height: 24),

                          // Detailed ratings toggle
                          _buildDetailedRatingsToggle(),

                          // Detailed ratings section
                          if (_showDetailedRatings) ...[
                            const SizedBox(height: 24),
                            _buildDetailedRatingsSection(),
                          ],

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
            'Overall Rating',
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

  Widget _buildDetailedRatingsToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: InkWell(
        onTap: () {
          setState(() {
            _showDetailedRatings = !_showDetailedRatings;
          });
        },
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: DesignTokens.background,
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            border: Border.all(
              color: DesignTokens.borderSubtle,
            ),
          ),
          child: Row(
            children: [
              Icon(
                _showDetailedRatings ? Icons.expand_less : Icons.expand_more,
                color: DesignTokens.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _showDetailedRatings
                      ? 'Hide detailed ratings'
                      : 'Add detailed ratings (optional)',
                  style: DesignTokens.bodyMedium.copyWith(
                    color: DesignTokens.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (_qualityRating != null ||
                  _punctualityRating != null ||
                  _communicationRating != null ||
                  _professionalismRating != null ||
                  _valueForMoneyRating != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: DesignTokens.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${[_qualityRating, _punctualityRating, _communicationRating, _professionalismRating, _valueForMoneyRating].whereType<int>().length}',
                    style: DesignTokens.caption.copyWith(
                      color: DesignTokens.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailedRatingsSection() {
    return AnimatedSlide(
      offset: _showDetailedRatings ? Offset.zero : const Offset(0, -0.3),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: _showDetailedRatings ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
              border: Border.all(color: DesignTokens.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rate specific aspects',
                  style: DesignTokens.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Help others know more about your experience',
                  style: DesignTokens.caption.copyWith(
                    color: DesignTokens.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                _buildDetailedRatingRow(
                  icon: Icons.star,
                  label: 'Quality of Work',
                  rating: _qualityRating,
                  onRatingChanged: (rating) {
                    setState(() {
                      _qualityRating = rating;
                    });
                  },
                ),
                const SizedBox(height: 16),
                _buildDetailedRatingRow(
                  icon: Icons.access_time,
                  label: 'Punctuality',
                  rating: _punctualityRating,
                  onRatingChanged: (rating) {
                    setState(() {
                      _punctualityRating = rating;
                    });
                  },
                ),
                const SizedBox(height: 16),
                _buildDetailedRatingRow(
                  icon: Icons.chat_bubble_outline,
                  label: 'Communication',
                  rating: _communicationRating,
                  onRatingChanged: (rating) {
                    setState(() {
                      _communicationRating = rating;
                    });
                  },
                ),
                const SizedBox(height: 16),
                _buildDetailedRatingRow(
                  icon: Icons.business_center,
                  label: 'Professionalism',
                  rating: _professionalismRating,
                  onRatingChanged: (rating) {
                    setState(() {
                      _professionalismRating = rating;
                    });
                  },
                ),
                const SizedBox(height: 16),
                _buildDetailedRatingRow(
                  icon: Icons.currency_rupee_rounded,
                  label: 'Value for Money',
                  rating: _valueForMoneyRating,
                  onRatingChanged: (rating) {
                    setState(() {
                      _valueForMoneyRating = rating;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailedRatingRow({
    required IconData icon,
    required String label,
    required int? rating,
    required Function(int?) onRatingChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: DesignTokens.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: DesignTokens.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (rating != null)
              TextButton(
                onPressed: () => onRatingChanged(null),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Clear',
                  style: DesignTokens.caption.copyWith(
                    color: DesignTokens.textMuted,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: List.generate(5, (index) {
            final starValue = index + 1;
            final isSelected = rating != null && rating >= starValue;
            return GestureDetector(
              onTap: () {
                onRatingChanged(starValue);
              },
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(
                  isSelected ? Icons.star : Icons.star_border,
                  color: isSelected
                      ? Colors.amber[600]
                      : DesignTokens.textDisabled,
                  size: 32,
                ),
              ),
            );
          }),
        ),
      ],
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
    widget.onDismiss?.call();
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
