import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:customer_app/data/models/service_model.dart';
import 'package:customer_app/features/search/application/service_search_controller.dart';
import 'package:customer_app/features/services/presentation/pages/service_detail_page.dart';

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
        ref.read(serviceSearchControllerProvider.notifier)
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

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(serviceSearchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Hero(
          tag: 'search-bar',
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
                data: (services) => _buildResultsList(context, services),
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
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Switch(
              value: _priceFilterEnabled,
              onChanged: _togglePriceFilter,
            ),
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
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Any'),
              selected: _selectedRatingBand == null,
              onSelected: (value) => _toggleRating(value ? null : _selectedRatingBand),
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
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            Text('${_radiusKm.toStringAsFixed(0)} km', style: theme.textTheme.bodySmall),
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

  Widget _buildResultsList(BuildContext context, List<ServiceModel> services) {
    if (services.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        return _ServiceResultCard(
          service: service,
          distanceKm: service.distanceKm,
          icon: _iconFromString(service.icon),
          priceLabel: _formatPrice(service.basePriceInDollars),
          onTap: () => _openServiceDetail(context, service),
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
            Icon(Icons.search_off, size: 56, color: theme.colorScheme.secondary),
            const SizedBox(height: 12),
            Text('No matching services', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Try adjusting the filters or search for a different service category.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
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
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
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

  void _openServiceDetail(BuildContext context, ServiceModel service) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServiceDetailPage(
          serviceName: service.serviceName,
          serviceDescription: service.description,
          serviceIcon: _iconFromString(service.icon),
          serviceGradient: LinearGradient(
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
    required this.service,
    required this.distanceKm,
    required this.icon,
    required this.priceLabel,
    required this.onTap,
  });

  final ServiceModel service;
  final double? distanceKm;
  final IconData icon;
  final String priceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratingLabel = service.averageRating.toStringAsFixed(1);
    final bookingsLabel = service.totalBookings > 0
        ? '${service.totalBookings}+ bookings'
        : 'New service';
    final distanceLabel = distanceKm != null
        ? '${distanceKm! >= 10 ? distanceKm!.round() : distanceKm!.toStringAsFixed(1)} km away'
        : null;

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
                child: Icon(
                  icon,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.serviceName,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          priceLabel,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.star_rounded, color: Colors.amber.shade600, size: 18),
                        const SizedBox(width: 4),
                        Text(ratingLabel, style: theme.textTheme.bodyMedium),
                        const SizedBox(width: 8),
                        Text(
                          bookingsLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                          ),
                        ),
                        const Spacer(),
                        if (distanceLabel != null)
                          Row(
                            children: [
                              Icon(Icons.place_outlined, size: 18, color: theme.colorScheme.primary),
                              const SizedBox(width: 4),
                              Text(
                                distanceLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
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
              Icon(Icons.chevron_right_rounded, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}