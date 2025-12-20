import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../categories/domain/models/main_category.dart';
import '../../../categories/presentation/providers/category_providers.dart';

class CategoryStripSection extends ConsumerWidget {
  final Function(MainCategory) onCategoryTap;

  const CategoryStripSection({
    super.key,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(availableCategoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cleaning_services_outlined, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text("No active services found"),
                    Text("(Check location permissions)", style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          );
        }

        final orderedCategories = List<MainCategory>.from(categories)
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        return SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // No "Categories" title needed for Blinkit style - it's intuitive
              SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 100, // Fixed height for strip
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: orderedCategories.length,
                  separatorBuilder: (_, __) => SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final category = orderedCategories[index];
                    return _CategoryStripItem(
                      category: category,
                      onTap: () => onCategoryTap(category),
                    );
                  },
                ),
              ),
              SizedBox(height: AppSpacing.sm),
            ],
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()), // Skeleton later
      error: (e, s) => SliverToBoxAdapter(child: Center(child: Text('Error loading services: $e', style: const TextStyle(color: Colors.red)))),
    );
  }
}

class _CategoryStripItem extends StatelessWidget {
  final MainCategory category;
  final VoidCallback onTap;

  const _CategoryStripItem({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon Container
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08), // Very subtle tint
              borderRadius: BorderRadius.circular(16), // Squircle
            ),
            padding: const EdgeInsets.all(12),
            child: Center(
               // Fallback icon logic if URL is empty, though real app uses URLs
               // Using logic similar to HomeServicesSection
               child: category.imageUrl.isNotEmpty
                   ? Image.network(category.imageUrl, fit: BoxFit.contain) 
                   : Icon(Icons.category_outlined, color: Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(height: 8),
          // Label
          SizedBox(
            width: 70, // Slightly wider than icon to allow wrapping
            child: Text(
              category.name,
              style: AppTextStyles.labelSmall.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
