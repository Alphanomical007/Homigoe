import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Interactive 5-star rating widget
class StarRating extends StatefulWidget {
  final int rating;
  final int maxRating;
  final double size;
  final Color activeColor;
  final Color inactiveColor;
  final Function(int) onRatingChanged;
  final bool allowHalfRating;
  final bool isReadOnly;

  const StarRating({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.maxRating = 5,
    this.size = 32.0,
    this.activeColor = Colors.amber,
    this.inactiveColor = Colors.grey,
    this.allowHalfRating = false,
    this.isReadOnly = false,
  });

  @override
  State<StarRating> createState() => _StarRatingState();
}

class _StarRatingState extends State<StarRating>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  int _currentRating = 0;
  int _hoverRating = 0;

  @override
  void initState() {
    super.initState();
    _currentRating = widget.rating;
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(StarRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rating != widget.rating) {
      setState(() {
        _currentRating = widget.rating;
      });
    }
  }

  void _onStarTapped(int starIndex) {
    if (widget.isReadOnly) return;
    
    setState(() {
      _currentRating = starIndex;
    });
    
    widget.onRatingChanged(starIndex);
    
    // Animate the tapped star
    _animationController.forward().then((_) {
      _animationController.reverse();
    });
  }

  void _onStarHover(int starIndex) {
    if (widget.isReadOnly) return;
    
    setState(() {
      _hoverRating = starIndex;
    });
  }

  void _onHoverExit() {
    if (widget.isReadOnly) return;
    
    setState(() {
      _hoverRating = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.maxRating, (index) {
        final starIndex = index + 1;
        final isActive = starIndex <= (_hoverRating > 0 ? _hoverRating : _currentRating);
        
        return GestureDetector(
          onTap: widget.isReadOnly ? null : () => _onStarTapped(starIndex),
          child: MouseRegion(
            onEnter: (_) => _onStarHover(starIndex),
            onExit: (_) => _onHoverExit(),
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                final scale = starIndex == _currentRating ? _scaleAnimation.value : 1.0;
                
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      isActive ? Icons.star : Icons.star_border,
                      size: widget.size,
                      color: isActive 
                          ? widget.activeColor
                          : widget.inactiveColor.withValues(alpha: 0.3),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      }),
    );
  }
}

/// Display-only star rating widget
class DisplayStarRating extends StatelessWidget {
  final double rating;
  final int maxRating;
  final double size;
  final Color activeColor;
  final Color inactiveColor;
  final bool showRating;
  final TextStyle? textStyle;

  const DisplayStarRating({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.size = 16.0,
    this.activeColor = Colors.amber,
    this.inactiveColor = Colors.grey,
    this.showRating = false,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(maxRating, (index) {
          final starValue = index + 1;
          final isFullStar = rating >= starValue;
          final isHalfStar = rating >= starValue - 0.5 && rating < starValue;
          
          return Icon(
            isFullStar 
                ? Icons.star
                : isHalfStar 
                    ? Icons.star_half
                    : Icons.star_border,
            size: size,
            color: (isFullStar || isHalfStar)
                ? activeColor
                : inactiveColor.withValues(alpha: 0.3),
          );
        }),
        
        if (showRating) ...[
          const SizedBox(width: 8),
          Text(
            rating.toStringAsFixed(1),
            style: textStyle ?? TextStyle(
              fontSize: size * 0.8,
              fontWeight: FontWeight.w500,
              color: DesignTokens.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}