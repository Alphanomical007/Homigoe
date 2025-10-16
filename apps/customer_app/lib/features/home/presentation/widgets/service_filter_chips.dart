import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';

/// Service filter chip model
class ServiceFilter {
  final String id;
  final String label;
  final IconData icon;

  const ServiceFilter({
    required this.id,
    required this.label,
    required this.icon,
  });
}

/// Horizontal scrollable filter chips for service discovery
class ServiceFilterChips extends StatefulWidget {
  final Function(String filterId) onFilterChanged;
  final String initialFilter;

  const ServiceFilterChips({
    super.key,
    required this.onFilterChanged,
    this.initialFilter = 'all',
  });

  @override
  State<ServiceFilterChips> createState() => _ServiceFilterChipsState();
}

class _ServiceFilterChipsState extends State<ServiceFilterChips> {
  late String _selectedFilter;

  static final List<ServiceFilter> defaultFilters = [
    const ServiceFilter(id: 'all', label: 'All', icon: Icons.apps_outlined),
    const ServiceFilter(id: 'popular', label: 'Popular', icon: Icons.trending_up),
    const ServiceFilter(id: 'trending', label: 'Trending', icon: Icons.local_fire_department_outlined),
    const ServiceFilter(id: 'nearby', label: 'Nearby', icon: Icons.location_on_outlined),
    const ServiceFilter(id: 'new', label: 'New', icon: Icons.new_releases_outlined),
    const ServiceFilter(id: 'rated', label: 'Top Rated', icon: Icons.star_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: defaultFilters.length,
        separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final filter = defaultFilters[index];
          final isSelected = filter.id == _selectedFilter;

          return FilterChipButton(
            filter: filter,
            isSelected: isSelected,
            onTap: () {
              setState(() {
                _selectedFilter = filter.id;
              });
              widget.onFilterChanged(filter.id);
            },
          );
        },
      ),
    );
  }
}

/// Individual filter chip button
class FilterChipButton extends StatelessWidget {
  final ServiceFilter filter;
  final bool isSelected;
  final VoidCallback onTap;

  const FilterChipButton({
    super.key,
    required this.filter,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md + AppSpacing.xs,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(24),
            border: isSelected
                ? null
                : Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.2),
                    width: 1,
                  ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                filter.icon,
                size: 18,
                color: isSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
              ),
              SizedBox(width: AppSpacing.xs),
              Text(
                filter.label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isSelected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
