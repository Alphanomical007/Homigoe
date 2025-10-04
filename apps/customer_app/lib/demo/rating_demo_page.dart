import 'package:flutter/material.dart';
import '../../features/bookings/models/booking.dart';
import '../../features/reviews/presentation/widgets/rating_review_bottom_sheet.dart';
import '../../features/reviews/services/review_service.dart';
import '../../features/reviews/models/review.dart';
import '../../core/constants/app_colors.dart';
import '../../shared/theme/app_text_styles.dart';

/// Demo page to test the rating system
class RatingDemoPage extends StatefulWidget {
  const RatingDemoPage({super.key});

  @override
  State<RatingDemoPage> createState() => _RatingDemoPageState();
}

class _RatingDemoPageState extends State<RatingDemoPage> {
  final ReviewService _reviewService = ReviewService();
  late List<Review> _submittedReviews;

  @override
  void initState() {
    super.initState();
    _submittedReviews = [];
  }

  // Demo booking data
  final Booking _demoBooking = Booking(
    id: 'demo_booking_123',
    userId: 'demo_user_123',
    serviceName: 'AC Service & Repair',
    serviceDescription: 'Complete AC maintenance and cleaning',
    serviceIcon: 'ac',
    scheduledDate: DateTime.now().subtract(const Duration(days: 1)),
    timeSlot: '10:00 AM - 11:00 AM',
    address: '123, MG Road, Bangalore, Karnataka 560001',
    currency: 'INR',
    price: 999.0,
    status: BookingStatus.completed,
    providerName: 'Rajesh Kumar',
    providerPhoto: 'https://i.pravatar.cc/150?img=1',
    providerRating: 4.8,
    providerPhone: '+91 98765 43210',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    updatedAt: DateTime.now().subtract(const Duration(days: 1)),
  );

  void _showRatingModal() {
    RatingReviewBottomSheet.show(
      context: context,
      booking: _demoBooking,
      onSubmitReview: _onReviewSubmitted,
    );
  }

  void _onReviewSubmitted(Review review) async {
    await _reviewService.submitReview(review);
    setState(() {
      _submittedReviews = [review, ..._submittedReviews];
    });
  }

  void _clearReviews() {
    _reviewService.clearAllReviews();
    setState(() {
      _submittedReviews.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasReviewed = _reviewService.hasBookingBeenReviewed(_demoBooking.id);
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Rating System Demo',
          style: AppTextStyles.h5.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.border,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Demo booking card
            _buildDemoBookingCard(),
            
            const SizedBox(height: 24),
            
            // Action buttons
            _buildActionButtons(hasReviewed),
            
            const SizedBox(height: 32),
            
            // Reviews section
            if (_submittedReviews.isNotEmpty) _buildReviewsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoBookingCard() {
    return Card(
      elevation: 2,
      shadowColor: AppColors.primary.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.ac_unit,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                
                const SizedBox(width: 16),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _demoBooking.serviceName,
                        style: AppTextStyles.h6.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'COMPLETED',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.green[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                Text(
                  '₹${_demoBooking.price.toStringAsFixed(0)}',
                  style: AppTextStyles.h6.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Provider info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.1),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(_demoBooking.providerPhoto!),
                    onBackgroundImageError: (_, __) {},
                    child: _demoBooking.providerPhoto == null
                        ? Icon(Icons.person, color: AppColors.primary)
                        : null,
                  ),
                  
                  const SizedBox(width: 12),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _demoBooking.providerName!,
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        
                        const SizedBox(height: 2),
                        
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _demoBooking.providerRating!.toStringAsFixed(1),
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(bool hasReviewed) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: hasReviewed ? null : _showRatingModal,
            style: ElevatedButton.styleFrom(
              backgroundColor: hasReviewed ? Colors.grey : AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            icon: Icon(hasReviewed ? Icons.check_circle : Icons.star_rate),
            label: Text(
              hasReviewed ? 'Review Submitted' : 'Rate & Review Service',
              style: AppTextStyles.buttonLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        if (_submittedReviews.isNotEmpty) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _clearReviews,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red[600],
                side: BorderSide(color: Colors.red[600]!),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.delete_outline),
              label: Text(
                'Clear Reviews (Reset Demo)',
                style: AppTextStyles.buttonMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Submitted Reviews',
          style: AppTextStyles.h5.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: 16),
        
        ...(_submittedReviews.map((review) => _buildReviewCard(review)).toList()),
      ],
    );
  }

  Widget _buildReviewCard(Review review) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ...List.generate(5, (index) {
                  return Icon(
                    Icons.star,
                    size: 20,
                    color: index < review.rating
                        ? Colors.amber[600]
                        : Colors.grey[300],
                  );
                }),
                
                const SizedBox(width: 12),
                
                Text(
                  '${review.rating}/5',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            
            if (review.comment != null) ...[
              const SizedBox(height: 12),
              
              Text(
                review.comment!,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            
            const SizedBox(height: 12),
            
            Text(
              'Submitted on ${review.formattedDate}',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}