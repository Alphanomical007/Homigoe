import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../categories/domain/models/main_category.dart';
import '../../../categories/domain/models/service.dart';
import '../../../categories/domain/models/sub_category.dart';
import '../../../categories/presentation/pages/service_overview_page.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../categories/presentation/widgets/breadcrumb_navigation.dart';

class PopularServicesPage extends ConsumerWidget {
  const PopularServicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final categoriesAsync = ref.watch(mainCategoriesProvider);
    final popularServicesAsync = ref.watch(popularServicesProvider);

    final categories = categoriesAsync.maybeWhen(
      data: (value) => value,
      orElse: () => const <MainCategory>[],
    );
    final popularServices = popularServicesAsync.maybeWhen(
      data: (value) => value,
      orElse: () => const <Service>[],
    );
    final resolved = _resolvePopularServices(categories, popularServices);

    final bool showInitialLoader =
        resolved.isEmpty &&
        (categoriesAsync.isLoading || popularServicesAsync.isLoading);
    Object? loadError = categoriesAsync.maybeWhen(
      error: (error, _) => error,
      orElse: () => null,
    );
    loadError ??= popularServicesAsync.maybeWhen(
      error: (error, _) => error,
      orElse: () => null,
    );

    if (showInitialLoader) {
      return Scaffold(
        appBar: AppBar(title: const Text('Popular right now')),
        body: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Popular right now')),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: BreadcrumbNavigation(
                items: [
                  BreadcrumbItem(
                    label: 'Home',
                    onTap: () => Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst),
                  ),
                  const BreadcrumbItem(label: 'Popular right now'),
                ],
              ),
            ),
          ),
          if (resolved.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        loadError != null
                            ? Icons.wifi_tethering_error_rounded
                            : Icons.celebration_outlined,
                        size: 56,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        loadError != null
                            ? 'Unable to load popular services'
                            : 'No popular services to show yet',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loadError != null
                            ? loadError.toString()
                            : 'We will surface popular services as soon as enough activity is available.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xxl,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = resolved[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == resolved.length - 1 ? 0 : AppSpacing.md,
                    ),
                    child: _PopularServiceListTile(
                      entry: item,
                      onTap: () => _openService(context, item),
                    ),
                  );
                }, childCount: resolved.length),
              ),
            ),
        ],
      ),
    );
  }

  void _openService(BuildContext context, _ResolvedPopularService entry) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceOverviewPage(
          mainCategory: entry.mainCategory,
          subCategory: entry.subCategory,
          service: entry.service,
        ),
      ),
    );
  }

  List<_ResolvedPopularService> _resolvePopularServices(
    List<MainCategory> categories,
    List<Service> services,
  ) {
    final resolved = <_ResolvedPopularService>[];
    final seen = <String>{};

    for (final service in services) {
      if (!seen.add(service.id)) continue;
      var found = false;
      for (final mainCategory in categories) {
        for (final subCategory in mainCategory.subCategories) {
          for (final candidate in subCategory.services) {
            if (candidate.id == service.id) {
              resolved.add(
                _ResolvedPopularService(
                  mainCategory: mainCategory,
                  subCategory: subCategory,
                  service: candidate,
                ),
              );
              found = true;
              break;
            }
          }
          if (found) break;
        }
        if (found) break;
      }
    }

    return resolved;
  }
}

class _PopularServiceListTile extends StatelessWidget {
  const _PopularServiceListTile({required this.entry, required this.onTap});

  final _ResolvedPopularService entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final service = entry.service;
    final badgeColor = colorScheme.primary.withValues(alpha: 0.08);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  service.imageUrl,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 100,
                    height: 100,
                    alignment: Alignment.center,
                    color: colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            entry.subCategory.name,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: colorScheme.secondary.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: Colors.amber[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                service.formattedRating,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            service.formattedBasePrice,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResolvedPopularService {
  const _ResolvedPopularService({
    required this.mainCategory,
    required this.subCategory,
    required this.service,
  });

  final MainCategory mainCategory;
  final SubCategory subCategory;
  final Service service;
}
