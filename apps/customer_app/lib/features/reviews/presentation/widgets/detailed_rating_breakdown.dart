import 'package:flutter/material.dart';
import 'package:customer_app/features/reviews/models/review.dart';

/// Widget to display detailed rating breakdown with categories
class DetailedRatingBreakdown extends StatelessWidget {
  final Review review;
  final bool showTitle;

  const DetailedRatingBreakdown({
    super.key,
    required this.review,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!review.hasDetailedRatings) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) ...[
          Text(
            'Rating Breakdown',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
        ],
        if (review.qualityRating != null)
          _buildRatingCategory(
            context,
            icon: Icons.star,
            label: 'Quality of Work',
            rating: review.qualityRating!,
          ),
        if (review.punctualityRating != null)
          _buildRatingCategory(
            context,
            icon: Icons.access_time,
            label: 'Punctuality',
            rating: review.punctualityRating!,
          ),
        if (review.communicationRating != null)
          _buildRatingCategory(
            context,
            icon: Icons.chat_bubble_outline,
            label: 'Communication',
            rating: review.communicationRating!,
          ),
        if (review.professionalismRating != null)
          _buildRatingCategory(
            context,
            icon: Icons.business_center,
            label: 'Professionalism',
            rating: review.professionalismRating!,
          ),
        if (review.valueForMoneyRating != null)
          _buildRatingCategory(
            context,
            icon: Icons.currency_rupee_rounded,
            label: 'Value for Money',
            rating: review.valueForMoneyRating!,
          ),
        if (review.detailedRatingsAverage != null) ...[
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Average Rating',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Row(
                children: [
                  Text(
                    review.detailedRatingsAverage!.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _getRatingColor(review.detailedRatingsAverage!),
                        ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.star,
                    color: _getRatingColor(review.detailedRatingsAverage!),
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildRatingCategory(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int rating,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: rating / 5.0,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getRatingColor(rating.toDouble()),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 32,
                      child: Row(
                        children: [
                          Text(
                            rating.toString(),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: _getRatingColor(rating.toDouble()),
                                ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.star,
                            size: 14,
                            color: _getRatingColor(rating.toDouble()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRatingColor(double rating) {
    if (rating >= 4.5) {
      return Colors.green;
    } else if (rating >= 3.5) {
      return Colors.lightGreen;
    } else if (rating >= 2.5) {
      return Colors.orange;
    } else if (rating >= 1.5) {
      return Colors.deepOrange;
    } else {
      return Colors.red;
    }
  }
}
