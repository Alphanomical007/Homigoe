import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';

import '../../../categories/domain/models/main_category.dart';
import '../../../categories/domain/models/sub_category.dart';
import '../../../categories/presentation/providers/category_providers.dart';

class FeaturedCategorySections extends ConsumerWidget {
  const FeaturedCategorySections({
    super.key,
    required this.onSubCategoryTap,
    required this.onCategoryTap,
  });

  final void Function(MainCategory, SubCategory) onSubCategoryTap;
  final void Function(MainCategory) onCategoryTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(availableCategoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

        final foodCategory = categories.where((c) => c.id == 'food-delivery').firstOrNull;
        final dineoutCategory = categories.where((c) => c.id == 'dineout' || c.id == 'restaurants').firstOrNull;

        return SliverList(
          delegate: SliverChildListDelegate([
            if (foodCategory != null && foodCategory.subCategories.isNotEmpty)
              _buildFoodSection(context, foodCategory),
            if (dineoutCategory != null && dineoutCategory.subCategories.isNotEmpty)
              _buildDineoutSection(context, dineoutCategory),
          ]),
        );
      },
      loading: () => const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }

  Widget _buildFoodSection(BuildContext context, MainCategory category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order our best food options',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.grey.withValues(alpha: 0.2),
                    child: const Icon(Icons.arrow_back, size: 16, color: Colors.black54),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => onCategoryTap(category),
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.grey.withValues(alpha: 0.2),
                      child: const Icon(Icons.arrow_forward, size: 16, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(
          height: 120, // Enough for circular image + text
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            itemCount: category.subCategories.length,
            itemBuilder: (context, index) {
              final sub = category.subCategories[index];
              return GestureDetector(
                onTap: () => onSubCategoryTap(category, sub),
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: NetworkImage(sub.imageUrl.isNotEmpty ? sub.imageUrl : category.imageUrl),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        sub.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  Widget _buildDineoutSection(BuildContext context, MainCategory category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Discover best restaurants',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              InkWell(
                onTap: () => onCategoryTap(category),
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.grey.withValues(alpha: 0.2),
                  child: const Icon(Icons.arrow_forward, size: 16, color: Colors.black54),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 250, 
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            itemCount: category.subCategories.length,
            itemBuilder: (context, index) {
              final sub = category.subCategories[index];
              return GestureDetector(
                onTap: () => onSubCategoryTap(category, sub),
                child: Container(
                  width: 280,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                           BoxShadow(
                             color: Colors.black.withValues(alpha: 0.05),
                             blurRadius: 10,
                             offset: const Offset(0, 4),
                           ),
                    ]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            image: DecorationImage(
                              image: NetworkImage(sub.imageUrl.isNotEmpty ? sub.imageUrl : category.imageUrl),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sub.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              sub.description,
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
