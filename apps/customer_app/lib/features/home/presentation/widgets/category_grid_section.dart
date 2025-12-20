import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../categories/domain/models/main_category.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import 'main_category_card.dart';

class CategoryGridSection extends ConsumerWidget {
  final Function(MainCategory) onCategoryTap;

  const CategoryGridSection({
    super.key,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(availableCategoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final orderedCategories = List<MainCategory>.from(categories)
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        return SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.75, // Adjusted to prevent overlap
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final category = orderedCategories[index];
                return MainCategoryCard(
                  category: category,
                  onTap: () => onCategoryTap(category),
                );
              },
              childCount: orderedCategories.length,
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }
}


