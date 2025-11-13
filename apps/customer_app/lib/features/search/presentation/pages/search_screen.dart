import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:customer_app/data/models/service_model.dart';
import 'package:customer_app/features/search/application/service_search_controller.dart';

import '../../../categories/domain/models/main_category.dart';
import '../../../categories/domain/models/service.dart';
import '../../../categories/domain/models/sub_category.dart';
import '../../../categories/presentation/pages/service_overview_wrapper.dart';
import '../../../categories/presentation/pages/services_listing_wrapper.dart';
import '../../../categories/presentation/pages/sub_categories_wrapper.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../application/search_interaction_tracker.dart';
import '../widgets/recent_search_chips.dart';
import '../../../services/presentation/pages/service_detail_wrapper.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  static const double _minPrice = 0;
  static const double _maxPrice = 5000;
  static const double _minRadius = 2;
  static const double _maxRadius = 30;
  static const List<String> _ratingOptions = ['4.0+', '4.5+', '4.8+'];

  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;

  RangeValues _priceRange = const RangeValues(_minPrice, _maxPrice);
  bool _priceFilterEnabled = false;
  String? _selectedRatingBand;
  double _radiusKm = 15;
  bool _initialisedFromQuery = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_handleQueryChange);

    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _textController.text = widget.initialQuery!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(serviceSearchControllerProvider.notifier)
            .updateText(widget.initialQuery!);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialisedFromQuery) return;
    final query = ref.read(serviceSearchControllerProvider);
    _priceFilterEnabled = query.hasPriceFilter;
    final start = (query.minPrice ?? _minPrice).clamp(_minPrice, _maxPrice);
    final end = (query.maxPrice ?? _maxPrice).clamp(_minPrice, _maxPrice);
    _priceRange = RangeValues(start, end);
    _selectedRatingBand = query.ratingBand;
    _radiusKm = (query.radiusKm ?? _radiusKm).clamp(_minRadius, _maxRadius);
    if (_textController.text.isEmpty && query.text.isNotEmpty) {
      _textController.text = query.text;
    }
    _initialisedFromQuery = true;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.removeListener(_handleQueryChange);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleQueryChange() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      ref
          .read(serviceSearchControllerProvider.notifier)
          .updateText(_textController.text.trim());
    });
    setState(() {});
  }

  void _clearSearch() {
    _textController.clear();
    ref.read(serviceSearchControllerProvider.notifier).updateText('');
  }

  void _togglePriceFilter(bool enabled) {
    setState(() => _priceFilterEnabled = enabled);
    final controller = ref.read(serviceSearchControllerProvider.notifier);
    if (enabled) {
      controller.updatePriceRange(min: _priceRange.start, max: _priceRange.end);
    } else {
      controller.clearPriceRange();
    }
  }

  void _updatePriceRange(RangeValues values) {
    setState(() => _priceRange = values);
  }

  void _commitPriceRange(RangeValues values) {
    if (!_priceFilterEnabled) return;
    ref
        .read(serviceSearchControllerProvider.notifier)
        .updatePriceRange(min: values.start, max: values.end);
  }

  void _toggleRating(String? band) {
    setState(() => _selectedRatingBand = band);
    ref.read(serviceSearchControllerProvider.notifier).updateRatingBand(band);
  }

  void _updateRadius(double value) {
    setState(() => _radiusKm = value);
  }

  void _commitRadius(double value) {
    ref.read(serviceSearchControllerProvider.notifier).updateRadius(value);
  }

  void _handleRecentChipTap(SearchInteractionEntry entry) {
    final trimmed = entry.label.trim();
    if (trimmed.isEmpty) return;
    _textController.text = trimmed;
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: _textController.text.length),
    );
    ref.read(serviceSearchControllerProvider.notifier).updateText(trimmed);
    ref
        .read(searchInteractionTrackerProvider.notifier)
        .recordRecentChipActivation(entry);
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(serviceSearchResultsProvider);
    final categoriesAsync = ref.watch(mainCategoriesProvider);
    final categories = categoriesAsync.maybeWhen(
      data: (value) => value,
      orElse: () => const <MainCategory>[],
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Hero(
          tag: 'search-tab-search-bar',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 16, 8),
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _textController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear',
                      ),
                hintText: 'Search for services, tasks, or pros',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildFilters(context),
            Expanded(
              child: results.when(
                data: (services) =>
                    _buildResultsList(context, services, categories),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _buildErrorState(context, error),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    final interactionState = ref.watch(searchInteractionTrackerProvider);
    final hasRecent = interactionState.recentEntries.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasRecent) ...[
                RecentSearchChips(onTap: _handleRecentChipTap),
                const SizedBox(height: 16),
              ],
              _buildPriceFilter(context),
              const SizedBox(height: 16),
              _buildRatingFilter(context),
              const SizedBox(height: 16),
              _buildRadiusFilter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceFilter(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Price range',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Switch(value: _priceFilterEnabled, onChanged: _togglePriceFilter),
          ],
        ),
        Text(
          '${_formatPrice(_priceRange.start)} - ${_formatPrice(_priceRange.end)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.75),
          ),
        ),
        RangeSlider(
          values: _priceRange,
          min: _minPrice,
          max: _maxPrice,
          divisions: (_maxPrice - _minPrice).toInt() ~/ 100,
          labels: RangeLabels(
            _formatPrice(_priceRange.start),
            _formatPrice(_priceRange.end),
          ),
          onChanged: _priceFilterEnabled ? _updatePriceRange : null,
          onChangeEnd: _priceFilterEnabled ? _commitPriceRange : null,
        ),
      ],
    );
  }

  Widget _buildRatingFilter(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Minimum rating',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Any'),
              selected: _selectedRatingBand == null,
              onSelected: (value) =>
                  _toggleRating(value ? null : _selectedRatingBand),
            ),
            for (final option in _ratingOptions)
              ChoiceChip(
                label: Text(option),
                selected: _selectedRatingBand == option,
                onSelected: (value) => _toggleRating(value ? option : null),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildRadiusFilter(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Search radius',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_radiusKm.toStringAsFixed(0)} km',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        Slider(
          min: _minRadius,
          max: _maxRadius,
          divisions: (_maxRadius - _minRadius).toInt(),
          label: '${_radiusKm.toStringAsFixed(0)} km',
          value: _radiusKm.clamp(_minRadius, _maxRadius),
          onChanged: (value) => _updateRadius(value),
          onChangeEnd: (value) => _commitRadius(value),
        ),
        Text(
          'Filtering uses your saved location to surface nearby providers in real time.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsList(
    BuildContext context,
    List<ServiceModel> services,
    List<MainCategory> categories,
  ) {
    if (services.isEmpty) {
      return _buildEmptyState(context);
    }

    final resolvedResults = _resolveResults(services, categories);

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: resolvedResults.length,
      itemBuilder: (context, index) {
        final result = resolvedResults[index];
        final mainCategory = result.mainCategory;
        final subCategory = result.subCategory;
        return _ServiceResultCard(
          result: result,
          icon: _iconFromString(result.legacyService.icon),
          priceLabel: result.domainService != null
              ? result.domainService!.priceLabelFor(
                  result.domainService!.defaultVariant,
                )
              : _legacyPriceLabel(result.legacyService),
          onTap: () => _openServiceDetail(context, result),
          onMainCategoryTap: mainCategory != null
              ? () => _openMainCategory(mainCategory)
              : null,
          onSubCategoryTap: subCategory != null && mainCategory != null
              ? () => _openSubCategory(mainCategory, subCategory)
              : null,
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 56,
              color: theme.colorScheme.secondary,
            ),
            const SizedBox(height: 12),
            Text('No matching services', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Try adjusting the filters or search for a different service category.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withValues(
                  alpha: 0.7,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 56),
            const SizedBox(height: 12),
            Text('Unable to load results', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Please check your connection and try again.\n$error',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withValues(
                  alpha: 0.7,
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                ref
                    .read(serviceSearchControllerProvider.notifier)
                    .updateText(_textController.text.trim());
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double amount) {
    final rounded = amount.round();
    return '₹${rounded.toString()}';
  }

  String _legacyPriceLabel(ServiceModel service) {
    final formatted = _formatPrice(service.basePriceInDollars);
    switch (service.priceModel) {
      case 'hourly':
        return '$formatted/hr';
      case 'per_item':
        return '$formatted/item';
      case 'quote_based':
        return 'Get Quote';
      case 'fixed':
      default:
        return formatted;
    }
  }

  List<_ResolvedSearchResult> _resolveResults(
    List<ServiceModel> services,
    List<MainCategory> categories,
  ) {
    return services
        .map((legacy) {
          final hierarchy = _findHierarchy(categories, legacy.id);
          if (hierarchy == null) {
            return _ResolvedSearchResult(legacyService: legacy);
          }
          return _ResolvedSearchResult(
            legacyService: legacy,
            domainService: hierarchy.service,
            subCategory: hierarchy.subCategory,
            mainCategory: hierarchy.mainCategory,
          );
        })
        .toList(growable: false);
  }

  ({MainCategory mainCategory, SubCategory subCategory, Service service})?
  _findHierarchy(List<MainCategory> categories, String serviceId) {
    for (final mainCategory in categories) {
      for (final subCategory in mainCategory.subCategories) {
        for (final service in subCategory.services) {
          if (service.id == serviceId) {
            return (
              mainCategory: mainCategory,
              subCategory: subCategory,
              service: service,
            );
          }
        }
      }
    }
    return null;
  }

  void _openServiceDetail(BuildContext context, _ResolvedSearchResult result) {
    final domainService = result.domainService;
    final subCategory = result.subCategory;
    final mainCategory = result.mainCategory;

    if (domainService != null && subCategory != null && mainCategory != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServiceOverviewWrapper(
            mainCategory: mainCategory,
            subCategory: subCategory,
            service: domainService,
          ),
        ),
      );
      return;
    }

    final legacyService = result.legacyService;
    // Fallback for services not yet migrated to the new domain model.
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServiceDetailWrapper(
          service: Service(
            id: legacyService.id,
            subCategoryId: legacyService.category,
            name: legacyService.serviceName,
            description: legacyService.description,
            imageUrl: legacyService.icon,
            basePrice: legacyService.basePrice / 100.0,
            durationMinutes: legacyService.estimatedDurationMinutes,
            includes: const [],
            badges: const [],
            variants: const [],
          ),
          legacyIcon: _iconFromString(legacyService.icon),
          legacyGradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.85),
              Theme.of(context).colorScheme.primary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Future<void> _openMainCategory(MainCategory category) async {
    await HomigoHaptics.selectionChanged();
    ref
        .read(searchInteractionTrackerProvider.notifier)
        .recordMainCategoryTap(id: category.id, label: category.name);
    ref
        .read(serviceSearchControllerProvider.notifier)
        .updateText(category.name);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubCategoriesWrapper(mainCategory: category),
      ),
    );
  }

  Future<void> _openSubCategory(
    MainCategory mainCategory,
    SubCategory subCategory,
  ) async {
    await HomigoHaptics.selectionChanged();
    ref
        .read(searchInteractionTrackerProvider.notifier)
        .recordSubCategoryTap(id: subCategory.id, label: subCategory.name);
    ref
        .read(serviceSearchControllerProvider.notifier)
        .updateText(subCategory.name);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServicesListingWrapper(
          mainCategory: mainCategory,
          subCategory: subCategory,
        ),
      ),
    );
  }

  IconData _iconFromString(String iconName) {
    switch (iconName) {
      case 'ac_unit':
        return Icons.ac_unit;
      case 'cleaning_services':
        return Icons.cleaning_services;
      case 'electrical_services':
      case 'electric_bolt':
        return Icons.electrical_services;
      case 'plumbing':
        return Icons.plumbing;
      case 'delivery_dining':
        return Icons.delivery_dining;
      case 'home_filled':
        return Icons.home_filled;
      case 'format_paint':
        return Icons.format_paint;
      case 'home_repair_service':
        return Icons.home_repair_service;
      case 'chair':
      case 'chair_alt_outlined':
        return Icons.chair_alt;
      case 'grass':
        return Icons.grass;
      case 'pest_control':
        return Icons.pest_control;
      case 'carpenter':
        return Icons.carpenter;
      case 'school':
        return Icons.school;
      case 'local_laundry_service':
        return Icons.local_laundry_service;
      case 'moving':
        return Icons.moving;
      case 'content_cut':
        return Icons.content_cut;
      case 'computer':
        return Icons.computer;
      default:
        return Icons.miscellaneous_services;
    }
  }
}

class _ServiceResultCard extends StatelessWidget {
  const _ServiceResultCard({
    required this.result,
    required this.icon,
    required this.priceLabel,
    required this.onTap,
    this.onMainCategoryTap,
    this.onSubCategoryTap,
  });

  final _ResolvedSearchResult result;
  final IconData icon;
  final String priceLabel;
  final VoidCallback onTap;
  final VoidCallback? onMainCategoryTap;
  final VoidCallback? onSubCategoryTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final legacy = result.legacyService;
    final domain = result.domainService;
    final ratingValue = domain?.rating ?? legacy.averageRating;
    final reviewCount = domain?.reviewCount ?? legacy.totalBookings;
    final hasReviews = reviewCount > 0 && ratingValue > 0;
    final ratingLabel = hasReviews ? ratingValue.toStringAsFixed(1) : 'New';
    final bookingsLabel = hasReviews ? '$reviewCount+ bookings' : 'New service';
    final distanceKm = legacy.distanceKm;
    final distanceLabel = distanceKm != null
        ? '${distanceKm >= 10 ? distanceKm.round() : distanceKm.toStringAsFixed(1)} km away'
        : null;
    final serviceName = domain?.name ?? legacy.serviceName;
    final description = domain?.description ?? legacy.description;
    final subCategoryName = result.subCategory?.name;
    final mainCategoryName = result.mainCategory?.name;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                ),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subCategoryName != null ||
                        mainCategoryName != null) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (mainCategoryName != null)
                            _CategoryChip(
                              label: mainCategoryName,
                              color: theme.colorScheme.primary,
                              onTap: onMainCategoryTap,
                            ),
                          if (subCategoryName != null)
                            _CategoryChip(
                              label: subCategoryName,
                              color: theme.colorScheme.secondary,
                              onTap: onSubCategoryTap,
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodyMedium?.color?.withValues(
                          alpha: 0.75,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          priceLabel,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: Colors.amber.shade600,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              ratingLabel,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        Text(
                          bookingsLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color?.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                        if (distanceLabel != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.place_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                distanceLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.textTheme.bodySmall?.color
                                      ?.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResolvedSearchResult {
  const _ResolvedSearchResult({
    required this.legacyService,
    this.domainService,
    this.subCategory,
    this.mainCategory,
  });

  final ServiceModel legacyService;
  final Service? domainService;
  final SubCategory? subCategory;
  final MainCategory? mainCategory;
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.color, this.onTap});

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(999);

    final child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    if (onTap == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: borderRadius,
        ),
        child: child,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: borderRadius,
          ),
          child: child,
        ),
      ),
    );
  }
}
