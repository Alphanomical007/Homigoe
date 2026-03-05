import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/widgets/cart_bottom_sheet.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/service_variant.dart';
import '../../domain/models/sub_category.dart';
import '../widgets/breadcrumb_navigation.dart';
import 'visual_subcategory_page.dart';
import '../../../reviews/models/review.dart';
import '../../../reviews/presentation/widgets/detailed_rating_breakdown.dart';

// ═══════════════════════════════════════════════════════════════
// Category-aware colour & style map — each category feels unique
// ═══════════════════════════════════════════════════════════════
class _CategoryStyle {
  final Color primary;
  final Color secondary;
  final IconData icon;
  final String tagline;
  final List<Color> gradientColors;

  const _CategoryStyle({
    required this.primary,
    required this.secondary,
    required this.icon,
    required this.tagline,
    required this.gradientColors,
  });

  static _CategoryStyle resolve(String categoryId) {
    return _map[categoryId] ?? _defaultStyle;
  }

  static const _defaultStyle = _CategoryStyle(
    primary: Color(0xFF6750A4),
    secondary: Color(0xFF9A82DB),
    icon: Icons.miscellaneous_services,
    tagline: 'Professional service',
    gradientColors: [Color(0xFF6750A4), Color(0xFF4A3880)],
  );

  static const Map<String, _CategoryStyle> _map = {
    'food-delivery': _CategoryStyle(primary: Color(0xFFE23744), secondary: Color(0xFFFF6B6B), icon: Icons.delivery_dining, tagline: 'Delivered to your doorstep', gradientColors: [Color(0xFFE23744), Color(0xFFB71C1C)]),
    'grocery': _CategoryStyle(primary: Color(0xFF0D8043), secondary: Color(0xFF43A047), icon: Icons.shopping_basket, tagline: 'Fresh & Fast Delivery', gradientColors: [Color(0xFF0D8043), Color(0xFF1B5E20)]),
    'dineout': _CategoryStyle(primary: Color(0xFFE53935), secondary: Color(0xFFFF7043), icon: Icons.restaurant, tagline: 'Book a Table', gradientColors: [Color(0xFFE53935), Color(0xFFC62828)]),
    'restaurants': _CategoryStyle(primary: Color(0xFFE53935), secondary: Color(0xFFFF7043), icon: Icons.restaurant, tagline: 'Book a Table', gradientColors: [Color(0xFFE53935), Color(0xFFC62828)]),
    'cleaning': _CategoryStyle(primary: Color(0xFF0277BD), secondary: Color(0xFF4FC3F7), icon: Icons.cleaning_services, tagline: 'Spotless Guaranteed', gradientColors: [Color(0xFF0277BD), Color(0xFF01579B)]),
    'appliance': _CategoryStyle(primary: Color(0xFF1565C0), secondary: Color(0xFF42A5F5), icon: Icons.build, tagline: '90-Day Warranty', gradientColors: [Color(0xFF1565C0), Color(0xFF0D47A1)]),
    'electrician': _CategoryStyle(primary: Color(0xFFEF6C00), secondary: Color(0xFFFFB74D), icon: Icons.electrical_services, tagline: 'Safe & Certified', gradientColors: [Color(0xFFEF6C00), Color(0xFFE65100)]),
    'plumber': _CategoryStyle(primary: Color(0xFF00796B), secondary: Color(0xFF4DB6AC), icon: Icons.plumbing, tagline: '30-min Response', gradientColors: [Color(0xFF00796B), Color(0xFF004D40)]),
    'carpentry': _CategoryStyle(primary: Color(0xFF6D4C41), secondary: Color(0xFFA1887F), icon: Icons.carpenter, tagline: 'Mastercraft Quality', gradientColors: [Color(0xFF6D4C41), Color(0xFF4E342E)]),
    'painting': _CategoryStyle(primary: Color(0xFFE64A19), secondary: Color(0xFFFF8A65), icon: Icons.format_paint, tagline: 'Transform Your Space', gradientColors: [Color(0xFFE64A19), Color(0xFFBF360C)]),
    'beauty': _CategoryStyle(primary: Color(0xFFD81B60), secondary: Color(0xFFF48FB1), icon: Icons.spa, tagline: 'Pamper Yourself', gradientColors: [Color(0xFFD81B60), Color(0xFF880E4F)]),
    'laundry': _CategoryStyle(primary: Color(0xFF0288D1), secondary: Color(0xFF4FC3F7), icon: Icons.local_laundry_service, tagline: 'Fresh & Clean', gradientColors: [Color(0xFF0288D1), Color(0xFF01579B)]),
    'moving': _CategoryStyle(primary: Color(0xFF283593), secondary: Color(0xFF7986CB), icon: Icons.local_shipping, tagline: 'Hassle-free Moving', gradientColors: [Color(0xFF283593), Color(0xFF1A237E)]),
    'auto-care': _CategoryStyle(primary: Color(0xFF455A64), secondary: Color(0xFF90A4AE), icon: Icons.directions_car, tagline: 'Expert Auto Care', gradientColors: [Color(0xFF455A64), Color(0xFF263238)]),
    'medicine': _CategoryStyle(primary: Color(0xFF2E7D32), secondary: Color(0xFF66BB6A), icon: Icons.medication, tagline: 'Health at Home', gradientColors: [Color(0xFF2E7D32), Color(0xFF1B5E20)]),
    'travel': _CategoryStyle(primary: Color(0xFF7B1FA2), secondary: Color(0xFFCE93D8), icon: Icons.flight, tagline: 'Explore the World', gradientColors: [Color(0xFF7B1FA2), Color(0xFF4A148C)]),
    'mobility': _CategoryStyle(primary: Color(0xFF212121), secondary: Color(0xFF757575), icon: Icons.electric_car, tagline: 'Ride with Comfort', gradientColors: [Color(0xFF424242), Color(0xFF212121)]),
    'entertainment': _CategoryStyle(primary: Color(0xFFE94560), secondary: Color(0xFFFF6B81), icon: Icons.movie, tagline: 'Book Your Show', gradientColors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
  };
}

class ServiceOverviewPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  final SubCategory subCategory;
  final Service service;

  const ServiceOverviewPage({
    super.key,
    required this.mainCategory,
    required this.subCategory,
    required this.service,
  });

  @override
  ConsumerState<ServiceOverviewPage> createState() =>
      _ServiceOverviewPageState();
}

class _ServiceOverviewPageState extends ConsumerState<ServiceOverviewPage>
    with TickerProviderStateMixin {
  ServiceVariant? _selectedVariant;
  String? _selectedRecurrence;
  int _currentImageIndex = 0;
  bool _isDescExpanded = false;

  late final AnimationController _fadeController;
  late final AnimationController _slideController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  late final PageController _imagePageController;

  late final _CategoryStyle _style;

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.service.defaultVariant;
    _selectedRecurrence = 'One-time';
    _style = _CategoryStyle.resolve(widget.mainCategory.id);
    _imagePageController = PageController();

    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _slideController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    _fadeAnim =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _slideController, curve: Curves.easeOutCubic));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _imagePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final gallery = widget.service.galleryImages;
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                // --- HERO IMAGE CAROUSEL ---
                SliverAppBar(
                  expandedHeight: 320,
                  pinned: true,
                  stretch: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: _style.primary,
                  surfaceTintColor: Colors.transparent,
                  leading: _buildBackButton(),
                  actions: [
                    IconButton(
                      tooltip: '',
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.share_outlined,
                            color: Colors.white, size: 20),
                      ),
                      onPressed: () {},
                    ),
                    const SizedBox(width: 4),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [
                      StretchMode.zoomBackground,
                      StretchMode.fadeTitle,
                    ],
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Image carousel
                        Hero(
                          tag: 'service-image-${widget.service.id}',
                          child: gallery.length > 1
                              ? PageView.builder(
                                  controller: _imagePageController,
                                  itemCount: gallery.length,
                                  onPageChanged: (i) =>
                                      setState(() => _currentImageIndex = i),
                                  itemBuilder: (_, i) => Image.network(
                                    gallery[i],
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _imageFallback(),
                                  ),
                                )
                              : Image.network(
                                  widget.service.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _imageFallback(),
                                ),
                        ),
                        // Gradient overlay
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.7),
                                ],
                                stops: const [0.0, 0.4, 1.0],
                              ),
                            ),
                          ),
                        ),
                        // Page indicator dots
                        if (gallery.length > 1)
                          Positioned(
                            bottom: 80,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                  gallery.length,
                                  (i) => AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 250),
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 3),
                                        width:
                                            _currentImageIndex == i ? 24 : 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          color: _currentImageIndex == i
                                              ? Colors.white
                                              : Colors.white
                                                  .withValues(alpha: 0.4),
                                        ),
                                      )),
                            ),
                          ),
                        // Bottom info bar
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding:
                                const EdgeInsets.fromLTRB(20, 16, 20, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Badges row
                                Row(
                                  children: [
                                    if (widget.service.isPopular)
                                      _pillBadge('POPULAR', _style.primary),
                                    if (widget.service.isNew) ...[
                                      if (widget.service.isPopular)
                                        const SizedBox(width: 8),
                                      _pillBadge(
                                          'NEW', Colors.green[700]!),
                                    ],
                                  ],
                                ),
                                if (widget.service.isPopular ||
                                    widget.service.isNew)
                                  const SizedBox(height: 10),
                                Text(
                                  widget.service.name,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _ratingChip(theme),
                                    const SizedBox(width: 12),
                                    Icon(Icons.schedule,
                                        color: Colors.white
                                            .withValues(alpha: 0.8),
                                        size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.service.formattedDuration,
                                      style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // --- BODY CONTENT ---
                SliverToBoxAdapter(
                  child: SlideTransition(
                    position: _slideAnim,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(AppSpacing.lg,
                            AppSpacing.md, AppSpacing.lg, AppSpacing.xxl + 80),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Breadcrumb
                            BreadcrumbNavigation(items: [
                              BreadcrumbItem(
                                  label: 'Home',
                                  onTap: () => Navigator.of(context)
                                      .popUntil((route) => route.isFirst)),
                              BreadcrumbItem(
                                  label: widget.mainCategory.name,
                                  onTap: _openMainCategory),
                              BreadcrumbItem(
                                  label: widget.subCategory.name,
                                  onTap: _openSubCategory),
                              BreadcrumbItem(label: widget.service.name),
                            ]),
                            const SizedBox(height: 20),

                            // -- Category tagline banner --
                            _buildTaglineBanner(theme, isDark),
                            const SizedBox(height: 20),

                            // -- Info tiles --
                            _buildInfoTiles(theme),
                            const SizedBox(height: 24),

                            // -- Description --
                            _buildDescription(theme, cs),

                            // -- Category-specific section --
                            _buildCategorySection(theme, cs),

                            // -- Includes --
                            if (widget.service.includes.isNotEmpty) ...[
                              const SizedBox(height: 28),
                              _sectionHeader(theme, "What's Included",
                                  Icons.check_circle_outline),
                              const SizedBox(height: 12),
                              ...widget.service.includes
                                  .asMap()
                                  .entries
                                  .map(
                                    (entry) =>
                                        TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0.0, end: 1.0),
                                      duration: Duration(
                                          milliseconds:
                                              400 + entry.key * 100),
                                      builder: (_, val, child) => Opacity(
                                        opacity: val,
                                        child: Transform.translate(
                                            offset:
                                                Offset(20 * (1 - val), 0),
                                            child: child),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: 10),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: _style.primary
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Icon(Icons.check,
                                                  size: 14,
                                                  color: _style.primary),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: Text(entry.value,
                                                    style: theme
                                                        .textTheme.bodyMedium
                                                        ?.copyWith(
                                                            color: cs
                                                                .onSurface
                                                                .withValues(
                                                                    alpha:
                                                                        0.75),
                                                            height: 1.4))),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                            ],

                            // -- Variants --
                            if (widget.service.variants.isNotEmpty) ...[
                              const SizedBox(height: 28),
                              _sectionHeader(theme, 'Select Package',
                                  Icons.inventory_2_outlined),
                              const SizedBox(height: 12),
                              ...widget.service.variants
                                  .map((v) => _buildVariantCard(theme, cs, v)),
                            ],

                            // -- Frequency --
                            const SizedBox(height: 28),
                            _sectionHeader(
                                theme, 'Frequency', Icons.repeat),
                            const SizedBox(height: 12),
                            _buildFrequencyChips(theme),

                            // -- Badges --
                            if (widget.service.badges.isNotEmpty) ...[
                              const SizedBox(height: 28),
                              _sectionHeader(theme, 'Certifications',
                                  Icons.verified_outlined),
                              const SizedBox(height: 12),
                              Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: widget.service.badges
                                      .map((b) => Container(
                                            padding: const EdgeInsets
                                                .symmetric(
                                                horizontal: 14,
                                                vertical: 8),
                                            decoration: BoxDecoration(
                                              color: _style.primary
                                                  .withValues(alpha: 0.08),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                  color: _style.primary
                                                      .withValues(
                                                          alpha: 0.2)),
                                            ),
                                            child: Row(
                                                mainAxisSize:
                                                    MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.verified,
                                                      size: 14,
                                                      color:
                                                          _style.primary),
                                                  const SizedBox(width: 6),
                                                  Text(b,
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight
                                                                  .w600,
                                                          color: _style
                                                              .primary)),
                                                ]),
                                          ))
                                      .toList()),
                            ],

                            // -- Rating Breakdown --
                            const SizedBox(height: 28),
                            _sectionHeader(theme, 'Rating Breakdown',
                                Icons.analytics_outlined),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: DetailedRatingBreakdown(
                                review: Review(
                                  id: 'preview',
                                  bookingId: 'preview',
                                  customerId: 'preview',
                                  providerId: 'preview',
                                  providerName: 'Provider',
                                  serviceName: widget.service.name,
                                  rating: 5,
                                  createdAt: DateTime.now(),
                                  qualityRating: 5,
                                  punctualityRating: 5,
                                  communicationRating: 4,
                                  professionalismRating: 5,
                                  valueForMoneyRating: 5,
                                ),
                                showTitle: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: _AnimatedBottomBar(
          style: _style,
          priceLabel: widget.service.priceLabelFor(_selectedVariant),
          hasVariants: widget.service.hasVariants,
          onAddToCart: _handleAddToCart,
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════
  //  BUILDER METHODS
  // ═════════════════════════════════════════════════

  Widget _buildBackButton() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: _style.gradientColors),
      ),
      alignment: Alignment.center,
      child: Icon(_style.icon,
          size: 72, color: Colors.white.withValues(alpha: 0.6)),
    );
  }

  Widget _pillBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5)),
    );
  }

  Widget _ratingChip(ThemeData theme) {
    final hasRating =
        widget.service.rating > 0 && widget.service.reviewCount > 0;
    if (!hasRating) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(6)),
        child: const Text('NEW',
            style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
      );
    }
    final rColor = widget.service.rating >= 4
        ? Colors.green[600]!
        : (widget.service.rating >= 3
            ? Colors.orange[600]!
            : Colors.red[600]!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: rColor, borderRadius: BorderRadius.circular(6)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(widget.service.rating.toStringAsFixed(1),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800)),
        const SizedBox(width: 3),
        const Icon(Icons.star, color: Colors.white, size: 12),
        const SizedBox(width: 4),
        Text('(${widget.service.reviewCount})',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9), fontSize: 11)),
      ]),
    );
  }

  Widget _buildTaglineBanner(ThemeData theme, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: _style.gradientColors),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_style.icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(_style.tagline,
                  style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(widget.subCategory.name,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12)),
            ])),
      ]),
    );
  }

  Widget _buildInfoTiles(ThemeData theme) {
    return Row(children: [
      _AnimatedInfoTile(
          icon: Icons.schedule,
          label: 'Duration',
          value: widget.service.formattedDuration,
          color: _style.primary,
          delay: 0),
      const SizedBox(width: 12),
      _AnimatedInfoTile(
          icon: Icons.payments_rounded,
          label: 'Starts at',
          value: widget.service.formattedPrice,
          color: _style.secondary,
          delay: 1),
    ]);
  }

  Widget _buildDescription(ThemeData theme, ColorScheme cs) {
    final desc = widget.service.description;
    final isLong = desc.length > 150;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionHeader(theme, 'About This Service', Icons.info_outline),
      const SizedBox(height: 10),
      AnimatedCrossFade(
        firstChild: Text(desc,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: cs.onSurfaceVariant, height: 1.6)),
        secondChild: Text(desc,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: cs.onSurfaceVariant, height: 1.6)),
        crossFadeState: _isDescExpanded
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        duration: const Duration(milliseconds: 300),
      ),
      if (isLong)
        GestureDetector(
          onTap: () => setState(() => _isDescExpanded = !_isDescExpanded),
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_isDescExpanded ? 'Show less' : 'Read more',
                style: TextStyle(
                    color: _style.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
        ),
    ]);
  }

  Widget _sectionHeader(ThemeData theme, String title, IconData icon) {
    return Row(children: [
      Icon(icon, size: 18, color: _style.primary),
      const SizedBox(width: 8),
      Text(title,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800)),
    ]);
  }

  // -- Category-specific content section --
  Widget _buildCategorySection(ThemeData theme, ColorScheme cs) {
    final catId = widget.mainCategory.id;
    switch (catId) {
      case 'food-delivery':
        return _buildFoodSection(theme);
      case 'grocery':
        return _buildGrocerySection(theme);
      case 'dineout':
      case 'restaurants':
        return _buildDineoutSection(theme);
      case 'cleaning':
        return _buildCleaningSection(theme);
      case 'electrician':
        return _buildSafetySection(theme, 'Electrical Safety', [
          'Licensed electricians',
          'Safe wiring practices',
          'Post-service testing',
          'Surge protection check',
        ]);
      case 'plumber':
        return _buildSafetySection(theme, 'Plumbing Guarantee', [
          'Leak-free guarantee',
          'Quality fittings used',
          '30-day warranty',
          '24/7 emergency support',
        ]);
      case 'beauty':
        return _buildBeautySection(theme);
      case 'auto-care':
        return _buildAutoSection(theme);
      case 'medicine':
        return _buildMedicineSection(theme);
      case 'entertainment':
        return _buildEntertainmentSection(theme);
      case 'travel':
        return _buildTravelSection(theme);
      default:
        return const SizedBox(height: 4);
    }
  }

  Widget _buildFoodSection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(theme, 'Order Info', Icons.delivery_dining),
          const SizedBox(height: 12),
          Row(children: [
            _miniInfoCard(theme, Icons.timer, 'Delivery',
                '${widget.service.durationMinutes} min'),
            const SizedBox(width: 10),
            _miniInfoCard(theme, Icons.restaurant_menu, 'For Two',
                widget.service.formattedPrice),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme,
                Icons.star,
                'Rating',
                widget.service.rating > 0
                    ? widget.service.rating.toStringAsFixed(1)
                    : 'New'),
          ]),
        ]);
  }

  Widget _buildGrocerySection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(
              theme, 'Delivery Details', Icons.local_shipping),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(children: [
              Icon(Icons.delivery_dining,
                  color: Colors.green[700], size: 28),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Free Delivery',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.green[800])),
                    Text('On orders above \u20b9499 \u2022 10 min delivery',
                        style: TextStyle(
                            fontSize: 12, color: Colors.green[600])),
                  ])),
            ]),
          ),
        ]);
  }

  Widget _buildDineoutSection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(
              theme, 'Restaurant Info', Icons.restaurant),
          const SizedBox(height: 12),
          Row(children: [
            _miniInfoCard(theme, Icons.people, 'Capacity', '2-12'),
            const SizedBox(width: 10),
            _miniInfoCard(theme, Icons.access_time, 'Avg Time',
                '${widget.service.durationMinutes} min'),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme, Icons.local_offer, 'Offer', 'FLAT 50%'),
          ]),
        ]);
  }

  Widget _buildCleaningSection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(
              theme, 'Cleaning Process', Icons.auto_awesome),
          const SizedBox(height: 12),
          ...[
            'Inspection & assessment',
            'Deep dust & vacuum',
            'Surface sanitization',
            'Final quality check',
          ].asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _style.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${e.key + 1}',
                          style: TextStyle(
                              color: _style.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ),
                    const SizedBox(width: 12),
                    Text(e.value,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500)),
                  ]),
                ),
              ),
        ]);
  }

  Widget _buildSafetySection(
      ThemeData theme, String title, List<String> items) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(theme, title, Icons.shield_outlined),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: _style.primary.withValues(alpha: 0.05),
              border: Border.all(
                  color: _style.primary.withValues(alpha: 0.15)),
            ),
            child: Column(
                children: items
                    .map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [
                            Icon(Icons.shield,
                                size: 16, color: _style.primary),
                            const SizedBox(width: 10),
                            Text(item,
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(
                                        fontWeight: FontWeight.w500)),
                          ]),
                        ))
                    .toList()),
          ),
        ]);
  }

  Widget _buildBeautySection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(theme, 'Service Details', Icons.spa),
          const SizedBox(height: 12),
          Row(children: [
            _miniInfoCard(theme, Icons.timer, 'Duration',
                widget.service.formattedDuration),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme, Icons.person, 'Expert', 'Certified'),
            const SizedBox(width: 10),
            _miniInfoCard(theme, Icons.home, 'At Home', 'Yes'),
          ]),
        ]);
  }

  Widget _buildAutoSection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(
              theme, 'Vehicle Care', Icons.build_circle),
          const SizedBox(height: 12),
          Row(children: [
            _miniInfoCard(
                theme, Icons.two_wheeler, 'Bike', '0.6x'),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme, Icons.directions_car, 'Sedan', '1.0x'),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme, Icons.airport_shuttle, 'SUV', '1.5x'),
          ]),
        ]);
  }

  Widget _buildMedicineSection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(
              theme, 'Health Info', Icons.health_and_safety),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(children: [
              Icon(Icons.local_pharmacy,
                  color: Colors.green[700], size: 28),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Genuine Products',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.green[800])),
                    Text(
                        '100% authentic \u2022 Prescription verified',
                        style: TextStyle(
                            fontSize: 12, color: Colors.green[600])),
                  ])),
            ]),
          ),
        ]);
  }

  Widget _buildEntertainmentSection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(theme, 'Show Details',
              Icons.movie_creation_outlined),
          const SizedBox(height: 12),
          Row(children: [
            _miniInfoCard(theme, Icons.access_time, 'Duration',
                widget.service.formattedDuration),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme, Icons.language, 'Language', 'Multi'),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme, Icons.event_seat, 'Seats', 'Available'),
          ]),
        ]);
  }

  Widget _buildTravelSection(ThemeData theme) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          _sectionHeader(theme, 'Trip Details', Icons.luggage),
          const SizedBox(height: 12),
          Row(children: [
            _miniInfoCard(
                theme, Icons.flight_takeoff, 'Type', 'Package'),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme, Icons.hotel, 'Stay', 'Included'),
            const SizedBox(width: 10),
            _miniInfoCard(
                theme, Icons.restaurant, 'Meals', 'Included'),
          ]),
        ]);
  }

  Widget _miniInfoCard(
      ThemeData theme, IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _style.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: _style.primary.withValues(alpha: 0.12)),
        ),
        child: Column(children: [
          Icon(icon, color: _style.primary, size: 22),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _style.primary)),
        ]),
      ),
    );
  }

  Widget _buildVariantCard(
      ThemeData theme, ColorScheme cs, ServiceVariant v) {
    final isSelected = _selectedVariant?.id == v.id;
    return GestureDetector(
      onTap: () async {
        setState(() => _selectedVariant = v);
        await HomigoeHaptics.selectionChanged();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isSelected
              ? _style.primary.withValues(alpha: 0.08)
              : cs.surfaceContainerHighest.withValues(alpha: 0.3),
          border: Border.all(
            color: isSelected
                ? _style.primary
                : cs.outlineVariant.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: isSelected ? _style.primary : cs.outline,
                  width: 2),
              color: isSelected ? _style.primary : Colors.transparent,
            ),
            child: isSelected
                ? const Icon(Icons.check,
                    size: 14, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(v.name,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                if (v.description != null)
                  Text(v.description!,
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey[600])),
              ])),
          Text('\u20b9${v.price.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isSelected ? _style.primary : cs.onSurface,
              )),
        ]),
      ),
    );
  }

  Widget _buildFrequencyChips(ThemeData theme) {
    return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: ['One-time', 'Weekly', 'Bi-weekly', 'Monthly']
            .map((option) {
          final isSelected =
              (_selectedRecurrence ?? 'One-time') == option;
          return GestureDetector(
            onTap: () async {
              setState(() => _selectedRecurrence = option);
              await HomigoeHaptics.selectionChanged();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color:
                    isSelected ? _style.primary : Colors.transparent,
                border: Border.all(
                    color: isSelected
                        ? _style.primary
                        : theme.dividerColor),
              ),
              child: Text(option,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  )),
            ),
          );
        }).toList());
  }

  // -- Navigation helpers --
  Future<void> _handleAddToCart() async {
    final notifier = ref.read(cartProvider.notifier);
    final cartItem =
        widget.service.toSubService(variant: _selectedVariant);
    notifier.addItem(cartItem, recurrence: _selectedRecurrence);
    await HomigoeHaptics.lightImpact();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text('${widget.service.name} added to cart'),
        action: SnackBarAction(
            label: 'View Cart',
            onPressed: () {
              showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const CartBottomSheet());
            }),
      ));
  }

  void _openMainCategory() {
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    navigator.push(MaterialPageRoute(
        builder: (_) =>
            VisualSubcategoryPage(mainCategory: widget.mainCategory)));
  }

  void _openSubCategory() {
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    navigator.push(MaterialPageRoute(
        builder: (_) =>
            VisualSubcategoryPage(mainCategory: widget.mainCategory)));
    navigator.push(MaterialPageRoute(
        builder: (_) => VisualSubcategoryPage(
            mainCategory: widget.mainCategory,
            initialSubCategoryId: widget.subCategory.id)));
  }
}

// ═══════════════════════════════════════════════
//  ANIMATED BOTTOM BAR
// ═══════════════════════════════════════════════
class _AnimatedBottomBar extends StatefulWidget {
  final _CategoryStyle style;
  final String priceLabel;
  final bool hasVariants;
  final VoidCallback onAddToCart;

  const _AnimatedBottomBar({
    required this.style,
    required this.priceLabel,
    required this.hasVariants,
    required this.onAddToCart,
  });

  @override
  State<_AnimatedBottomBar> createState() => _AnimatedBottomBarState();
}

class _AnimatedBottomBarState extends State<_AnimatedBottomBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _slideUp =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _controller, curve: Curves.easeOutCubic));
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SlideTransition(
      position: _slideUp,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -4)),
            ],
          ),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                  Text(widget.priceLabel,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  if (widget.hasVariants)
                    Text('Price varies by package',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6))),
                ])),
            const SizedBox(width: 16),
            Material(
              color: widget.style.primary,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: widget.onAddToCart,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 14),
                  child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_shopping_cart_rounded,
                            color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text('Add to Cart',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                      ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
//  ANIMATED INFO TILE
// ═══════════════════════════════════════════════
class _AnimatedInfoTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final int delay;

  const _AnimatedInfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.delay,
  });

  @override
  State<_AnimatedInfoTile> createState() => _AnimatedInfoTileState();
}

class _AnimatedInfoTileState extends State<_AnimatedInfoTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _scale = CurvedAnimation(
        parent: _controller, curve: Curves.easeOutBack);
    Future.delayed(
        Duration(milliseconds: 200 + widget.delay * 150), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: widget.color.withValues(alpha: 0.15)),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(widget.icon, color: widget.color, size: 24),
                const SizedBox(height: 10),
                Text(widget.label,
                    style: TextStyle(
                        fontSize: 11,
                        color: widget.color.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(widget.value,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ]),
        ),
      ),
    );
  }
}
