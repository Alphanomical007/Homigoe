import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'restaurant_menu_page.dart';

/// Food delivery world — Swiggy/Zomato–inspired home with cuisine circles,
/// VEG toggle, 2-column recommended grid, and full restaurant list.
class FoodDeliveryWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const FoodDeliveryWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<FoodDeliveryWorldPage> createState() =>
      _FoodDeliveryWorldPageState();
}

class _FoodDeliveryWorldPageState extends ConsumerState<FoodDeliveryWorldPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  String _sortBy = 'Relevance';
  String _searchQuery = '';
  bool _vegOnly = false;
  int _selectedCuisine = 0; // 0 = All

  List<Map<String, dynamic>> get _allRestaurants {
    final list = <Map<String, dynamic>>[];
    final subs = widget.mainCategory.subCategories;
    for (var i = 0; i < subs.length; i++) {
      if (_selectedCuisine > 0 && i != _selectedCuisine - 1) continue;
      for (var j = 0; j < subs[i].services.length; j++) {
        final s = subs[i].services[j];
        if (_vegOnly && j.isOdd) {
          continue; // simulate veg filter
        }
        if (_searchQuery.isNotEmpty) {
          final q = _searchQuery.toLowerCase();
          if (!s.name.toLowerCase().contains(q) &&
              !s.description.toLowerCase().contains(q) &&
              !subs[i].name.toLowerCase().contains(q)) {
            continue;
          }
        }
        list.add({'service': s, 'sub': subs[i]});
      }
    }
    switch (_sortBy) {
      case 'Rating':
        list.sort((a, b) => (b['service'] as Service)
            .rating
            .compareTo((a['service'] as Service).rating));
      case 'Fastest':
        list.sort((a, b) => (a['service'] as Service)
            .durationMinutes
            .compareTo((b['service'] as Service).durationMinutes));
      case 'Cost: Low':
        list.sort((a, b) => (a['service'] as Service)
            .basePrice
            .compareTo((b['service'] as Service).basePrice));
      case 'Cost: High':
        list.sort((a, b) => (b['service'] as Service)
            .basePrice
            .compareTo((a['service'] as Service).basePrice));
      default:
        break;
    }
    return list;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  static const _offerLabels = [
    'FLAT 50% OFF',
    'Get items @ \u20B999 only',
    'Buy 1 get 1 free',
    'FLAT 30% OFF',
    'Get items @ \u20B9129 only',
    '20% OFF up to \u20B9100',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final restaurants = _allRestaurants;
    final subs = widget.mainCategory.subCategories;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── Location bar ──
            SliverAppBar(
              pinned: true,
              elevation: 0,
              backgroundColor: cs.surface,
              automaticallyImplyLeading: false,
              toolbarHeight: 60,
              title: Row(children: [
                IconButton(
                    icon: Icon(Icons.arrow_back, color: cs.onSurface),
                    onPressed: () => Navigator.pop(context)),
                const SizedBox(width: 4),
                Icon(Icons.location_on, color: Colors.deepOrange[400], size: 22),
                const SizedBox(width: 6),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Home',
                          style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900, fontSize: 16)),
                      Text(
                          '${restaurants.length} restaurants near you',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey[500], fontSize: 11)),
                    ])),
                IconButton(
                    icon: Icon(Icons.notifications_none,
                        color: cs.onSurface, size: 24),
                    onPressed: () {}),
              ]),
            ),

            // ── Search bar + VEG toggle ──
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(children: [
                Expanded(
                    child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search "chicken"',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    prefixIcon: Icon(Icons.search, color: cs.primary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            })
                        : Icon(Icons.mic, color: Colors.grey[400]),
                    filled: true,
                    fillColor:
                        cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                )),
                const SizedBox(width: 12),
                Column(children: [
                  Text('VEG',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: _vegOnly
                              ? Colors.green[700]
                              : Colors.grey[600])),
                  SizedBox(
                    height: 24,
                    child: Switch(
                      value: _vegOnly,
                      onChanged: (v) => setState(() => _vegOnly = v),
                      activeThumbColor: Colors.green[700],
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ]),
              ]),
            )),

            // ── Cuisine circles ──
            if (subs.isNotEmpty)
              SliverToBoxAdapter(
                  child: SizedBox(
                height: 116,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: subs.length + 1,
                  itemBuilder: (_, i) {
                    final isAll = i == 0;
                    final selected = _selectedCuisine == i;
                    final sub = isAll ? null : subs[i - 1];
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedCuisine = i);
                        HomigoeHaptics.selectionChanged();
                      },
                      child: Container(
                        width: 78,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(children: [
                          Container(
                            height: 64,
                            width: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: cs.surfaceContainerHighest,
                              border: selected
                                  ? Border.all(
                                      color: Colors.deepOrange, width: 2.5)
                                  : null,
                              image: !isAll && sub!.imageUrl.isNotEmpty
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
                            child: isAll
                                ? Icon(Icons.restaurant_menu,
                                    color: cs.primary, size: 26)
                                : (sub!.imageUrl.isEmpty
                                    ? Icon(Icons.restaurant,
                                        color: cs.primary, size: 22)
                                    : null),
                          ),
                          const SizedBox(height: 6),
                          Text(isAll ? 'All' : sub!.name,
                              style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  fontSize: 11,
                                  color:
                                      selected ? Colors.deepOrange : null),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          if (selected)
                            Container(
                                margin: const EdgeInsets.only(top: 3),
                                height: 2.5,
                                width: 28,
                                decoration: BoxDecoration(
                                    color: Colors.deepOrange,
                                    borderRadius: BorderRadius.circular(2))),
                        ]),
                      ),
                    );
                  },
                ),
              )),

            // ── Filter chips ──
            SliverToBoxAdapter(
                child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                children: [
                  _FilterPill(
                      icon: Icons.tune,
                      label: 'Filters',
                      selected: false,
                      onTap: () {}),
                  _FilterPill(
                      icon: Icons.bolt,
                      label: 'Near & Fast',
                      selected: _sortBy == 'Fastest',
                      onTap: () => setState(() => _sortBy =
                          _sortBy == 'Fastest' ? 'Relevance' : 'Fastest')),
                  _FilterPill(
                      icon: Icons.schedule,
                      label: 'Schedule',
                      selected: false,
                      onTap: () {}),
                  ...['Rating', 'Cost: Low', 'Cost: High'].map((f) =>
                      _FilterPill(
                          label: f,
                          selected: _sortBy == f,
                          onTap: () => setState(() =>
                              _sortBy = _sortBy == f ? 'Relevance' : f))),
                ],
              ),
            )),

            // ── RECOMMENDED FOR YOU (2-col grid, first 6) ──
            if (restaurants.length > 2) ...[
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Text('RECOMMENDED FOR YOU',
                    style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.grey[600],
                        letterSpacing: 1.2,
                        fontSize: 12)),
              )),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.72),
                  delegate: SliverChildBuilderDelegate((_, i) {
                    final d = restaurants[i];
                    return _buildGridCard(
                        d['service'] as Service,
                        d['sub'] as SubCategory,
                        i,
                        theme);
                  }, childCount: restaurants.length.clamp(0, 6)),
                ),
              ),
            ],

            // ── ALL RESTAURANTS ──
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
              child: Row(children: [
                Text('ALL RESTAURANTS',
                    style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.grey[600],
                        letterSpacing: 1.2,
                        fontSize: 12)),
                const Spacer(),
                Text('${restaurants.length} places',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: Colors.grey[500])),
              ]),
            )),

            if (restaurants.isNotEmpty)
              SliverList(
                  delegate: SliverChildBuilderDelegate((_, i) {
                final d = restaurants[i];
                return _buildListCard(d['service'] as Service,
                    d['sub'] as SubCategory, i, theme);
              }, childCount: restaurants.length)),

            if (restaurants.isEmpty)
              SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                    Icon(Icons.restaurant_menu,
                        size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                        _searchQuery.isNotEmpty
                            ? 'No results for "$_searchQuery"'
                            : 'No restaurants found',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: Colors.grey[500])),
                    const SizedBox(height: 8),
                    Text('Try adjusting your filters',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.grey[400])),
                  ]))),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  // ── 2-column grid card (Swiggy "Recommended" style) ──
  Widget _buildGridCard(
      Service r, SubCategory sub, int index, ThemeData theme) {
    final hasRating = r.rating > 0 && r.reviewCount > 0;
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(
            context,
            PageRouteBuilder(
                pageBuilder: (_, __, ___) => RestaurantMenuPage(
                    restaurant: r, mainCategory: widget.mainCategory),
                transitionsBuilder: (_, a, __, c) => SlideTransition(
                    position: Tween<Offset>(
                            begin: const Offset(0, 0.15), end: Offset.zero)
                        .animate(CurvedAnimation(
                            parent: a, curve: Curves.easeOutCubic)),
                    child: FadeTransition(opacity: a, child: c)),
                transitionDuration: const Duration(milliseconds: 350)));
      },
      child: Container(
        decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4)),
            ]),
        clipBehavior: Clip.antiAlias,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Image
          Expanded(
              child: Stack(children: [
            Container(
                width: double.infinity,
                decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    image: r.imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(r.imageUrl),
                            fit: BoxFit.cover)
                        : null),
                child: r.imageUrl.isEmpty
                    ? Center(
                        child: Icon(Icons.restaurant,
                            size: 40, color: Colors.grey[400]))
                    : null),
            // Offer badge
            Positioned(
                top: 8,
                left: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.deepOrange[700],
                      borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(6))),
                  child: Text(
                      _offerLabels[index % _offerLabels.length],
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w900)),
                )),
            // Rating badge
            if (hasRating)
              Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(6)),
                    child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                      const Icon(Icons.star,
                          color: Colors.white, size: 11),
                      const SizedBox(width: 2),
                      Text(r.rating.toStringAsFixed(1),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800)),
                    ]),
                  )),
          ])),
          // Info
          Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Row(children: [
                      Icon(Icons.bolt,
                          size: 12, color: Colors.orange[600]),
                      const SizedBox(width: 2),
                      Expanded(
                          child: Text(
                              '${sub.name} \u00B7 ${r.formattedDuration}',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis)),
                    ]),
                  ])),
        ]),
      ),
    );
  }

  // ── Full-width list card (Swiggy "All Restaurants" style) ──
  Widget _buildListCard(
      Service r, SubCategory sub, int index, ThemeData theme) {
    final hasRating = r.rating > 0 && r.reviewCount > 0;
    final ratingColor = r.rating >= 4.0
        ? Colors.green[700]!
        : (r.rating >= 3.0 ? Colors.orange[700]! : Colors.red[600]!);

    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(
            context,
            PageRouteBuilder(
                pageBuilder: (_, __, ___) => RestaurantMenuPage(
                    restaurant: r, mainCategory: widget.mainCategory),
                transitionsBuilder: (_, a, __, c) => SlideTransition(
                    position: Tween<Offset>(
                            begin: const Offset(0, 0.15), end: Offset.zero)
                        .animate(CurvedAnimation(
                            parent: a, curve: Curves.easeOutCubic)),
                    child: FadeTransition(opacity: a, child: c)),
                transitionDuration: const Duration(milliseconds: 350)));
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
            ]),
        clipBehavior: Clip.antiAlias,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Image
          Stack(children: [
            Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    image: r.imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(r.imageUrl),
                            fit: BoxFit.cover)
                        : null),
                child: r.imageUrl.isEmpty
                    ? Center(
                        child: Icon(Icons.restaurant,
                            size: 48, color: Colors.grey[400]))
                    : null),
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
                          Colors.transparent,
                        ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter)))),
            // Delivery time chip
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
                            blurRadius: 4),
                      ]),
                  child: Text(r.formattedDuration,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87)),
                )),
            // Offer badge
            Positioned(
                top: 12,
                left: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.deepOrange[700],
                      borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(8))),
                  child: Text(
                      _offerLabels[index % _offerLabels.length],
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900)),
                )),
            // NEW / POPULAR badge
            if (r.isNew)
              Positioned(
                  top: 12,
                  right: 12,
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
                  )),
            if (r.isPopular && !r.isNew)
              Positioned(
                  top: 12,
                  right: 12,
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
                  )),
          ]),
          // Info
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                          Text(r.name,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Row(children: [
                            Icon(Icons.bolt,
                                size: 13, color: Colors.orange[600]),
                            const SizedBox(width: 2),
                            Text(sub.name,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(
                                        color: Colors.grey[600],
                                        fontSize: 13)),
                          ]),
                          const SizedBox(height: 2),
                          Text(r.formattedPrice,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(
                                      color: Colors.grey[500],
                                      fontSize: 12)),
                        ])),
                    const SizedBox(width: 12),
                    // Rating badge with review count
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                          color: hasRating
                              ? ratingColor
                              : Colors.grey[400],
                          borderRadius: BorderRadius.circular(8)),
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                        Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                          Text(
                              hasRating
                                  ? r.rating.toStringAsFixed(1)
                                  : 'New',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13)),
                          const SizedBox(width: 3),
                          const Icon(Icons.star,
                              color: Colors.white, size: 13),
                        ]),
                        if (hasRating)
                          Text(
                              'By ${r.reviewCount > 1000 ? "${(r.reviewCount / 1000).toStringAsFixed(1)}K" : r.reviewCount}+',
                              style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.85),
                                  fontSize: 8,
                                  fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ])),
        ]),
      ),
    );
  }
}

// ── Reusable filter pill widget ──
class _FilterPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill(
      {this.icon,
      required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.dividerColor.withValues(alpha: 0.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon,
                size: 14,
                color: selected
                    ? Colors.white
                    : theme.colorScheme.onSurface),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected
                      ? Colors.white
                      : theme.colorScheme.onSurface)),
        ]),
      ),
    );
  }
}
