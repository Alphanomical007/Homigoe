import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../../../shared/widgets/floating_search_button.dart';

import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../categories/domain/models/main_category.dart';
import '../../../categories/domain/models/service.dart';
import '../../../categories/domain/models/sub_category.dart';
import '../../../bookings/presentation/pages/booking_detail_screen.dart';
import '../../../bookings/presentation/providers/bookings_provider.dart';
import '../../../categories/presentation/pages/service_overview_page.dart';
import '../../../categories/presentation/pages/services_listing_page.dart';
import '../../../categories/presentation/pages/sub_categories_page.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../referral/presentation/pages/referral_screen.dart';
import 'provider_map_page.dart';
import 'popular_services_page.dart';
import '../widgets/location_header.dart';
import '../widgets/main_category_card.dart';
import '../widgets/promotional_banner_card.dart';
import '../widgets/popular_service_preview_card.dart';
import '../../domain/models/promotional_banner.dart';
import '../../../notifications/services/job_alert_service.dart';

/// Overhauled home page - Rich service discovery hub
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final PageController _bannerController = PageController();
  int _currentBannerIndex = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final categoriesAsync = ref.watch(mainCategoriesProvider);
    final categories = categoriesAsync.maybeWhen(
      data: (value) => value,
      orElse: () => const <MainCategory>[],
    );
    final List<MainCategory> orderedCategories = List<MainCategory>.from(
      categories,
    )..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    final popularServicesAsync = ref.watch(popularServicesProvider);
    final popularServices = popularServicesAsync.maybeWhen(
      data: (value) => value,
      orElse: () => const <Service>[],
    );
    final promotionalBanners =
      PromotionalBannerData.fallbackBanners
        .where((banner) => banner.isCurrentlyActive)
        .toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    final jobAlertsAsync = ref.watch(activeJobAlertsProvider);
    final jobAlerts = jobAlertsAsync.maybeWhen(
      data: (value) => value,
      orElse: () => const <JobAlert>[],
    );

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: <Widget>[
            // LOCATION HEADER APP BAR
            SliverAppBar(
              pinned: true,
              floating: false,
              automaticallyImplyLeading: false,
              centerTitle: false,
              backgroundColor: colorScheme.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              titleSpacing: AppSpacing.md,
              toolbarHeight: AppDimensions.appBarToolbarHeight,
              title: const LocationHeader(),
              actions: <Widget>[
                Padding(
                  padding: EdgeInsets.only(right: AppSpacing.md),
                  child: IconButton(
                    onPressed: () => _openProfile(context),
                    tooltip: 'Profile',
                    icon: CircleAvatar(
                      radius: AppDimensions.avatarRadiusSm,
                      backgroundColor: colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(
                        Icons.person_outline,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
              // TAPPABLE SEARCH BAR
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(
                  AppDimensions.searchBarHeight + AppSpacing.xl,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Hero(
                    tag: 'home-tab-search-bar',
                    child: GestureDetector(
                      onTap: () => _openSearch(context),
                      child: Container(
                        height: AppDimensions.searchBarHeight,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: AppSpacing.radiusXxl,
                          border: Border.all(
                            color: colorScheme.outline.withValues(alpha: 0.3),
                            width: AppDimensions.borderNormal,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            AppSpacing.hGapMd,
                            Icon(
                              Icons.search_rounded,
                              size: AppDimensions.iconMd,
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                            ),
                            SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                            Text(
                              'Search for services...',
                              style: TextStyle(
                                fontSize: 16,
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),



            // JOB ALERTS
            if (jobAlerts.isNotEmpty)
              SliverPadding(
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
                      return Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Material(
                          color: _getAlertColor(alert.type).withValues(alpha: 0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: _getAlertColor(alert.type).withValues(alpha: 0.3),
                            ),
                          ),
                          child: InkWell(
                            onTap: () => _openJobAlert(alert),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Icon(
                                    _getAlertIcon(alert.type),
                                    color: _getAlertColor(alert.type),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          alert.title,
                                          style: theme.textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: _getAlertColor(alert.type),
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
              ),

            // PROMOTIONAL BANNER CAROUSEL
            if (promotionalBanners.isNotEmpty) ...[
              SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              SliverToBoxAdapter(
                child: SizedBox(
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
                          onTap: () =>
                              _handleBannerTap(banner, orderedCategories),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Banner indicators
              SliverToBoxAdapter(
                child: Padding(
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
              ),
            ],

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
                      onPressed: () => _openMap(context),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Map View'),
                    ),
                  ],
                ),
              ),
            ),

            // SERVICE GRID
            if (orderedCategories.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: categoriesAsync.when(
                  data: (_) => EmptyStateCard(
                    icon: Icons.category_outlined,
                    title: 'No Services Yet',
                    message:
                        "We're working hard to bring you amazing services. Check back soon!",
                    actionLabel: 'Refresh',
                    onAction: () => ref.invalidate(mainCategoriesProvider),
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator.adaptive()),
                  error: (error, _) => EmptyStateCard(
                    icon: Icons.wifi_tethering_error_rounded,
                    title: 'Unable to load services',
                    message: error.toString(),
                    actionLabel: 'Retry',
                    onAction: () => ref.invalidate(mainCategoriesProvider),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final category = orderedCategories[index];
                    return MainCategoryCard(
                      category: category,
                      onTap: () => _openCategory(category),
                    );
                  }, childCount: orderedCategories.length),
                ),
              ),

            if (popularServices.isNotEmpty && orderedCategories.isNotEmpty) ...[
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
                        onPressed: () => _openPopularServices(context),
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
                      final parent = _findService(categories, service.id);
                      if (parent == null) return const SizedBox();
                      final (mainCategory, subCategory, _) = parent;
                      return PopularServicePreviewCard(
                        service: service,
                        onTap: () =>
                            _openService(mainCategory, subCategory, service),
                      );
                    },
                    separatorBuilder: (_, __) => SizedBox(width: AppSpacing.md),
                    itemCount: popularServices.length,
                  ),
                ),
              ),
            ],

            // BOTTOM PADDING
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + AppSpacing.xxl,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingSearchButton(
        onSearchPressed: () => _openSearch(context),
        onSearchChanged: (query) {
          // Handle search query changes
        },
      ),
    );
  }

  void _openMap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProviderMapPage(),
      ),
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SearchScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const ProfilePage(),
      ),
    );
  }

  Future<void> _openCategory(MainCategory category) async {
    final navigator = Navigator.of(context);
    await HomigoeHaptics.selectionChanged();
    if (!mounted) return;

    navigator.push(
      MaterialPageRoute(
        builder: (_) => SubCategoriesPage(mainCategory: category),
      ),
    );
  }

  Future<void> _openPopularServices(BuildContext context) async {
    final navigator = Navigator.of(context);
    await HomigoeHaptics.selectionChanged();
    if (!mounted) return;

    navigator.push(
      MaterialPageRoute(builder: (_) => const PopularServicesPage()),
    );
  }

  Future<void> _openJobAlert(JobAlert alert) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await HomigoeHaptics.selectionChanged();

    try {
      final booking = await ref
          .read(bookingDetailProvider(alert.bookingId).future);
      if (!mounted) return;
      await navigator.push(
        MaterialPageRoute(
          builder: (_) => BookingDetailScreen(booking: booking),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Unable to open booking right now. Please try again shortly.',
          ),
        ),
      );
    }
  }

  Future<void> _handleBannerTap(
    PromotionalBanner banner,
    List<MainCategory> categories,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    await HomigoeHaptics.selectionChanged();
    if (!mounted) return;

    if (categories.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text('No categories available right now.')),
      );
      return;
    }

    final targetId = banner.actionUrl;

    if (banner.actionType == 'service' && targetId != null) {
      final categoryMatch = _findMainCategory(categories, targetId);
      if (categoryMatch != null) {
        await _openCategory(categoryMatch);
        return;
      }

      final subCategoryMatch = _findSubCategory(categories, targetId);
      if (subCategoryMatch != null) {
        final (mainCategory, subCategory) = subCategoryMatch;
        await _openSubCategory(mainCategory, subCategory);
        return;
      }

      final serviceMatch = _findService(categories, targetId);
      if (serviceMatch != null) {
        final (mainCategory, subCategory, service) = serviceMatch;
        await _openService(mainCategory, subCategory, service);
        return;
      }

      await _openCategory(categories.first);
      return;
    }

    if (banner.actionType == 'screen' && targetId == 'referral') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ReferralScreen()),
      );
      return;
    }

    messenger.showSnackBar(SnackBar(content: Text('Opening: ${banner.title}')));
  }

  MainCategory? _findMainCategory(List<MainCategory> categories, String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  (MainCategory, SubCategory)? _findSubCategory(
    List<MainCategory> categories,
    String id,
  ) {
    for (final category in categories) {
      for (final subCategory in category.subCategories) {
        if (subCategory.id == id) {
          return (category, subCategory);
        }
      }
    }
    return null;
  }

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

  Future<void> _openSubCategory(
    MainCategory mainCategory,
    SubCategory subCategory,
  ) async {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServicesListingPage(
          mainCategory: mainCategory,
          subCategory: subCategory,
        ),
      ),
    );
  }

  Future<void> _openService(
    MainCategory mainCategory,
    SubCategory subCategory,
    Service service,
  ) async {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceOverviewPage(
          mainCategory: mainCategory,
          subCategory: subCategory,
          service: service,
        ),
      ),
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
