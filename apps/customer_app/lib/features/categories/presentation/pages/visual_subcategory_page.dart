import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/widgets/cart_bottom_sheet.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';
import '../widgets/breadcrumb_navigation.dart';
import 'service_overview_wrapper.dart';

/// Visually rich subcategory browsing experience with AI-generated imagery
/// and seamless two-way navigation between subcategories and services.
class VisualSubcategoryPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;

  const VisualSubcategoryPage({
    super.key,
    required this.mainCategory,
  });

  @override
  ConsumerState<VisualSubcategoryPage> createState() => _VisualSubcategoryPageState();
}

class _VisualSubcategoryPageState extends ConsumerState<VisualSubcategoryPage> {
  late ScrollController _scrollController;
  late ScrollController _navScrollController;
  int _selectedSubcategoryIndex = 0;
  bool _isProgrammaticScroll = false;
  Timer? _scrollDebounceTimer;

  // Keys for measuring item positions
  final Map<int, GlobalKey> _itemKeys = {};

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _navScrollController = ScrollController();
    
    // Initialize keys for each subcategory
    for (int i = 0; i < _sortedSubcategories.length; i++) {
      _itemKeys[i] = GlobalKey();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _navScrollController.dispose();
    _scrollDebounceTimer?.cancel();
    super.dispose();
  }

  List<SubCategory> get _sortedSubcategories {
    return List<SubCategory>.from(widget.mainCategory.subCategories)
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  }

  void _onScroll() {
    if (_isProgrammaticScroll) return;

    _scrollDebounceTimer?.cancel();
    _scrollDebounceTimer = Timer(const Duration(milliseconds: 100), () {
      _updateSelectedSubcategoryFromScroll();
    });
  }

  void _updateSelectedSubcategoryFromScroll() {
    if (_isProgrammaticScroll) return;

    final subcategories = _sortedSubcategories;

    // Find which subcategory section is currently visible
    for (int i = 0; i < subcategories.length; i++) {
      final key = _itemKeys[i];
      if (key?.currentContext != null) {
        final RenderBox box = key!.currentContext!.findRenderObject() as RenderBox;
        final position = box.localToGlobal(Offset.zero);
        
        // Check if section is in view (considering the sticky header height)
        const stickyHeaderHeight = 120.0;
        if (position.dy <= stickyHeaderHeight && position.dy + box.size.height > stickyHeaderHeight) {
          if (_selectedSubcategoryIndex != i) {
            setState(() {
              _selectedSubcategoryIndex = i;
            });
            _scrollNavToIndex(i);
          }
          break;
        }
      }
    }
  }

  void _onSubcategoryTapped(int index) {
    HomigoHaptics.lightImpact();
    
    setState(() {
      _selectedSubcategoryIndex = index;
      _isProgrammaticScroll = true;
    });

    // Scroll to the corresponding section
    final key = _itemKeys[index];
    if (key?.currentContext != null) {
      final RenderBox box = key!.currentContext!.findRenderObject() as RenderBox;
      final position = box.localToGlobal(Offset.zero);
      final currentOffset = _scrollController.offset;
      final targetOffset = currentOffset + position.dy - 120; // 120 = sticky header height

      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ).then((_) {
        Future.delayed(const Duration(milliseconds: 400), () {
          _isProgrammaticScroll = false;
        });
      });
    }
  }

  void _scrollNavToIndex(int index) {
    if (!_navScrollController.hasClients) return;

    const cardWidth = 120.0;
    const spacing = 12.0;
    const padding = 16.0;
    
    final targetOffset = (index * (cardWidth + spacing)) - padding;
    
    _navScrollController.animateTo(
      targetOffset.clamp(
        0.0,
        _navScrollController.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subcategories = _sortedSubcategories;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // Hero Image App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: colorScheme.surface,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16, right: 16),
              title: Text(
                widget.mainCategory.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    widget.mainCategory.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      decoration: BoxDecoration(gradient: widget.mainCategory.gradient),
                      child: Icon(
                        widget.mainCategory.icon,
                        size: 72,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Subcategory Navigator
          SliverPersistentHeader(
            pinned: true,
            delegate: _SubcategoryNavigatorDelegate(
              subcategories: subcategories,
              selectedIndex: _selectedSubcategoryIndex,
              onSubcategoryTapped: _onSubcategoryTapped,
              scrollController: _navScrollController,
              colorScheme: colorScheme,
              textTheme: theme.textTheme,
            ),
          ),

          // Breadcrumb
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: BreadcrumbNavigation(
                items: [
                  BreadcrumbItem(
                    label: 'Home',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  BreadcrumbItem(label: widget.mainCategory.name),
                ],
              ),
            ),
          ),

          // Services grouped by subcategory
          if (subcategories.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'Services coming soon in this category.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final subcategory = subcategories[index];
                  return _SubcategorySection(
                    key: _itemKeys[index],
                    subcategory: subcategory,
                    mainCategory: widget.mainCategory,
                    onServiceTap: (service) => _openServiceDetail(subcategory, service),
                    onAddToCart: _addToCart,
                    isLast: index == subcategories.length - 1,
                  );
                },
                childCount: subcategories.length,
              ),
            ),
        ],
      ),
    );
  }

  void _addToCart(Service service) {
    final notifier = ref.read(cartProvider.notifier);
    final cartItem = service.toSubService();
    notifier.addItem(cartItem);
    HomigoHaptics.lightImpact();

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${service.name} added to cart'),
        action: SnackBarAction(
          label: 'View Cart',
          onPressed: () {
            messenger.hideCurrentSnackBar();
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const CartBottomSheet(),
            );
          },
        ),
      ),
    );
  }

  void _openServiceDetail(SubCategory subcategory, Service service) {
    HomigoHaptics.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceOverviewWrapper(
          mainCategory: widget.mainCategory,
          subCategory: subcategory,
          service: service,
        ),
      ),
    );
  }
}

/// Sticky header delegate for the visual subcategory navigator
class _SubcategoryNavigatorDelegate extends SliverPersistentHeaderDelegate {
  final List<SubCategory> subcategories;
  final int selectedIndex;
  final ValueChanged<int> onSubcategoryTapped;
  final ScrollController scrollController;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  _SubcategoryNavigatorDelegate({
    required this.subcategories,
    required this.selectedIndex,
    required this.onSubcategoryTapped,
    required this.scrollController,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  double get minExtent => 100;

  @override
  double get maxExtent => 100;

  @override
  bool shouldRebuild(covariant _SubcategoryNavigatorDelegate oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.subcategories != subcategories;
  }

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: colorScheme.surface,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: subcategories.length,
        itemBuilder: (context, index) {
          final subcategory = subcategories[index];
          final isSelected = index == selectedIndex;
          
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _VisualSubcategoryCard(
              subcategory: subcategory,
              isSelected: isSelected,
              onTap: () => onSubcategoryTapped(index),
              colorScheme: colorScheme,
              textTheme: textTheme,
            ),
          );
        },
      ),
    );
  }
}

/// Visual subcategory card with AI-generated image and text overlay
class _VisualSubcategoryCard extends StatefulWidget {
  final SubCategory subcategory;
  final bool isSelected;
  final VoidCallback onTap;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _VisualSubcategoryCard({
    required this.subcategory,
    required this.isSelected,
    required this.onTap,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  State<_VisualSubcategoryCard> createState() => _VisualSubcategoryCardState();
}

class _VisualSubcategoryCardState extends State<_VisualSubcategoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  bool _imageLoaded = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(_VisualSubcategoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _scaleController.forward();
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _scaleController.reverse();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: widget.isSelected ? 1.0 : 0.95,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 120,
          height: 76,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected
                  ? widget.colorScheme.primary
                  : Colors.transparent,
              width: 3,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: widget.colorScheme.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // AI-Generated Image with shimmer placeholder
                if (!_imageLoaded)
                  _ShimmerPlaceholder(colorScheme: widget.colorScheme),
                Image.network(
                  widget.subcategory.imageUrl,
                  fit: BoxFit.cover,
                  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                    if (frame != null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() => _imageLoaded = true);
                        }
                      });
                      return child;
                    }
                    return _ShimmerPlaceholder(colorScheme: widget.colorScheme);
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          widget.colorScheme.primaryContainer,
                          widget.colorScheme.secondaryContainer,
                        ],
                      ),
                    ),
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: widget.colorScheme.onPrimaryContainer,
                      size: 32,
                    ),
                  ),
                ),
                
                // Gradient scrim for text legibility
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Text(
                      widget.subcategory.name,
                      style: widget.textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                
                // Selected indicator overlay
                if (widget.isSelected)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: widget.colorScheme.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shimmer loading placeholder for images
class _ShimmerPlaceholder extends StatefulWidget {
  final ColorScheme colorScheme;

  const _ShimmerPlaceholder({required this.colorScheme});

  @override
  State<_ShimmerPlaceholder> createState() => _ShimmerPlaceholderState();
}

class _ShimmerPlaceholderState extends State<_ShimmerPlaceholder>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.colorScheme.surfaceContainerHighest,
                widget.colorScheme.surfaceContainer,
                widget.colorScheme.surfaceContainerHighest,
              ],
              stops: [
                _shimmerController.value - 0.3,
                _shimmerController.value,
                _shimmerController.value + 0.3,
              ].map((e) => e.clamp(0.0, 1.0)).toList(),
            ),
          ),
        );
      },
    );
  }
}

/// Section displaying a subcategory with its services
class _SubcategorySection extends StatelessWidget {
  final SubCategory subcategory;
  final MainCategory mainCategory;
  final void Function(Service) onServiceTap;
  final void Function(Service) onAddToCart;
  final bool isLast;

  const _SubcategorySection({
    super.key,
    required this.subcategory,
    required this.mainCategory,
    required this.onServiceTap,
    required this.onAddToCart,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final services = subcategory.services;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        isLast ? AppSpacing.xxl : AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subcategory header with description
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 32,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subcategory.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subcategory.description.isNotEmpty) ...[
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        subcategory.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          
          if (services.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(
                child: Text(
                  'Services coming soon',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
            )
          else ...[
            SizedBox(height: AppSpacing.lg),
            ...services.asMap().entries.map((entry) {
              final index = entry.key;
              final service = entry.value;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == services.length - 1 ? 0 : AppSpacing.md,
                ),
                child: _EnhancedServiceCard(
                  service: service,
                  onTap: () => onServiceTap(service),
                  onAddToCart: () => onAddToCart(service),
                  colorScheme: colorScheme,
                  textTheme: theme.textTheme,
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

/// Enhanced service card with visual hierarchy and animations
class _EnhancedServiceCard extends StatefulWidget {
  final Service service;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _EnhancedServiceCard({
    required this.service,
    required this.onTap,
    required this.onAddToCart,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  State<_EnhancedServiceCard> createState() => _EnhancedServiceCardState();
}

class _EnhancedServiceCardState extends State<_EnhancedServiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(_fadeAnimation),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service thumbnail
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      widget.service.imageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: widget.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.image_outlined,
                          color: widget.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(width: AppSpacing.md),
                  
                  // Service details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Service name
                        Text(
                          widget.service.name,
                          style: widget.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        SizedBox(height: AppSpacing.xs),
                        
                        // Description
                        Text(
                          widget.service.description,
                          style: widget.textTheme.bodySmall?.copyWith(
                            color: widget.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        SizedBox(height: AppSpacing.sm),
                        
                        // Price and duration information stacked to avoid overflow on narrow layouts
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.currency_rupee,
                                  size: 14,
                                  color: widget.colorScheme.primary,
                                ),
                                SizedBox(width: AppSpacing.xs / 2),
                                Text(
                                  widget.service.basePrice.toStringAsFixed(0),
                                  style: widget.textTheme.titleSmall?.copyWith(
                                    color: widget.colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: AppSpacing.xs / 2),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: widget.colorScheme.secondary,
                                ),
                                SizedBox(width: AppSpacing.xs / 2),
                                Expanded(
                                  child: Text(
                                    widget.service.formattedDuration,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: widget.textTheme.bodySmall?.copyWith(
                                      color: widget.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(width: AppSpacing.sm),
                  
                  // Add button
                  SizedBox(
                    width: 72,
                    child: FilledButton(
                      onPressed: () {
                        HomigoHaptics.lightImpact();
                        widget.onAddToCart();
                      },
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.sm,
                        ),
                        backgroundColor: widget.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'ADD',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
