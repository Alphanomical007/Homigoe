import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/widgets/cart_bottom_sheet.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';
import '../widgets/breadcrumb_navigation.dart';
import '../widgets/service_card.dart';
import 'service_overview_page.dart';

enum _ServiceSortOption { recommended, priceLowHigh, priceHighLow, duration }

extension on _ServiceSortOption {
  String get label {
    switch (this) {
      case _ServiceSortOption.recommended:
        return 'Recommended';
      case _ServiceSortOption.priceLowHigh:
        return 'Price: Low to High';
      case _ServiceSortOption.priceHighLow:
        return 'Price: High to Low';
      case _ServiceSortOption.duration:
        return 'Duration';
    }
  }
}

class ServicesListingPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  final SubCategory subCategory;

  const ServicesListingPage({
    super.key,
    required this.mainCategory,
    required this.subCategory,
  });

  @override
  ConsumerState<ServicesListingPage> createState() => _ServicesListingPageState();
}

class _ServicesListingPageState extends ConsumerState<ServicesListingPage> {
  _ServiceSortOption _activeSort = _ServiceSortOption.recommended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final services = _sortedServices(widget.subCategory.services);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(widget.subCategory.name),
        surfaceTintColor: Colors.transparent,
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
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
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      BreadcrumbItem(label: widget.subCategory.name),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Hero(
                                  tag: 'subcategory-image-${widget.subCategory.id}',
                                  child: Image.network(
                                    widget.subCategory.imageUrl,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 80,
                                      height: 80,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        gradient: widget.mainCategory.gradient,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Icon(
                                        widget.mainCategory.icon,
                                        color: Colors.white,
                                        size: 36,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: AppSpacing.lg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.subCategory.name,
                                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    SizedBox(height: AppSpacing.sm),
                                    Text(
                                      widget.subCategory.description,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    if (widget.subCategory.highlights.isNotEmpty) ...[
                                      SizedBox(height: AppSpacing.md),
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 8,
                                        children: widget.subCategory.highlights
                                            .map((highlight) => Chip(
                                                  label: Text(highlight),
                                                  backgroundColor: colorScheme.primary.withValues(alpha: 0.08),
                                                  side: BorderSide(
                                                    color: colorScheme.primary.withValues(alpha: 0.16),
                                                  ),
                                                  labelStyle: theme.textTheme.bodySmall?.copyWith(
                                                    color: colorScheme.primary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ))
                                            .toList(),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: AppSpacing.md),
                          _SortSelector(
                            activeSort: _activeSort,
                            onChanged: (next) {
                              setState(() => _activeSort = next);
                              HomigoeHaptics.selectionChanged();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
          if (services.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'Services will be available here soon.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final service = services[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == services.length - 1 ? 0 : AppSpacing.lg,
                      ),
                      child: ServiceCard(
                        service: service,
                        onTap: () => _openServiceDetail(service),
                        onAddToCart: () => _addToCart(service),
                      ),
                    );
                  },
                  childCount: services.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Service> _sortedServices(List<Service> original) {
    final services = List<Service>.from(original);
    switch (_activeSort) {
      case _ServiceSortOption.recommended:
        services.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        break;
      case _ServiceSortOption.priceLowHigh:
        services.sort((a, b) => a.basePrice.compareTo(b.basePrice));
        break;
      case _ServiceSortOption.priceHighLow:
        services.sort((a, b) => b.basePrice.compareTo(a.basePrice));
        break;
      case _ServiceSortOption.duration:
        services.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
        break;
    }
    return services;
  }

  void _addToCart(Service service) {
    final notifier = ref.read(cartProvider.notifier);
    final cartItem = service.toSubService();
    notifier.addItem(cartItem);
    HomigoeHaptics.lightImpact();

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

  void _openServiceDetail(Service service) {
    HomigoeHaptics.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceOverviewPage(
          mainCategory: widget.mainCategory,
          subCategory: widget.subCategory,
          service: service,
        ),
      ),
    );
  }
}

class _SortSelector extends StatelessWidget {
  final _ServiceSortOption activeSort;
  final ValueChanged<_ServiceSortOption> onChanged;

  const _SortSelector({
    required this.activeSort,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _ServiceSortOption.values
            .map(
              (option) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ChoiceChip(
                  label: Text(option.label),
                  selected: activeSort == option,
                  onSelected: (_) => onChanged(option),
                  selectedColor: colorScheme.primary,
                  labelStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: activeSort == option ? Colors.white : colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  side: BorderSide(
                    color: activeSort == option
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
