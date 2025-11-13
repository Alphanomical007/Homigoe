import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../domain/models/main_category.dart';
import '../pages/sub_categories_wrapper.dart';

/// Enhanced modern category card with glassmorphism effect
class EnhancedCategoryCard extends StatefulWidget {
  final MainCategory category;
  final int index;

  const EnhancedCategoryCard({
    super.key,
    required this.category,
    required this.index,
  });

  @override
  State<EnhancedCategoryCard> createState() => _EnhancedCategoryCardState();
}

class _EnhancedCategoryCardState extends State<EnhancedCategoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  void _openSubCategories(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubCategoriesWrapper(mainCategory: widget.category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Generate gradient based on category
    final gradientColors = _getGradientColors(colorScheme);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: () => _openSubCategories(context),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.95).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: gradientColors[0].withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: gradientColors[1].withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Animated gradient background
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradientColors,
                  ),
                ),
              ),

              // Glassmorphism overlay
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.1),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Icon with circular background
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.2),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        widget.category.icon,
                        size: 28,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),

                    SizedBox(height: AppSpacing.md),

                    // Category name
                    Flexible(
                      child: Text(
                        widget.category.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.sm),

                    // Service count badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${widget.category.subCategories.length} services',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.sm),

                    // Arrow indicator
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),

              // Shimmer effect on tap
              if (_controller.value > 0)
                Positioned.fill(
                  child: Opacity(
                    opacity: _controller.value * 0.3,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        color: Colors.white.withValues(alpha: 0.1),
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

  List<Color> _getGradientColors(ColorScheme colorScheme) {
    // Different gradients for different categories
    final hash = widget.category.id.hashCode;
    final colorIndex = hash % 5;

    switch (colorIndex) {
      case 0:
        return [
          Color.lerp(colorScheme.primary, Colors.blue, 0.2)!,
          Color.lerp(colorScheme.primary, Colors.cyan, 0.3)!,
        ];
      case 1:
        return [
          Color.lerp(colorScheme.primary, Colors.purple, 0.2)!,
          Color.lerp(colorScheme.primary, Colors.pink, 0.3)!,
        ];
      case 2:
        return [
          Color.lerp(colorScheme.primary, Colors.orange, 0.2)!,
          Color.lerp(colorScheme.primary, Colors.red, 0.2)!,
        ];
      case 3:
        return [
          Color.lerp(colorScheme.primary, Colors.green, 0.2)!,
          Color.lerp(colorScheme.primary, Colors.teal, 0.2)!,
        ];
      default:
        return [
          Color.lerp(colorScheme.primary, Colors.indigo, 0.2)!,
          Color.lerp(colorScheme.primary, Colors.blue, 0.2)!,
        ];
    }
  }
}
