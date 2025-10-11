import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../services/presentation/pages/service_detail_page_v2.dart';
import '../../../categories/presentation/pages/sub_categories_page.dart';
import '../../../categories/domain/models/main_category.dart';
import '../../../categories/data/mock_category_repository.dart';
import '../widgets/location_header.dart';
import '../widgets/service_category_card.dart';
import '../widgets/promotional_banner_card.dart';
import '../../domain/models/service_category.dart';
import '../../domain/models/promotional_banner.dart';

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
    
    // Get demo data (in production, this would come from Firestore)
    final serviceCategories = ServiceCategoryData.demoCategories;
    final promotionalBanners = PromotionalBannerData.demoBanners
        .where((banner) => banner.isCurrentlyActive)
        .toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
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
                      backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                      child: Icon(Icons.person_outline, color: colorScheme.primary),
                    ),
                  ),
                ),
              ],
              // TAPPABLE SEARCH BAR
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(AppDimensions.searchBarHeight + AppSpacing.xl),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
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
                              color: colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                            SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                            Text(
                              'Search for services...',
                              style: TextStyle(
                                fontSize: 16,
                                color: colorScheme.onSurface.withValues(alpha: 0.6),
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
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        child: PromotionalBannerCard(
                          banner: banner,
                          onTap: () => _handleBannerTap(banner, serviceCategories),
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
                        margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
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
                      onPressed: () => _openSearch(context),
                      icon: const Icon(Icons.tune, size: 20),
                      label: const Text('Filter'),
                    ),
                  ],
                ),
              ),
            ),

            // SERVICE GRID
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.85, // Slightly taller cards
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final category = serviceCategories[index];
                    return ServiceCategoryCard(
                      category: category,
                      onTap: () => _openServiceDetail(category),
                    );
                  },
                  childCount: serviceCategories.length,
                ),
              ),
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
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const SearchScreen(),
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

  void _openServiceDetail(ServiceCategory category) async {
    await HomigoHaptics.selectionChanged();
    if (!mounted) return;
    
    // Map old category to new main category ID
    final mainCategoryId = _mapServiceCategoryToMainCategory(category.id);
    
    // Get the new main category
    final mainCategory = MockCategoryRepository().getMainCategoryById(mainCategoryId);
    
    if (mainCategory != null) {
      // Navigate to new sub-categories page
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SubCategoriesPage(
            mainCategory: mainCategory,
          ),
        ),
      );
    } else {
      // Fallback to old navigation if category not found
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ServiceDetailPageV2(
            category: category,
          ),
        ),
      );
    }
  }
  
  /// Maps old ServiceCategory IDs to new MainCategory IDs
  String _mapServiceCategoryToMainCategory(String oldCategoryId) {
    switch (oldCategoryId) {
      case 'cleaning':
      case 'ac':
      case 'plumbing':
      case 'electrical':
      case 'painting':
      case 'carpentry':
      case 'furniture':
        return 'home_services';
      case 'laundry':
        return 'delivery';
      default:
        return 'home_services'; // Default fallback
    }
  }

  void _handleBannerTap(PromotionalBanner banner, List<ServiceCategory> categories) async {
    await HomigoHaptics.selectionChanged();
    if (!mounted) return;

    if (banner.actionType == 'service' && banner.actionUrl != null) {
      // Find service by ID and open detail page
      final category = categories.firstWhere(
        (c) => c.id == banner.actionUrl,
        orElse: () => categories.first,
      );
      _openServiceDetail(category);
    } else if (banner.actionType == 'screen' && banner.actionUrl == 'referral') {
      // Navigate to referral screen (will be implemented in Phase 4)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Referral program coming soon!')),
      );
    } else {
      // Generic action
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Opening: ${banner.title}')),
      );
    }
  }
}
