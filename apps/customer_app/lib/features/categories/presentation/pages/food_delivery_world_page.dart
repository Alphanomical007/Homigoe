import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'restaurant_menu_page.dart';

class FoodDeliveryWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const FoodDeliveryWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<FoodDeliveryWorldPage> createState() =>
      _FoodDeliveryWorldPageState();
}

class _FoodDeliveryWorldPageState extends ConsumerState<FoodDeliveryWorldPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Relevance';
  String _searchQuery = '';

  List<Map<String, dynamic>> get _allRestaurants {
    final List<Map<String, dynamic>> list = [];
    for (var sub in widget.mainCategory.subCategories) {
      for (var s in sub.services) {
        if (_searchQuery.isNotEmpty) {
          final q = _searchQuery.toLowerCase();
          if (!s.name.toLowerCase().contains(q) &&
              !s.description.toLowerCase().contains(q) &&
              !sub.name.toLowerCase().contains(q)) {
            continue;
          }
        }
        list.add({'service': s, 'sub': sub});
      }
    }
    switch (_selectedFilter) {
      case 'Rating':
        list.sort((a, b) => (b['service'] as Service).rating.compareTo((a['service'] as Service).rating));
      case 'Fastest':
        list.sort((a, b) => (a['service'] as Service).durationMinutes.compareTo((b['service'] as Service).durationMinutes));
      case 'Cost: Low to High':
        list.sort((a, b) => (a['service'] as Service).basePrice.compareTo((b['service'] as Service).basePrice));
      case 'Cost: High to Low':
        list.sort((a, b) => (b['service'] as Service).basePrice.compareTo((a['service'] as Service).basePrice));
      default: break;
    }
    return list;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildSliverAppBar(theme),
          _buildSearchBar(theme),
          _buildFilterChips(theme),
          if (widget.mainCategory.subCategories.isNotEmpty) ...[
            _buildSectionHeader("WHAT'S ON YOUR MIND?", theme),
            _buildCuisineCircles(theme),
          ],
          _buildSectionHeader('ALL RESTAURANTS', theme),
          _buildRestaurantList(theme),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomNavigationBar: const PersistentCartBar(),
    );
  }

  Widget _buildSliverAppBar(ThemeData theme) {
    return SliverAppBar(
      pinned: true,
      floating: true,
      elevation: 0,
      backgroundColor: theme.colorScheme.surface,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.mainCategory.name,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900, fontSize: 17)),
          Text(
            '${_allRestaurants.length} restaurants near you',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.hintColor, fontSize: 12),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.notifications_none_outlined,
              color: theme.colorScheme.onSurface, size: 24),
          onPressed: () {},
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: 'Search for restaurants, cuisines...',
            prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear),
                    onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); })
                : null,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(ThemeData theme) {
    final filters = [
      'Relevance',
      'Rating',
      'Fastest',
      'Cost: Low to High',
      'Cost: High to Low'
    ];
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: filters
              .map((f) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: _selectedFilter == f
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _selectedFilter == f
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          )),
                      selected: _selectedFilter == f,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = f),
                      selectedColor: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.surface,
                      side: BorderSide(
                          color:
                              theme.dividerColor.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(title,
            style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.grey[600],
                letterSpacing: 1.2,
                fontSize: 12)),
      ),
    );
  }

  Widget _buildCuisineCircles(ThemeData theme) {
    final subcategories = widget.mainCategory.subCategories;
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 120,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          scrollDirection: Axis.horizontal,
          itemCount: subcategories.length,
          itemBuilder: (context, index) {
            final sub = subcategories[index];
            return GestureDetector(
              onTap: () => HomigoeHaptics.selectionChanged(),
              child: Container(
                width: 80,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  children: [
                    Container(
                      height: 72,
                      width: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.surfaceContainerHighest,
                        image: sub.imageUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(sub.imageUrl),
                                fit: BoxFit.cover)
                            : null,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 3)),
                        ],
                      ),
                      child: sub.imageUrl.isEmpty
                          ? Icon(Icons.restaurant,
                              color: theme.colorScheme.primary, size: 28)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text(sub.name,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600, fontSize: 11),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRestaurantList(ThemeData theme) {
    final restaurants = _allRestaurants;

    if (restaurants.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.restaurant_menu, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text('No restaurants found',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.grey[500])),
              const SizedBox(height: 8),
              Text('Restaurants will appear here once added',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.grey[400])),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final data = restaurants[index];
          final restaurant = data['service'] as Service;
          final subCategory = data['sub'] as SubCategory;
          return _buildRestaurantCard(restaurant, subCategory, theme);
        },
        childCount: restaurants.length,
      ),
    );
  }

  Widget _buildRestaurantCard(
      Service restaurant, SubCategory subCategory, ThemeData theme) {
    final hasRating = restaurant.rating > 0 && restaurant.reviewCount > 0;
    final ratingColor = restaurant.rating >= 4.0
        ? Colors.green[700]!
        : (restaurant.rating >= 3.0
            ? Colors.orange[700]!
            : Colors.red[600]!);

    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => RestaurantMenuPage(
                      restaurant: restaurant,
                      mainCategory: widget.mainCategory,
                    )));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            Stack(
              children: [
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    image: restaurant.imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(restaurant.imageUrl),
                            fit: BoxFit.cover)
                        : null,
                  ),
                  child: restaurant.imageUrl.isEmpty
                      ? Center(
                          child: Icon(Icons.restaurant,
                              size: 48, color: Colors.grey[400]))
                      : null,
                ),
                // Bottom gradient
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.6),
                          Colors.transparent
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                ),
                // Delivery time
                Positioned(
                  bottom: 10,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4)
                      ],
                    ),
                    child: Text(restaurant.formattedDuration,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87)),
                  ),
                ),
                // Badges
                if (restaurant.isNew)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.amber[700],
                          borderRadius: BorderRadius.circular(6)),
                      child: const Text('NEW',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
                if (restaurant.isPopular && !restaurant.isNew)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.deepOrange,
                          borderRadius: BorderRadius.circular(6)),
                      child: const Text('POPULAR',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
              ],
            ),
            // Info section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(restaurant.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800, fontSize: 17),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(subCategory.name,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[600], fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(restaurant.formattedPrice,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[500], fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: hasRating ? ratingColor : Colors.grey[400],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                            hasRating
                                ? restaurant.rating.toStringAsFixed(1)
                                : 'New',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13)),
                        const SizedBox(width: 3),
                        const Icon(Icons.star, color: Colors.white, size: 13),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
