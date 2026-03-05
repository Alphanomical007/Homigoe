import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/models/promotional_banner.dart';
import '../../data/repositories/promotions_repository.dart';

class ParallaxBannerCarousel extends ConsumerStatefulWidget {
  // Callback logic stays similar effectively
  final Function(PromotionalBanner) onBannerTap;

  const ParallaxBannerCarousel({
    super.key,
    required this.onBannerTap,
  });

  @override
  ConsumerState<ParallaxBannerCarousel> createState() => _ParallaxBannerCarouselState();
}

class _ParallaxBannerCarouselState extends ConsumerState<ParallaxBannerCarousel> {
  late PageController _pageController;
  int _currentIndex = 0;
  // Parallax factory
  double _pageOffset = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.92);
    _pageController.addListener(() {
      setState(() {
        _pageOffset = _pageController.page ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(activePromotionsProvider);

    return bannersAsync.when(
      data: (banners) {
        // Fallback if empty (Phase 3 requirement said zero demo logic generally, but we can't show nothing if DB is empty for first run)
        // We will adhere to "ZERO demo logic" for the main app, but for banners, if none exist, we just don't show the widget.
        // Strict production mode: No local fallbacks.
        final displayBanners = banners;
            
        if (displayBanners.isEmpty) return const SizedBox.shrink();

        return Column(
          children: [
             SizedBox(
               height: 180, // High quality banner height
               child: PageView.builder(
                 controller: _pageController,
                 physics: const BouncingScrollPhysics(),
                 onPageChanged: (index) {
                   setState(() {
                     _currentIndex = index;
                   });
                 },
                 itemCount: displayBanners.length,
                 itemBuilder: (context, index) {
                   return _buildParallaxItem(displayBanners[index], index);
                 },
               ),
             ),
             // Indicators
             if (displayBanners.length > 1)
               Padding(
                 padding: EdgeInsets.only(top: AppSpacing.sm),
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: List.generate(displayBanners.length, (index) {
                     final isSelected = _currentIndex == index;
                     return AnimatedContainer(
                       duration: const Duration(milliseconds: 300),
                       margin: const EdgeInsets.symmetric(horizontal: 4),
                       width: isSelected ? 24 : 8,
                       height: 8,
                       decoration: BoxDecoration(
                         color: isSelected 
                            ? Theme.of(context).colorScheme.primary 
                            : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                         borderRadius: BorderRadius.circular(4),
                       ),
                     );
                   }),
                 ),
               ),
          ],
        );
      },
      loading: () => const _BannerSkeleton(), // Simple skeleton
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildParallaxItem(PromotionalBanner banner, int index) {
    // Parallax Math
    // Calculate how far this page is from being center
    // If index == _pageOffset, it's center.
    // Range is typically -1 to 1 for neighbors.
    final double relativePosition = index - _pageOffset;

    return GestureDetector(
      onTap: () => widget.onBannerTap(banner),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
             BoxShadow(
               color: Colors.black.withValues(alpha: 0.1),
               blurRadius: 16,
               offset: const Offset(0, 8),
             )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Color
            Container(
              color: banner.backgroundColor != null 
                 ? Color(int.parse(banner.backgroundColor!.replaceAll('#', '0xFF')))
                 : Colors.grey[200],
            ),
            
            // Parallax Image
            Positioned.fill(
              left: relativePosition * -40, // More pronounced parallax effect
              right: relativePosition * -40,
              child: Image.network(
                banner.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: Colors.grey[300], child: const Icon(Icons.broken_image)),
              ),
            ),
            
            // Content Overlay (Gradient + Text)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.6, 1.0],
                  ),
                ),
              ),
            ),
            
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    banner.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (banner.subtitle.isNotEmpty)
                    Text(
                      banner.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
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
}

class _BannerSkeleton extends StatelessWidget {
  const _BannerSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
