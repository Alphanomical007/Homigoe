import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:customer_app/data/models/service_model.dart';
import 'package:customer_app/features/search/application/service_search_controller.dart';
import 'package:customer_app/features/services/data/service_search_query.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:customer_app/shared/widgets/cards/modern_card.dart';

import '../../../categories/domain/models/main_category.dart';
import '../../../categories/domain/models/service.dart';
import '../../../categories/domain/models/sub_category.dart';
import '../../../categories/presentation/pages/service_overview_page.dart';
import '../../../categories/presentation/pages/visual_subcategory_page.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../application/search_interaction_tracker.dart';
import '../widgets/recent_search_chips.dart';
import '../../../services/presentation/pages/service_detail_page.dart';
import '../../../services/presentation/pages/provider_details_page.dart';
import '../../domain/models/service_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    this.initialQuery,
    this.initialPreferredProviderId,
  });

  final String? initialQuery;
  final String? initialPreferredProviderId;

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
  final TextEditingController _areaController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final FocusNode _areaFocusNode = FocusNode();
  Timer? _debounce;
  Timer? _areaDebounce;

  RangeValues _priceRange = const RangeValues(_minPrice, _maxPrice);
  bool _priceFilterEnabled = false;
  String? _selectedRatingBand;
  double _radiusKm = 15;
  SearchSortBy _sortBy = SearchSortBy.relevance;
  bool _initialisedFromQuery = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_handleQueryChange);
    _areaController.addListener(_handleAreaChange);

    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _textController.text = widget.initialQuery!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(serviceSearchControllerProvider.notifier)
            .updateText(widget.initialQuery!);
      });
    }

    if (widget.initialPreferredProviderId != null &&
        widget.initialPreferredProviderId!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(serviceSearchControllerProvider.notifier)
            .updatePreferredProvider(widget.initialPreferredProviderId);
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
    _sortBy = query.sortBy;
    if (_textController.text.isEmpty && query.text.isNotEmpty) {
      _textController.text = query.text;
    }
    if (_areaController.text.isEmpty && query.area.isNotEmpty) {
      _areaController.text = query.area;
    }
    _initialisedFromQuery = true;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _areaDebounce?.cancel();
    _textController.removeListener(_handleQueryChange);
    _areaController.removeListener(_handleAreaChange);
    _textController.dispose();
    _areaController.dispose();
    _focusNode.dispose();
    _areaFocusNode.dispose();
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

  void _handleAreaChange() {
    _areaDebounce?.cancel();
    _areaDebounce = Timer(const Duration(milliseconds: 220), () {
      ref
          .read(serviceSearchControllerProvider.notifier)
          .updateArea(_areaController.text.trim());
    });
    setState(() {});
  }

  void _clearSearch() {
    _textController.clear();
    ref.read(serviceSearchControllerProvider.notifier).updateText('');
  }

  void _clearArea() {
    _areaController.clear();
    ref.read(serviceSearchControllerProvider.notifier).updateArea('');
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

  void _updateSortBy(SearchSortBy sortBy) {
    setState(() => _sortBy = sortBy);
    ref.read(serviceSearchControllerProvider.notifier).updateSortBy(sortBy);
  }

  void _resetAllFilters() {
    _textController.clear();
    _areaController.clear();
    setState(() {
      _priceRange = const RangeValues(_minPrice, _maxPrice);
      _priceFilterEnabled = false;
      _selectedRatingBand = null;
      _radiusKm = 15;
      _sortBy = SearchSortBy.relevance;
    });

    final controller = ref.read(serviceSearchControllerProvider.notifier);
    controller.updateText('');
    controller.updateArea('');
    controller.clearPriceRange();
    controller.updateRatingBand(null);
    controller.toggleAvailableToday(false);
    controller.updateRadius(15);
    controller.updateSortBy(SearchSortBy.relevance);
    controller.updatePreferredProvider(null);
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
        actions: [
          IconButton(
            tooltip: 'Reset filters',
            onPressed: _resetAllFilters,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
        title: Hero(
          tag: 'search-tab-search-bar',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 16, 8),
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _focusNode.unfocus(),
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
                fillColor: DesignTokens.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing16),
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
    final query = ref.watch(serviceSearchControllerProvider);
    final hasRecent = interactionState.recentEntries.isNotEmpty;
    final preferredProviderId = query.preferredProviderId?.trim();
    final hasPreferredProvider =
        preferredProviderId != null && preferredProviderId.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = _contentHorizontalPadding(constraints.maxWidth);
        return Padding(
          padding: EdgeInsets.fromLTRB(horizontalPadding, 12, horizontalPadding, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ModernCard(
                padding: const EdgeInsets.all(DesignTokens.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasPreferredProvider) ...[
                      _buildPreferredProviderBanner(context),
                      const SizedBox(height: DesignTokens.spacing16),
                    ],
                    if (hasRecent) ...[
                      RecentSearchChips(onTap: _handleRecentChipTap),
                      const SizedBox(height: DesignTokens.spacing16),
                    ],
                    _buildPriceFilter(context),
                    const SizedBox(height: DesignTokens.spacing16),
                    _buildRatingFilter(context),
                    const SizedBox(height: DesignTokens.spacing16),
                    _buildAreaFilter(context),
                    const SizedBox(height: DesignTokens.spacing16),
                    _buildAvailabilityFilter(context),
                    const SizedBox(height: DesignTokens.spacing16),
                    _buildSortFilter(context),
                    const SizedBox(height: DesignTokens.spacing16),
                    _buildRadiusFilter(context),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPreferredProviderBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing12,
        vertical: DesignTokens.spacing8,
      ),
      decoration: BoxDecoration(
        color: DesignTokens.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(
          color: DesignTokens.primary.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.person_pin_circle_outlined, color: DesignTokens.primary),
          const SizedBox(width: DesignTokens.spacing8),
          Expanded(
            child: Text(
              'Showing results from selected provider first',
              style: DesignTokens.bodySmall.copyWith(
                color: DesignTokens.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(serviceSearchControllerProvider.notifier)
                  .updatePreferredProvider(null);
            },
            style: TextButton.styleFrom(
              foregroundColor: DesignTokens.primary,
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Price range',
              style: DesignTokens.titleSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Switch(value: _priceFilterEnabled, onChanged: _togglePriceFilter),
          ],
        ),
        Text(
          '${_formatPrice(_priceRange.start)} - ${_formatPrice(_priceRange.end)}',
          style: DesignTokens.bodySmall.copyWith(
            color: DesignTokens.textMuted,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Minimum rating',
          style: DesignTokens.titleSmall.copyWith(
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Search radius',
              style: DesignTokens.titleSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: DesignTokens.spacing8),
            Text(
              '${_radiusKm.toStringAsFixed(0)} km',
              style: DesignTokens.bodySmall,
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
          style: DesignTokens.bodySmall.copyWith(
            color: DesignTokens.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildAreaFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Area / locality',
          style: DesignTokens.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _areaController,
          focusNode: _areaFocusNode,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _areaFocusNode.unfocus(),
          decoration: InputDecoration(
            hintText: 'Ex: Indiranagar, Koramangala',
            prefixIcon: const Icon(Icons.location_on_outlined),
            suffixIcon: _areaController.text.trim().isEmpty
                ? null
                : IconButton(
                    onPressed: _clearArea,
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear area',
                  ),
            filled: true,
            fillColor: DesignTokens.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSortFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sort by',
          style: DesignTokens.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SortChip(
              label: 'Relevance',
              selected: _sortBy == SearchSortBy.relevance,
              onTap: () => _updateSortBy(SearchSortBy.relevance),
            ),
            _SortChip(
              label: 'Nearest',
              selected: _sortBy == SearchSortBy.nearest,
              onTap: () => _updateSortBy(SearchSortBy.nearest),
            ),
            _SortChip(
              label: 'Top rated',
              selected: _sortBy == SearchSortBy.rating,
              onTap: () => _updateSortBy(SearchSortBy.rating),
            ),
            _SortChip(
              label: 'Price low',
              selected: _sortBy == SearchSortBy.priceLow,
              onTap: () => _updateSortBy(SearchSortBy.priceLow),
            ),
            _SortChip(
              label: 'Price high',
              selected: _sortBy == SearchSortBy.priceHigh,
              onTap: () => _updateSortBy(SearchSortBy.priceHigh),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvailabilityFilter(BuildContext context) {
    final query = ref.watch(serviceSearchControllerProvider);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: DesignTokens.spacing8,
      runSpacing: 8,
      children: [
        Icon(Icons.event_available_rounded, size: 20, color: DesignTokens.primary),
        Text(
          'Available Today',
          style: DesignTokens.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Switch(
          value: query.availableToday,
          onChanged: (value) {
            ref
                .read(serviceSearchControllerProvider.notifier)
                .toggleAvailableToday(value);
          },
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
    final preferredProviderId = ref
        .watch(serviceSearchControllerProvider)
        .preferredProviderId
        ?.trim();
    final providerGroups = _resolveProviderGroups(
      resolvedResults,
      preferredProviderId: preferredProviderId,
    );

    if (providerGroups.isNotEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = _contentHorizontalPadding(constraints.maxWidth);
          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 12),
        itemCount: providerGroups.length,
        itemBuilder: (context, index) {
          final group = providerGroups[index];
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: _ProviderResultCard(
                    group: group,
                    onTap: () => _openProviderProfile(context, group.provider),
                    onPrimaryServiceTap: () => _openServiceDetail(context, group.primaryResult),
                  ),
                ),
              );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 12),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = _contentHorizontalPadding(constraints.maxWidth);
        return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 12),
      itemCount: resolvedResults.length,
      itemBuilder: (context, index) {
        final result = resolvedResults[index];
        final mainCategory = result.mainCategory;
        final subCategory = result.subCategory;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: _ServiceResultCard(
              result: result,
              icon: _iconFromString(result.legacyService.icon),
              priceLabel: result.domainService != null
                  ? result.domainService!.priceLabelFor(
                      result.domainService!.defaultVariant,
                    )
                  : _legacyPriceLabel(result.legacyService),
              onTap: () => _openServiceDetail(context, result),
              provider: _providerFromResult(result),
              onProviderTap: () => _openProviderDetail(context, result),
              onMainCategoryTap: mainCategory != null
                  ? () => _openMainCategory(mainCategory)
                  : null,
              onSubCategoryTap: subCategory != null && mainCategory != null
                  ? () => _openSubCategory(mainCategory, subCategory)
                  : null,
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
        );
      },
    );
  }

  double _contentHorizontalPadding(double maxWidth) {
    if (maxWidth >= 1200) return 40;
    if (maxWidth >= 900) return 24;
    return 16;
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 56,
              color: DesignTokens.textMuted,
            ),
            const SizedBox(height: 12),
            Text('No matching services', style: DesignTokens.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Try adjusting the filters or search for a different service category.',
              textAlign: TextAlign.center,
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 56),
            const SizedBox(height: 12),
            Text('Unable to load results', style: DesignTokens.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Please check your connection and try again.\n$error',
              textAlign: TextAlign.center,
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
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

  List<_ProviderSearchGroup> _resolveProviderGroups(
    List<_ResolvedSearchResult> results, {
    String? preferredProviderId,
  }) {
    final Map<String, _ProviderSearchGroupBuilder> grouped =
        <String, _ProviderSearchGroupBuilder>{};

    for (final result in results) {
      final provider = _providerFromResult(result);
      if (provider == null) continue;

      final existing = grouped[provider.id];
      if (existing == null) {
        grouped[provider.id] = _ProviderSearchGroupBuilder(
          provider: provider,
          primaryResult: result,
          allResults: <_ResolvedSearchResult>[result],
        );
        continue;
      }

      existing.allResults.add(result);
      if (_isBetterPrimaryResult(result, existing.primaryResult)) {
        existing.primaryResult = result;
      }
    }

    final groups = grouped.values
        .map(
          (builder) => _ProviderSearchGroup(
            provider: builder.provider,
            primaryResult: builder.primaryResult,
            allResults: builder.allResults,
            isPreferredProvider: preferredProviderId != null &&
                preferredProviderId.isNotEmpty &&
                builder.provider.id == preferredProviderId,
          ),
        )
        .toList(growable: false);

    groups.sort((a, b) {
      if (a.isPreferredProvider != b.isPreferredProvider) {
        return a.isPreferredProvider ? -1 : 1;
      }

      final distanceA = a.primaryResult.legacyService.distanceKm ?? double.infinity;
      final distanceB = b.primaryResult.legacyService.distanceKm ?? double.infinity;
      final distanceComparison = distanceA.compareTo(distanceB);
      if (distanceComparison != 0) return distanceComparison;

      final ratingComparison = b.provider.rating.compareTo(a.provider.rating);
      if (ratingComparison != 0) return ratingComparison;

      return b.matchCount.compareTo(a.matchCount);
    });

    return groups;
  }

  bool _isBetterPrimaryResult(
    _ResolvedSearchResult candidate,
    _ResolvedSearchResult current,
  ) {
    final candidateDistance = candidate.legacyService.distanceKm ?? double.infinity;
    final currentDistance = current.legacyService.distanceKm ?? double.infinity;
    if (candidateDistance != currentDistance) {
      return candidateDistance < currentDistance;
    }

    final candidateRating = candidate.legacyService.averageRating;
    final currentRating = current.legacyService.averageRating;
    if (candidateRating != currentRating) {
      return candidateRating > currentRating;
    }

    return candidate.legacyService.totalBookings > current.legacyService.totalBookings;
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
          builder: (_) => ServiceOverviewPage(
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
        builder: (_) => ServiceDetailPage(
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

        ),
      ),
    );
  }

  Future<void> _openMainCategory(MainCategory category) async {
    await HomigoeHaptics.selectionChanged();
    ref
        .read(searchInteractionTrackerProvider.notifier)
        .recordMainCategoryTap(id: category.id, label: category.name);
    ref
        .read(serviceSearchControllerProvider.notifier)
        .updateText(category.name);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VisualSubcategoryPage(mainCategory: category),
      ),
    );
  }

  Future<void> _openSubCategory(
    MainCategory mainCategory,
    SubCategory subCategory,
  ) async {
    await HomigoeHaptics.selectionChanged();
    ref
        .read(searchInteractionTrackerProvider.notifier)
        .recordSubCategoryTap(id: subCategory.id, label: subCategory.name);
    ref
        .read(serviceSearchControllerProvider.notifier)
        .updateText(subCategory.name);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VisualSubcategoryPage(
          mainCategory: mainCategory,
          initialSubCategoryId: subCategory.id,
        ),
      ),
    );
  }

  ServiceProvider? _providerFromResult(_ResolvedSearchResult result) {
    final service = result.legacyService;
    final providerId = service.providerId;
    if (providerId == null || providerId.trim().isEmpty) {
      return null;
    }

    return ServiceProvider(
      id: providerId,
      name: service.providerName?.trim().isNotEmpty == true
          ? service.providerName!.trim()
          : 'Provider',
      category: result.subCategory?.name ?? service.category,
      photoUrl: service.providerPhotoUrl,
      rating: service.providerRating ?? service.averageRating,
      reviewCount: service.totalBookings,
      isAvailable: service.providerOnline,
      isVerified: service.providerVerified,
      services: <String>[result.domainService?.name ?? service.serviceName],
    );
  }

  void _openProviderDetail(BuildContext context, _ResolvedSearchResult result) {
    final provider = _providerFromResult(result);
    if (provider == null) return;
    _openProviderProfile(context, provider);
  }

  void _openProviderProfile(BuildContext context, ServiceProvider provider) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProviderDetailsPage(provider: provider),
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
    this.provider,
    this.onProviderTap,
    this.onMainCategoryTap,
    this.onSubCategoryTap,
  });

  final _ResolvedSearchResult result;
  final IconData icon;
  final String priceLabel;
  final VoidCallback onTap;
  final ServiceProvider? provider;
  final VoidCallback? onProviderTap;
  final VoidCallback? onMainCategoryTap;
  final VoidCallback? onSubCategoryTap;

  @override
  Widget build(BuildContext context) {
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
    final canOpenProvider = provider != null && onProviderTap != null;

    return ModernCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spacing16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: DesignTokens.primary.withValues(alpha: 0.12),
                ),
                child: Icon(icon, color: DesignTokens.primary),
              ),
              const SizedBox(width: DesignTokens.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceName,
                      style: DesignTokens.titleMedium.copyWith(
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
                              color: DesignTokens.primary,
                              onTap: onMainCategoryTap,
                            ),
                          if (subCategoryName != null)
                            _CategoryChip(
                              label: subCategoryName,
                              color: DesignTokens.secondary,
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
                      style: DesignTokens.bodyMedium.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                    if (canOpenProvider) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 16,
                            color: DesignTokens.primary,
                          ),
                          Text(
                            provider!.name,
                            style: DesignTokens.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: onProviderTap,
                            icon: const Icon(Icons.person_outline, size: 16),
                            label: const Text('View provider'),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 0,
                              ),
                              minimumSize: const Size(0, 28),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          priceLabel,
                          style: DesignTokens.titleMedium.copyWith(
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
                              style: DesignTokens.bodyMedium,
                            ),
                          ],
                        ),
                        Text(
                          bookingsLabel,
                          style: DesignTokens.bodySmall.copyWith(
                            color: DesignTokens.textMuted,
                          ),
                        ),
                        if (distanceLabel != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.place_outlined,
                                size: 18,
                                color: DesignTokens.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                distanceLabel,
                                style: DesignTokens.bodySmall.copyWith(
                                  color: DesignTokens.textMuted,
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
                color: DesignTokens.borderSubtle,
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

class _ProviderSearchGroupBuilder {
  _ProviderSearchGroupBuilder({
    required this.provider,
    required this.primaryResult,
    required this.allResults,
  });

  final ServiceProvider provider;
  _ResolvedSearchResult primaryResult;
  final List<_ResolvedSearchResult> allResults;
}

class _ProviderSearchGroup {
  const _ProviderSearchGroup({
    required this.provider,
    required this.primaryResult,
    required this.allResults,
    this.isPreferredProvider = false,
  });

  final ServiceProvider provider;
  final _ResolvedSearchResult primaryResult;
  final List<_ResolvedSearchResult> allResults;
  final bool isPreferredProvider;

  int get matchCount => allResults.length;

  List<String> get serviceNames {
    final names = <String>{};
    for (final result in allResults) {
      names.add(result.domainService?.name ?? result.legacyService.serviceName);
      if (names.length >= 3) break;
    }
    return names.toList(growable: false);
  }
}

class _ProviderResultCard extends StatelessWidget {
  const _ProviderResultCard({
    required this.group,
    required this.onTap,
    required this.onPrimaryServiceTap,
  });

  final _ProviderSearchGroup group;
  final VoidCallback onTap;
  final VoidCallback onPrimaryServiceTap;

  @override
  Widget build(BuildContext context) {
    final provider = group.provider;
    final primaryServiceName =
        group.primaryResult.domainService?.name ?? group.primaryResult.legacyService.serviceName;
    final distanceKm = group.primaryResult.legacyService.distanceKm;
    final distanceLabel = distanceKm == null
        ? null
        : '${distanceKm >= 10 ? distanceKm.round() : distanceKm.toStringAsFixed(1)} km away';
    final isPreferred = group.isPreferredProvider;

    return ModernCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spacing16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
              border: isPreferred
                  ? Border.all(
                      color: DesignTokens.primary.withValues(alpha: 0.45),
                      width: 1.2,
                    )
                  : null,
              color: isPreferred
                  ? DesignTokens.primary.withValues(alpha: 0.04)
                  : null,
            ),
            padding: const EdgeInsets.all(DesignTokens.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isPreferred) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: DesignTokens.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'From selected provider',
                      style: DesignTokens.labelSmall.copyWith(
                        color: DesignTokens.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: DesignTokens.primary.withValues(alpha: 0.12),
                      backgroundImage: provider.photoUrl != null
                          ? NetworkImage(provider.photoUrl!)
                          : null,
                      child: provider.photoUrl == null
                          ? Icon(Icons.person, color: DesignTokens.primary)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  provider.name,
                                  style: DesignTokens.titleMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (provider.isVerified)
                                Icon(
                                  Icons.verified,
                                  size: 18,
                                  color: DesignTokens.success,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              _MiniStat(
                                icon: Icons.star_rounded,
                                label: provider.rating.toStringAsFixed(1),
                                color: Colors.amber.shade700,
                              ),
                              _MiniStat(
                                icon: provider.isAvailable
                                    ? Icons.check_circle_outline
                                    : Icons.schedule,
                                label: provider.isAvailable ? 'Available' : 'Offline',
                                color: provider.isAvailable
                                    ? DesignTokens.success
                                    : DesignTokens.textMuted,
                              ),
                              _MiniStat(
                                icon: Icons.work_outline,
                                label: '${group.matchCount} services',
                                color: DesignTokens.primary,
                              ),
                              if (distanceLabel != null)
                                _MiniStat(
                                  icon: Icons.place_outlined,
                                  label: distanceLabel,
                                  color: DesignTokens.textMuted,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final name in group.serviceNames)
                      Chip(
                        label: Text(name),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        side: BorderSide.none,
                        backgroundColor: DesignTokens.primary.withValues(alpha: 0.10),
                        labelStyle: DesignTokens.bodySmall.copyWith(
                          color: DesignTokens.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 360;
                    final topMatchText = Text(
                      'Top match: $primaryServiceName',
                      maxLines: compact ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: DesignTokens.bodySmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          topMatchText,
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: onPrimaryServiceTap,
                            child: const Text('View service'),
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: topMatchText),
                        TextButton(
                          onPressed: onPrimaryServiceTap,
                          child: const Text('View service'),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: DesignTokens.bodySmall.copyWith(color: color),
        ),
      ],
    );
  }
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

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
