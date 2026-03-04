import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../categories/domain/models/main_category.dart';
import '../../../categories/presentation/providers/category_providers.dart';

class QuickModuleSection extends ConsumerWidget {
  const QuickModuleSection({
    super.key,
    required this.onCategoryTap,
    required this.onSearchShortcutTap,
  });

  static const List<String> featuredCategoryIds = <String>[
    'food-delivery',
    'grocery',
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
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(availableCategoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final ordered = List<MainCategory>.from(categories)
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        final featured = <MainCategory>[];
        for (final id in featuredCategoryIds) {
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

        final quickEntries = uniqueQuickEntries.take(8).toList(growable: false);
        final allQuickEntries = uniqueQuickEntries;
        final spotlight = remainder.isNotEmpty
          ? remainder.take(3).toList(growable: false)
          : quickEntries.take(3).toList(growable: false);

        MainCategory? pickById(String id) {
          for (final item in ordered) {
            if (item.id == id) return item;
          }
          return null;
        }

        final scenarioEntries = <_ScenarioEntry>[
          _ScenarioEntry(
            title: 'Food now',
            subtitle: 'Fast local delivery',
            category: pickById('food-delivery') ?? quickEntries.first,
          ),
          _ScenarioEntry(
            title: 'Instant grocery',
            subtitle: 'Essentials at your door',
            category: pickById('grocery') ?? quickEntries[min(1, quickEntries.length - 1)],
          ),
          _ScenarioEntry(
            title: 'Book a ride',
            subtitle: 'Taxi & mobility',
            category: pickById('mobility') ?? quickEntries[min(2, quickEntries.length - 1)],
          ),
        ];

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
                Text(
                  'Quick access',
                  style: DesignTokens.titleMedium.copyWith(
                    color: DesignTokens.textHigh,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final int crossAxisCount = width < 320
                        ? 2
                        : width < 420
                            ? 3
                            : 4;
                    final double aspectRatio = width < 320 ? 0.95 : 0.86;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: quickEntries.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: DesignTokens.spacing12,
                        crossAxisSpacing: DesignTokens.spacing12,
                        childAspectRatio: aspectRatio,
                      ),
                      itemBuilder: (context, index) {
                        final category = quickEntries[index];
                        return _QuickModuleItem(
                          category: category,
                          onTap: () => onCategoryTap(category),
                          onLongPress: () => onSearchShortcutTap(category.name),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'All services',
                  style: DesignTokens.titleSmall.copyWith(
                    color: DesignTokens.textHigh,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: allQuickEntries.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final category = allQuickEntries[index];
                      return _QuickAccessIconItem(
                        category: category,
                        onTap: () => onCategoryTap(category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'For your day',
                  style: DesignTokens.titleSmall.copyWith(
                    color: DesignTokens.textHigh,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 108,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: scenarioEntries.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final entry = scenarioEntries[index];
                      return _ScenarioCard(
                        title: entry.title,
                        subtitle: entry.subtitle,
                        category: entry.category,
                        onTap: () => onCategoryTap(entry.category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 104,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: spotlight.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final category = spotlight[index];
                      return _SpotlightCard(
                        category: category,
                        onTap: () => onCategoryTap(category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _SearchShortcutChip(
                      label: 'Near me',
                      onTap: () => onSearchShortcutTap('nearby services'),
                    ),
                    _SearchShortcutChip(
                      label: 'Top rated',
                      onTap: () => onSearchShortcutTap('top rated'),
                    ),
                    _SearchShortcutChip(
                      label: 'Fast booking',
                      onTap: () => onSearchShortcutTap('quick booking'),
                    ),
                    _SearchShortcutChip(
                      label: 'Browse all',
                      onTap: () => onSearchShortcutTap('all services'),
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
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: LinearProgressIndicator(minHeight: 2),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }
}

class _QuickModuleItem extends StatelessWidget {
  const _QuickModuleItem({
    required this.category,
    required this.onTap,
    required this.onLongPress,
  });

  final MainCategory category;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: category.gradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: DesignTokens.shadowSm,
            ),
            child: Icon(category.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: DesignTokens.labelSmall.copyWith(
              color: DesignTokens.textMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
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
    return InkWell(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: category.gradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: DesignTokens.shadowSm,
              ),
              child: Icon(category.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: DesignTokens.labelSmall.copyWith(
                color: DesignTokens.textMedium,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({
    required this.category,
    required this.onTap,
  });

  final MainCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      onTap: onTap,
      child: Container(
        width: 168,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: category.gradient,
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(category.icon, color: Colors.white, size: 18),
            const SizedBox(height: 8),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DesignTokens.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              category.highlights.isNotEmpty
                  ? category.highlights.first
                  : 'Trusted professionals',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DesignTokens.labelSmall.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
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
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: DesignTokens.surfaceMuted,
      side: BorderSide.none,
      labelStyle: DesignTokens.labelSmall.copyWith(
        color: DesignTokens.textMedium,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ScenarioEntry {
  const _ScenarioEntry({
    required this.title,
    required this.subtitle,
    required this.category,
  });

  final String title;
  final String subtitle;
  final MainCategory category;
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final MainCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      onTap: onTap,
      child: Container(
        width: 196,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: category.gradient,
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          boxShadow: DesignTokens.shadowSm,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(category.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DesignTokens.bodyMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DesignTokens.labelSmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
