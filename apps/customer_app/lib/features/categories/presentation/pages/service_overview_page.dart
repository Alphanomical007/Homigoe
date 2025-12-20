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
  ConsumerState<ServiceOverviewPage> createState() => _ServiceOverviewPageState();
}

class _ServiceOverviewPageState extends ConsumerState<ServiceOverviewPage> {
  ServiceVariant? _selectedVariant;
  String? _selectedRecurrence;

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.service.defaultVariant;
    _selectedRecurrence = 'One-time';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: colorScheme.surface,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'service-image-${widget.service.id}',
                        child: Image.network(
                          widget.service.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            decoration: BoxDecoration(gradient: widget.mainCategory.gradient),
                            alignment: Alignment.center,
                            child: Icon(widget.mainCategory.icon, size: 72, color: Colors.white.withValues(alpha: 0.85)),
                          ),
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black54],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.service.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      widget.service.formattedRating,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl + 72),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BreadcrumbNavigation(
                        items: [
                          BreadcrumbItem(
                            label: 'Home',
                            onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
                          ),
                          BreadcrumbItem(
                            label: widget.mainCategory.name,
                            onTap: _openMainCategory,
                          ),
                          BreadcrumbItem(
                            label: widget.subCategory.name,
                            onTap: _openSubCategory,
                          ),
                          BreadcrumbItem(label: widget.service.name),
                        ],
                      ),
                      SizedBox(height: AppSpacing.lg),
                      Text(
                        widget.service.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xl),
                      _buildInfoTiles(context),
                      if (widget.service.includes.isNotEmpty) ...[
                        SizedBox(height: AppSpacing.xl),
                        Text(
                          'What’s included',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: AppSpacing.md),
                        ...widget.service.includes.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle, size: 20, color: Colors.green),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurface.withValues(alpha: 0.72),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (widget.service.variants.isNotEmpty) ...[
                        SizedBox(height: AppSpacing.xl),
                        Text(
                          'Select package',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: widget.service.variants
                              .map(
                                (variant) => ChoiceChip(
                                  label: Text('${variant.name} • ₹${variant.price.toStringAsFixed(0)}'),
                                  selected: _selectedVariant?.id == variant.id,
                                  onSelected: (_) async {
                                    setState(() => _selectedVariant = variant);
                                    await HomigoeHaptics.selectionChanged();
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      SizedBox(height: AppSpacing.xl),
                      Text(
                        'Frequency',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: ['One-time', 'Weekly', 'Bi-weekly', 'Monthly'].map((option) {
                          final isSelected = (_selectedRecurrence ?? 'One-time') == option;
                          return ChoiceChip(
                            label: Text(option),
                            selected: isSelected,
                            onSelected: (selected) async {
                              setState(() {
                                _selectedRecurrence = selected ? option : 'One-time';
                              });
                              await HomigoeHaptics.selectionChanged();
                            },
                          );
                        }).toList(),
                      ),
                      if (widget.service.badges.isNotEmpty) ...[
                        SizedBox(height: AppSpacing.xl),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: widget.service.badges
                              .map(
                                (badge) => Chip(
                                  avatar: const Icon(Icons.verified, size: 16, color: Colors.green),
                                  label: Text(badge),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      SizedBox(height: AppSpacing.xl),
                      Text(
                        'Rating Breakdown',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: AppSpacing.md),
                      DetailedRatingBreakdown(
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
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _BottomActionBar(
        priceLabel: widget.service.priceLabelFor(_selectedVariant),
        onAddToCart: _handleAddToCart,
        hasVariants: widget.service.hasVariants,
      ),
      ),
    );
  }

  Widget _buildInfoTiles(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        _InfoTile(
          icon: Icons.schedule,
          label: 'Duration',
          value: widget.service.formattedDuration,
          color: colorScheme.primary,
        ),
        SizedBox(width: AppSpacing.lg),
        _InfoTile(
          icon: Icons.payments_rounded,
          label: 'Starts at',
          value: widget.service.formattedPrice,
          color: colorScheme.secondary,
        ),
      ],
    );
  }

  Future<void> _handleAddToCart() async {
    final notifier = ref.read(cartProvider.notifier);
    final cartItem = widget.service.toSubService(variant: _selectedVariant);
    notifier.addItem(cartItem, recurrence: _selectedRecurrence);
    await HomigoeHaptics.lightImpact();

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${widget.service.name} added to cart'),
          action: SnackBarAction(
            label: 'View Cart',
            onPressed: () {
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

  void _openMainCategory() {
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      MaterialPageRoute(
        builder: (_) => VisualSubcategoryPage(mainCategory: widget.mainCategory),
      ),
    );
  }

  void _openSubCategory() {
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      MaterialPageRoute(
        builder: (_) => VisualSubcategoryPage(mainCategory: widget.mainCategory),
      ),
    );
    navigator.push(
      MaterialPageRoute(
        builder: (_) => VisualSubcategoryPage(
          mainCategory: widget.mainCategory,
          initialSubCategoryId: widget.subCategory.id,
        ),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final String priceLabel;
  final VoidCallback onAddToCart;
  final bool hasVariants;

  const _BottomActionBar({
    required this.priceLabel,
    required this.onAddToCart,
    required this.hasVariants,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(priceLabel, style: textStyle),
                  if (hasVariants)
                    Text(
                      'Price varies by package',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: onAddToCart,
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: const Text('Add to cart'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
