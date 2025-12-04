import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Rating display widget with stars and count
class EnhancedRatingBar extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final double size;
  final VoidCallback? onTap;

  const EnhancedRatingBar({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.size = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(5, (index) {
            final fillPercentage = (rating - index).clamp(0, 1).toDouble();
            return Stack(
              children: [
                Icon(
                  Icons.star,
                  size: size,
                  color: Colors.grey[300],
                ),
                ClipRect(
                  clipper: _PartialClip(fillPercentage),
                  child: Icon(
                    Icons.star,
                    size: size,
                    color: Colors.amber,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(width: 6),
          Text(
            '$rating',
            style: GoogleFonts.poppins(
              fontSize: size * 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '($reviewCount)',
            style: GoogleFonts.poppins(
              fontSize: size * 0.6,
              fontWeight: FontWeight.w400,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

/// Partial clip widget for fractional star ratings
class _PartialClip extends CustomClipper<Rect> {
  final double percent;

  _PartialClip(this.percent);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * percent, size.height);
  }

  @override
  bool shouldReclip(_PartialClip oldClipper) {
    return oldClipper.percent != percent;
  }
}

/// Interactive rating bar widget
class InteractiveRatingBar extends StatelessWidget {
  final int rating;
  final VoidCallback onRatingChanged;
  final int maxRating;
  final double iconSize;
  final Color activeColor;
  final Color inactiveColor;

  const InteractiveRatingBar({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.maxRating = 5,
    this.iconSize = 32,
    this.activeColor = Colors.amber,
    this.inactiveColor = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        maxRating,
        (index) => GestureDetector(
          onTap: () => onRatingChanged(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
              size: iconSize,
              color: index < rating ? activeColor : inactiveColor,
            ),
          ),
        ),
      ),
    );
  }
}
