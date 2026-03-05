import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart'; // For HomigoeHaptics


import '../../../categories/domain/models/main_category.dart';
import '../../../categories/domain/models/service.dart';
import '../../../categories/domain/models/sub_category.dart';
import '../../../categories/presentation/pages/service_overview_page.dart';
import '../../../categories/presentation/pages/visual_subcategory_page.dart';
import '../../../categories/presentation/pages/food_delivery_world_page.dart';
import '../../../categories/presentation/pages/grocery_world_page.dart';
import '../../../categories/presentation/pages/dineout_world_page.dart';
import '../../../categories/presentation/pages/cleaning_world_page.dart';
import '../../../categories/presentation/pages/appliance_world_page.dart';
import '../../../categories/presentation/pages/electrician_world_page.dart';
import '../../../categories/presentation/pages/plumber_world_page.dart';
import '../../../categories/presentation/pages/carpentry_world_page.dart';
import '../../../categories/presentation/pages/painting_world_page.dart';
import '../../../categories/presentation/pages/beauty_world_page.dart';
import '../../../categories/presentation/pages/laundry_world_page.dart';
import '../../../categories/presentation/pages/moving_world_page.dart';
import '../../../categories/presentation/pages/auto_care_world_page.dart';
import '../../../categories/presentation/pages/medicine_world_page.dart';
import '../../../categories/presentation/pages/travel_world_page.dart';
import '../../../categories/presentation/pages/mobility_world_page.dart';
import '../../../categories/presentation/pages/entertainment_world_page.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../referral/presentation/pages/referral_screen.dart';

import '../widgets/home_header.dart';
import '../../domain/models/promotional_banner.dart';
import '../widgets/quick_module_section.dart';
import '../widgets/parallax_banner_carousel.dart';
import '../widgets/homigoe_safety_pledge.dart';

/// Overhauled home page - Rich service discovery hub
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
  }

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
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: RefreshIndicator(
              onRefresh: _refreshHomeContent,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: <Widget>[
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: HomeHeaderDelegate(),
                  ),
                  QuickModuleSection(
                    onCategoryTap: _openCategory,
                    onSearchShortcutTap: _openSearchWithQuery,
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.only(top: 16),
                    sliver: SliverToBoxAdapter(
                      child: ParallaxBannerCarousel(
                        onBannerTap: _handleBannerTap,
                      ),
                    ),
                  ),
                  const HomigoeSafetyPledge(),
                  SliverPadding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).padding.bottom + 120,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshHomeContent() async {
    ref.invalidate(availableCategoriesProvider);
    ref.invalidate(mainCategoriesProvider);
    await Future<void>.delayed(const Duration(milliseconds: 300));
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

  void _openSearchWithQuery(String query) {
    final normalized = query.trim();
    if (normalized.isEmpty) {
      _openSearch(context);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(initialQuery: normalized),
      ),
    );
  }

  Future<void> _openCategory(MainCategory category) async {
    final navigator = Navigator.of(context);
    await HomigoeHaptics.selectionChanged();
    if (!mounted) return;

    Widget page;
    if (category.id == 'food-delivery') {
      page = FoodDeliveryWorldPage(mainCategory: category);
    } else if (category.id == 'grocery') {
      page = GroceryWorldPage(mainCategory: category);
    } else if (category.id == 'dineout' || category.id == 'restaurants') {
      page = DineoutWorldPage(mainCategory: category);
    } else if (category.id == 'cleaning') {
      page = CleaningWorldPage(mainCategory: category);
    } else if (category.id == 'appliance') {
      page = ApplianceWorldPage(mainCategory: category);
    } else if (category.id == 'electrician') {
      page = ElectricianWorldPage(mainCategory: category);
    } else if (category.id == 'plumber') {
      page = PlumberWorldPage(mainCategory: category);
    } else if (category.id == 'carpentry') {
      page = CarpentryWorldPage(mainCategory: category);
    } else if (category.id == 'painting') {
      page = PaintingWorldPage(mainCategory: category);
    } else if (category.id == 'beauty') {
      page = BeautyWorldPage(mainCategory: category);
    } else if (category.id == 'laundry') {
      page = LaundryWorldPage(mainCategory: category);
    } else if (category.id == 'moving') {
      page = MovingWorldPage(mainCategory: category);
    } else if (category.id == 'auto-care') {
      page = AutoCareWorldPage(mainCategory: category);
    } else if (category.id == 'medicine') {
      page = MedicineWorldPage(mainCategory: category);
    } else if (category.id == 'travel') {
      page = TravelWorldPage(mainCategory: category);
    } else if (category.id == 'mobility') {
      page = MobilityWorldPage(mainCategory: category);
    } else if (category.id == 'entertainment') {
      page = EntertainmentWorldPage(mainCategory: category);
    } else {
      page = VisualSubcategoryPage(mainCategory: category);
    }

    navigator.push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(position: animation.drive(tween), child: child);
        },
      ),
    );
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
        builder: (_) => VisualSubcategoryPage(
          mainCategory: mainCategory,
          initialSubCategoryId: subCategory.id,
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
  Future<void> _handleBannerTap(PromotionalBanner banner) async {
    final messenger = ScaffoldMessenger.of(context);
    await HomigoeHaptics.selectionChanged();
    if (!mounted) return;

    final categoriesAsync = ref.read(mainCategoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? [];

    if (categories.isEmpty) { return; } 

    final targetId = banner.actionUrl;
    if (targetId == null) return;

    if (banner.actionType == 'service' || banner.actionType == 'category') {
      final categoryMatch = _findMainCategory(categories, targetId);
      if (categoryMatch != null) {
        await _openCategory(categoryMatch);
        return;
      }
      final subCategoryMatch = _findSubCategory(categories, targetId);
      if (subCategoryMatch != null) {
         await _openSubCategory(subCategoryMatch.$1, subCategoryMatch.$2);
         return;
      }
      final serviceMatch = _findService(categories, targetId);
      if (serviceMatch != null) {
        final (mainCategory, subCategory, service) = serviceMatch;
        await _openService(mainCategory, subCategory, service);
        return;
      }
    } else if (banner.actionType == 'screen' && targetId == 'referral') {
       await Navigator.of(context).push(
         MaterialPageRoute<void>(builder: (_) => const ReferralScreen()),
       );
       return;
    }
    
    messenger.showSnackBar(SnackBar(content: Text('Opening: ${banner.title}')));
  }

}
