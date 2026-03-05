import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';


/// A rich "World" specifically for Restaurants and Dineout.
class DineoutWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  final String? initialSubCategoryId;

  const DineoutWorldPage({
    super.key,
    required this.mainCategory,
    this.initialSubCategoryId,
  });

  @override
  ConsumerState<DineoutWorldPage> createState() => _DineoutWorldPageState();
}

class _DineoutWorldPageState extends ConsumerState<DineoutWorldPage> {
  late ScrollController _scrollController;
  int _selectedFilterIndex = 0;

  final List<String> _filters = [
    'All',
    'Near Me',
    'Offers',
    'Fine Dining',
    'Cafes',
    'Buffet',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // Custom Hero Header
            SliverAppBar(
              expandedHeight: 240,
              pinned: true,
              backgroundColor: const Color(0xFFE53935), // Dineout Red
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 16, bottom: 16, right: 16),
                title: Text(
                  'Dineout',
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
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            const Color(0xFFE53935).withValues(alpha: 0.8),
                            const Color(0xFFE53935),
                          ],
                          stops: const [0.0, 0.6, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 60,
                      left: 16,
                      right: 16,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 16),
                            Icon(Icons.search, color: colorScheme.primary, size: 24),
                            const SizedBox(width: 12),
                            Text(
                              'Search for restaurants...',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Quick Filters (Pills)
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyFilterDelegate(
                filters: _filters,
                selectedIndex: _selectedFilterIndex,
                onSelected: (index) {
                  setState(() => _selectedFilterIndex = index);
                  HomigoeHaptics.lightImpact();
                },
                colorScheme: colorScheme,
              ),
            ),

            // Promotional Banner / Offers section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8E24AA), Color(0xFFE53935)],
                    ),
                    boxShadow: DesignTokens.shadowSm,
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -20,
                        bottom: -20,
                        child: Icon(
                          Icons.restaurant,
                          size: 100,
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'DINEOUT FLAT 50',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.red[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Flat 50% Off on Bill',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Prebook table to enjoy offers',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Main Content: Expandable Subcategories List
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final subCategory = widget.mainCategory.subCategories[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Card(
                        elevation: 0,
                        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
                        ),
                        child: Theme(
                          data: theme.copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            initiallyExpanded: index == 0 || index == 1,
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(widget.mainCategory.icon, color: colorScheme.primary),
                            ),
                            title: Text(
                              subCategory.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            childrenPadding: const EdgeInsets.only(bottom: 8),
                            children: subCategory.services.map((service) {
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    service.imageUrl,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 56,
                                      height: 56,
                                      color: colorScheme.secondaryContainer,
                                      child: Icon(Icons.restaurant, color: colorScheme.onSecondaryContainer),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  service.name,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  'Table Reservation \u2022 ${service.formattedDuration}',
                                  style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w500),
                                ),
                                trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                                onTap: () {
                                  HomigoeHaptics.lightImpact();
                                  // Open details
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: widget.mainCategory.subCategories.length,
                ),
              ),
            ),

            // Bottom padding for clear scrolling
            SliverPadding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 80),
            ),
          ],
        ),
      ),
    );
  }
}

class _StickyFilterDelegate extends SliverPersistentHeaderDelegate {
  final List<String> filters;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ColorScheme colorScheme;

  _StickyFilterDelegate({
    required this.filters,
    required this.selectedIndex,
    required this.onSelected,
    required this.colorScheme,
  });

  @override
  double get minExtent => 60.0;
  @override
  double get maxExtent => 60.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: colorScheme.surface,
      alignment: Alignment.center,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filters[index]),
              selected: isSelected,
              onSelected: (bool selected) {
                if (selected) {
                  onSelected(index);
                }
              },
              backgroundColor: colorScheme.surfaceContainerHighest,
              selectedColor: Colors.red[100],
              labelStyle: TextStyle(
                color: isSelected ? Colors.red[800] : colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: isSelected
                  ? BorderSide(color: Colors.red[300]!)
                  : BorderSide(color: colorScheme.outlineVariant),
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyFilterDelegate oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.filters != filters ||
        oldDelegate.colorScheme != colorScheme;
  }
}
