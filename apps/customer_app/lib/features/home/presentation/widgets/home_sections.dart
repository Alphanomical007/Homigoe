import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';

import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../../shared/widgets/states/service_grid_skeleton.dart';
import '../../../categories/domain/models/main_category.dart';
import 'package:customer_app/features/categories/domain/models/service.dart';
import 'package:customer_app/features/categories/domain/models/sub_category.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../notifications/services/job_alert_service.dart';
import '../../domain/models/promotional_banner.dart';
import '../widgets/main_category_card.dart';
import '../widgets/promotional_banner_card.dart';
import '../widgets/popular_service_preview_card.dart';

// --- JOB ALERTS SECTION ---

class HomeJobAlertsSection extends ConsumerWidget {
  final Function(JobAlert) onAlertTap;

  const HomeJobAlertsSection({
    super.key,
    required this.onAlertTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobAlertsAsync = ref.watch(activeJobAlertsProvider);
    final theme = Theme.of(context);

    return jobAlertsAsync.when(
      data: (jobAlerts) {
        if (jobAlerts.isEmpty) return const SizedBox.shrink();

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final alert = jobAlerts[index];
                final color = _getAlertColor(alert.type);
                final icon = _getAlertIcon(alert.type);

                return Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Material(
                    color: color.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: color.withValues(alpha: 0.3),
                      ),
                    ),
                    child: InkWell(
                      onTap: () => onAlertTap(alert),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(icon, color: color),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    alert.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    alert.message,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              size: 16,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
              childCount: jobAlerts.length,
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }

  Color _getAlertColor(JobAlertType type) {
    switch (type) {
      case JobAlertType.info:
        return Colors.blue;
      case JobAlertType.success:
        return Colors.green;
      case JobAlertType.warning:
        return Colors.orange;
      case JobAlertType.error:
        return Colors.red;
    }
  }

  IconData _getAlertIcon(JobAlertType type) {
    switch (type) {
      case JobAlertType.info:
        return Icons.info_outline;
      case JobAlertType.success:
        return Icons.check_circle_outline;
      case JobAlertType.warning:
        return Icons.warning_amber_rounded;
      case JobAlertType.error:
        return Icons.error_outline;
    }
  }
}

// --- BANNER SECTION ---

class HomeBannerSection extends StatefulWidget {
  final Function(PromotionalBanner) onBannerTap;

  const HomeBannerSection({
    super.key,
    required this.onBannerTap,
  });

  @override
  State<HomeBannerSection> createState() => _HomeBannerSectionState();
}

class _HomeBannerSectionState extends State<HomeBannerSection> {
  final PageController _bannerController = PageController();
  int _currentBannerIndex = 0;

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final promotionalBanners =
      PromotionalBannerData.fallbackBanners
        .where((banner) => banner.isCurrentlyActive)
        .toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    if (promotionalBanners.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Column(
        children: [
          SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _bannerController,
              onPageChanged: (index) {
                setState(() {
                  _currentBannerIndex = index;
                });
              },
              itemCount: promotionalBanners.length,
              itemBuilder: (context, index) {
                final banner = promotionalBanners[index];
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: PromotionalBannerCard(
                    banner: banner,
                    onTap: () => widget.onBannerTap(banner),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                promotionalBanners.length,
                (index) => Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs / 2,
                  ),
                  width: _currentBannerIndex == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentBannerIndex == index
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- SERVICES GRID SECTION ---

class HomeServicesSection extends ConsumerWidget {
  final Function(MainCategory) onCategoryTap;
  final VoidCallback onRefresh;
  final VoidCallback onMapTap; // Passed down to keep header logic here if we move it

  const HomeServicesSection({
    super.key,
    required this.onCategoryTap,
    required this.onRefresh,
    required this.onMapTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(mainCategoriesProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return categoriesAsync.when(
      data: (categories) {
        final orderedCategories = List<MainCategory>.from(categories)
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        if (orderedCategories.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyStateCard(
              icon: Icons.category_outlined,
              title: 'No Services Yet',
              message: "We're working hard to bring you amazing services. Check back soon!",
              actionLabel: 'Refresh',
              onAction: onRefresh,
            ),
          );
        }

        return SliverMainAxisGroup(
          slivers: [
            // SECTION HEADER
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Services Near You',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          'Kolkata',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: onMapTap,
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Map View'),
                    ),
                  ],
                ),
              ),
            ),
            // GRID
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.85,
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
            ),
          ],
        );
      },
      loading: () => SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        sliver: SliverToBoxAdapter(child: ServiceGridSkeleton()),
      ),
      error: (error, _) => SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateCard(
          icon: Icons.wifi_tethering_error_rounded,
          title: 'Unable to load services',
          message: error.toString(),
          actionLabel: 'Retry',
          onAction: onRefresh,
        ),
      ),
    );
  }
}

// --- POPULAR SERVICES SECTION ---

class HomePopularSection extends ConsumerWidget {
  final Function(Service) onServiceTap;
  final VoidCallback onViewAllTap;

  const HomePopularSection({
    super.key,
    required this.onServiceTap,
    required this.onViewAllTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final popularServicesAsync = ref.watch(popularServicesProvider);
    final theme = Theme.of(context);

    return popularServicesAsync.when(
      data: (popularServices) {
        if (popularServices.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

        // Note: We need categories to resolve parent pointers, but 
        // passing categories strictly as props usually creates dependency.
        // Ideally the Service object has what we need or we resolve it here.
        // In the original code, it watched mainCategoriesProvider as well to find parents.
        // We will fetch it here to keep this self-contained.
        
        final categoriesAsync = ref.watch(mainCategoriesProvider);
        
        return categoriesAsync.maybeWhen(
          data: (categories) {
            if (categories.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

            return SliverMainAxisGroup(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xl,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Popular right now',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: onViewAllTap,
                          child: const Text('View all'),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 280,
                    child: ListView.separated(
                      padding: EdgeInsets.only(
                        left: AppSpacing.md,
                        right: AppSpacing.md,
                        bottom: AppSpacing.md,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final service = popularServices[index];
                        // Find logic (duplicated to avoid full passing)
                        var parent = _findService(categories, service.id);
                        if (parent == null) return const SizedBox();
                        
                        return PopularServicePreviewCard(
                          service: service,
                          onTap: () => onServiceTap(service),
                        );
                      },
                      separatorBuilder: (_, __) => SizedBox(width: AppSpacing.md),
                      itemCount: popularServices.length,
                    ),
                  ),
                ),
              ],
            );
          },
          orElse: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
        );
      },
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }

  // Simplified finder for just checking existence/parenting if needed for navigation
  // But wait, the original code used this to pass mainCategory/subCategory to the detail page.
  // The PopularServicePreviewCard just takes 'service'.
  // The 'onTap' needs the parents. 
  // We can just pass the service to the callback, and let the Parent/Controller resolve the parents 
  // OR we resolve it here. 
  // Since the callback defined in this widget is (Service) -> void, 
  // we assume the parent (HomePage) will resolve the navigation args.
  // BUT the original code did it INSIDE the builder.
  // Let's rely on the parent (HomePage) to have the categories data available (ref.read) when the callback fires.
  // So here inside the widget we just pass 'service'.
  
  (MainCategory, SubCategory, Service)? _findService(
    List<MainCategory> categories,
    String id,
  ) {
    for (final category in categories) {
      for (final subCategory in category.subCategories) {
        for (final service in subCategory.services) {
          if (service.id == id) {
            return (category, subCategory, service);
          }
        }
      }
    }
    return null;
  }
}
