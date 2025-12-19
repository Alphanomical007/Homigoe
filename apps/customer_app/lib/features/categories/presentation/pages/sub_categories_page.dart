import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../widgets/breadcrumb_navigation.dart';
import '../widgets/sub_category_card.dart';
import 'services_listing_page.dart';

class SubCategoriesPage extends StatelessWidget {
  final MainCategory mainCategory;

  const SubCategoriesPage({
    super.key,
    required this.mainCategory,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final subCategories = List<SubCategory>.from(mainCategory.subCategories)
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    const bottomPadding = AppSpacing.xxl + AppSpacing.lg;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: colorScheme.surface,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16, right: 16),
              title: Text(
                mainCategory.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'category-image-${mainCategory.id}',
                    child: Image.network(
                      mainCategory.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => DecoratedBox(
                        decoration: BoxDecoration(gradient: mainCategory.gradient),
                        child: Icon(
                          mainCategory.icon,
                          size: 72,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BreadcrumbNavigation(
                    items: [
                      BreadcrumbItem(
                        label: 'Home',
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      BreadcrumbItem(label: mainCategory.name),
                    ],
                  ),
                  if (mainCategory.highlights.isNotEmpty) ...[
                    SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: mainCategory.highlights
                          .map(
                            (highlight) => Chip(
                              label: Text(highlight),
                              backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
                              side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.15)),
                              labelStyle: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.w600),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (subCategories.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'No services are available in this category yet.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, bottomPadding),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.78,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final subCategory = subCategories[index];
                    return SubCategoryCard(
                      subCategory: subCategory,
                      onTap: () => _openServices(context, subCategory),
                    );
                  },
                  childCount: subCategories.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openServices(BuildContext context, SubCategory subCategory) {
    HomigoeHaptics.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServicesListingPage(
          mainCategory: mainCategory,
          subCategory: subCategory,
        ),
      ),
    );
  }
}
