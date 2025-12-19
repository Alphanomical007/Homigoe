import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../../../shared/widgets/floating_search_button.dart';

import '../../../categories/domain/models/main_category.dart';
import '../../../categories/domain/models/service.dart';
import '../../../categories/domain/models/sub_category.dart';
import '../../../bookings/presentation/pages/booking_detail_screen.dart';
import '../../../bookings/presentation/providers/bookings_provider.dart';
import '../../../categories/presentation/pages/service_overview_page.dart';
import '../../../categories/presentation/pages/services_listing_page.dart';
import '../../../categories/presentation/pages/sub_categories_page.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../referral/presentation/pages/referral_screen.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import 'provider_map_page.dart';
import 'popular_services_page.dart';
import '../widgets/location_header.dart';
import '../../domain/models/promotional_banner.dart';
import '../../../notifications/services/job_alert_service.dart';
import '../widgets/home_sections.dart';

/// Overhauled home page - Rich service discovery hub
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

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
                    onPressed: () => _openCart(context),
                    tooltip: 'Cart',
                    icon: CircleAvatar(
                      radius: AppDimensions.avatarRadiusSm,
                      backgroundColor: colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(
                        Icons.shopping_cart_outlined,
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
            HomeJobAlertsSection(
              onAlertTap: _openJobAlert,
            ),

            // PROMOTIONAL BANNER CAROUSEL
            HomeBannerSection(
              onBannerTap: (banner) => _handleBannerTap(banner),
            ),

            // SERVICE GRID
            HomeServicesSection(
              onCategoryTap: _openCategory,
              onRefresh: () {
                ref.invalidate(mainCategoriesProvider);
                ref.invalidate(popularServicesProvider);
              },
              onMapTap: () => _openMap(context),
            ),

            // POPULAR SERVICES
            HomePopularSection(
              onServiceTap: _handlePopularServiceTap,
              onViewAllTap: () => _openPopularServices(context),
            ),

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

  void _openCart(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const CartPage(),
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

  Future<void> _handlePopularServiceTap(Service service) async {
    await HomigoeHaptics.selectionChanged();
    if (!mounted) return;

    final categoriesAsync = ref.read(mainCategoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? [];
    
    final parent = _findService(categories, service.id);
    if (parent != null) {
      final (mainCategory, subCategory, _) = parent;
      await _openService(mainCategory, subCategory, service);
    } else {
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('Service details unavailable')),
       );
    }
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

  Future<void> _handleBannerTap(PromotionalBanner banner) async {
    final messenger = ScaffoldMessenger.of(context);
    await HomigoeHaptics.selectionChanged();
    if (!mounted) return;

    final categoriesAsync = ref.read(mainCategoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? [];

    if (categories.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text('Cartegories loading... please wait.')),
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
}
