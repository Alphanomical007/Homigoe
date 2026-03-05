import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../categories/domain/models/main_category.dart';
import '../../../categories/presentation/providers/category_providers.dart';

class QuickModuleSection extends ConsumerStatefulWidget {
  const QuickModuleSection({
    super.key,
    required this.onCategoryTap,
    required this.onSearchShortcutTap,
  });

  static const List<String> featuredCategoryIds = <String>[
    'food-delivery',
    'mobility',
    'medicine',
    'beauty',
    'travel',
    'cleaning',
    'appliance',
  ];

  final void Function(MainCategory category) onCategoryTap;
  final void Function(String query) onSearchShortcutTap;

  @override
  ConsumerState<QuickModuleSection> createState() => _QuickModuleSectionState();
}

class _QuickModuleSectionState extends ConsumerState<QuickModuleSection> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(availableCategoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final ordered = List<MainCategory>.from(categories)
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        final featured = <MainCategory>[];
        for (final id in QuickModuleSection.featuredCategoryIds) {
          for (final category in ordered) {
            if (category.id == id) {
              featured.add(category);
              break;
            }
          }
        }

        final remainder = ordered
            .where((category) => !featured.any((item) => item.id == category.id))
            .toList(growable: false);

        final uniqueQuickEntries = <MainCategory>[];
        final seenQuickIds = <String>{};
        for (final category in <MainCategory>[...featured, ...remainder]) {
          if (seenQuickIds.add(category.id)) {
            uniqueQuickEntries.add(category);
          }
        }

        final allQuickEntries = uniqueQuickEntries;
        const int itemsPerPage = 10; // 5 columns * 2 rows
        final int pageCount = (allQuickEntries.length / itemsPerPage).ceil();

        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: DesignTokens.surfaceElevated,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
                    boxShadow: DesignTokens.shadowSm, // Subtle depth
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 180, // 2 rows * 80 + spacing
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPage = index;
                            });
                          },
                          itemCount: pageCount,
                          itemBuilder: (context, pageIndex) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                for (int column = 0; column < 5; column++) ...[
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width / 5 - 12,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        for (int row = 0; row < 2; row++) ...[
                                          Builder(
                                            builder: (context) {
                                              final itemIndex = pageIndex * itemsPerPage + column * 2 + row;
                                              if (itemIndex >= allQuickEntries.length) {
                                                return const SizedBox(height: 72);
                                              }
                                              final category = allQuickEntries[itemIndex];
                                              return SizedBox(
                                                height: 80,
                                                child: _QuickAccessIconItem(
                                                  category: category,
                                                  onTap: () => widget.onCategoryTap(category),
                                                ),
                                              );
                                            },
                                          ),
                                          if (row < 1)
                                            const SizedBox(height: AppSpacing.md),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                      if (pageCount > 1) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            pageCount,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _currentPage == index
                                    ? DesignTokens.primary
                                    : DesignTokens.primary.withValues(alpha: 0.2),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _SearchShortcutChip(
                      label: 'Near me',
                      onTap: () => widget.onSearchShortcutTap('nearby services'),
                    ),
                    _SearchShortcutChip(
                      label: 'Top rated',
                      onTap: () => widget.onSearchShortcutTap('top rated'),
                    ),
                    _SearchShortcutChip(
                      label: 'Fast booking',
                      onTap: () => widget.onSearchShortcutTap('quick booking'),
                    ),
                    _SearchShortcutChip(
                      label: 'Browse all',
                      onTap: () => widget.onSearchShortcutTap('all services'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: LinearProgressIndicator(minHeight: 2),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }
}

class _QuickAccessIconItem extends StatelessWidget {
  const _QuickAccessIconItem({
    required this.category,
    required this.onTap,
  });

  final MainCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      tween: Tween<double>(begin: 0.8, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: category.gradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: category.gradient.colors.first.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(category.icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: DesignTokens.labelSmall.copyWith(
                color: DesignTokens.textMedium,
                fontWeight: FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchShortcutChip extends StatelessWidget {
  const _SearchShortcutChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0.8, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: (value - 0.8) / 0.2, // Fade in as it scales
          child: Transform.scale(
            scale: value,
            child: child,
          ),
        );
      },
      child: ActionChip(
        label: Text(label),
        onPressed: onTap,
        backgroundColor: DesignTokens.surfaceMuted,
        side: BorderSide.none,
        labelStyle: DesignTokens.labelSmall.copyWith(
          color: DesignTokens.textMedium,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
