import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';

/// Advanced search filters model
class SearchFilters {
  final double? minPrice;
  final double? maxPrice;
  final double? distanceRadius; // in km
  final String? dateFilter; // 'same-day', 'next-day', 'custom'
  final List<String> selectedRatings; // ['5', '4', '3', etc]
  final String sortBy; // 'relevance', 'price-low', 'price-high', 'rating'

  SearchFilters({
    this.minPrice,
    this.maxPrice,
    this.distanceRadius,
    this.dateFilter,
    this.selectedRatings = const [],
    this.sortBy = 'relevance',
  });

  SearchFilters copyWith({
    double? minPrice,
    double? maxPrice,
    double? distanceRadius,
    String? dateFilter,
    List<String>? selectedRatings,
    String? sortBy,
  }) {
    return SearchFilters(
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      distanceRadius: distanceRadius ?? this.distanceRadius,
      dateFilter: dateFilter ?? this.dateFilter,
      selectedRatings: selectedRatings ?? this.selectedRatings,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

/// Advanced search filters bottom sheet
class AdvancedSearchFilters extends StatefulWidget {
  final SearchFilters currentFilters;
  final Function(SearchFilters) onFiltersApplied;

  const AdvancedSearchFilters({
    super.key,
    required this.currentFilters,
    required this.onFiltersApplied,
  });

  @override
  State<AdvancedSearchFilters> createState() => _AdvancedSearchFiltersState();
}

class _AdvancedSearchFiltersState extends State<AdvancedSearchFilters> {
  late SearchFilters _filters;

  @override
  void initState() {
    super.initState();
    _filters = widget.currentFilters;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: EdgeInsets.only(top: AppSpacing.md),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outline.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Text(
                      'Filters',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    // Price Range Filter
                    _FilterSection(
                      title: 'Price Range',
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: '₹ Min',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    _filters = _filters.copyWith(
                                      minPrice: double.tryParse(value),
                                    );
                                  },
                                ),
                              ),
                              SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: '₹ Max',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    _filters = _filters.copyWith(
                                      maxPrice: double.tryParse(value),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    // Distance Filter
                    _FilterSection(
                      title: 'Distance (km)',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Slider(
                              value: _filters.distanceRadius ?? 5,
                              min: 1,
                              max: 50,
                              divisions: 49,
                              label: '${(_filters.distanceRadius ?? 5).toStringAsFixed(1)} km',
                              onChanged: (value) {
                                setState(() {
                                  _filters = _filters.copyWith(
                                    distanceRadius: value,
                                  );
                                });
                              },
                            ),
                          ),
                          SizedBox(width: AppSpacing.md),
                          Text(
                            '${(_filters.distanceRadius ?? 5).toStringAsFixed(1)} km',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    // Date Filter
                    _FilterSection(
                      title: 'Availability',
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          _FilterChip(
                            label: 'Same Day',
                            isSelected: _filters.dateFilter == 'same-day',
                            onTap: () {
                              setState(() {
                                _filters = _filters.copyWith(
                                  dateFilter: 'same-day',
                                );
                              });
                            },
                          ),
                          _FilterChip(
                            label: 'Next Day',
                            isSelected: _filters.dateFilter == 'next-day',
                            onTap: () {
                              setState(() {
                                _filters = _filters.copyWith(
                                  dateFilter: 'next-day',
                                );
                              });
                            },
                          ),
                          _FilterChip(
                            label: 'Custom',
                            isSelected: _filters.dateFilter == 'custom',
                            onTap: () {
                              setState(() {
                                _filters = _filters.copyWith(
                                  dateFilter: 'custom',
                                );
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    // Rating Filter
                    _FilterSection(
                      title: 'Rating',
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        children: ['5★', '4★', '3★', '2★'].map((rating) {
                          return _FilterChip(
                            label: rating,
                            isSelected: _filters.selectedRatings.contains(rating),
                            onTap: () {
                              setState(() {
                                final ratings = List<String>.from(_filters.selectedRatings);
                                if (ratings.contains(rating)) {
                                  ratings.remove(rating);
                                } else {
                                  ratings.add(rating);
                                }
                                _filters = _filters.copyWith(selectedRatings: ratings);
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    // Sort By
                    _FilterSection(
                      title: 'Sort By',
                      child: DropdownButton<String>(
                        value: _filters.sortBy,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: 'relevance',
                            child: Text('Relevance'),
                          ),
                          DropdownMenuItem(
                            value: 'price-low',
                            child: Text('Price: Low to High'),
                          ),
                          DropdownMenuItem(
                            value: 'price-high',
                            child: Text('Price: High to Low'),
                          ),
                          DropdownMenuItem(
                            value: 'rating',
                            child: Text('Top Rated'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _filters = _filters.copyWith(sortBy: value);
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              // Apply Button
              Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          widget.onFiltersApplied(_filters);
                          Navigator.pop(context);
                        },
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _FilterSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        child,
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: colorScheme.surfaceContainerHighest,
      selectedColor: colorScheme.primary,
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
