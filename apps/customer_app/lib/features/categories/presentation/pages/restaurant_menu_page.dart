import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/service_variant.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/pages/cart_page.dart';

/// Swiggy–style restaurant detail / menu page.
///
/// Shows a drag-handle, restaurant header with rating badge,
/// distance+time, offers, veg/non-veg filters, collapsible menu
/// sections, per-item ADD controls, a floating "Menu" FAB, and a
/// bottom cart-bar that navigates to [CartPage].
class RestaurantMenuPage extends ConsumerStatefulWidget {
  final Service restaurant;
  final MainCategory mainCategory;

  const RestaurantMenuPage({
    super.key,
    required this.restaurant,
    required this.mainCategory,
  });

  @override
  ConsumerState<RestaurantMenuPage> createState() =>
      _RestaurantMenuPageState();
}

class _RestaurantMenuPageState extends ConsumerState<RestaurantMenuPage> {
  final _scrollController = ScrollController();

  /// null = show all, 'veg' or 'nonveg'
  String? _dietFilter;

  /// Collapsed section indices (section = a subcategory).
  final Set<int> _collapsed = {};

  /// Whether search field is visible.
  bool _showSearch = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ── Helpers ──

  Service get _r => widget.restaurant;
  MainCategory get _cat => widget.mainCategory;

  /// We treat each subcategory of the main category as a "menu section".
  /// Each subcategory's services become the items in that section.
  List<_MenuSection> get _sections {
    final result = <_MenuSection>[];
    for (final sub in _cat.subCategories) {
      var items = sub.services.toList();

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        items = items
            .where((s) =>
                s.name.toLowerCase().contains(q) ||
                s.description.toLowerCase().contains(q))
            .toList();
      }

      if (items.isEmpty) continue;
      result.add(_MenuSection(name: sub.name, items: items));
    }

    // If the category has no subcategories or all are empty, show variants
    // of the restaurant service itself as items.
    if (result.isEmpty && _r.hasVariants) {
      result.add(_MenuSection(
        name: 'Menu',
        items: [],
        variants: _r.variants,
      ));
    } else if (result.isEmpty) {
      result.add(_MenuSection(name: 'Menu', items: [_r]));
    }

    return result;
  }

  static const _offerLabels = [
    'Upto 50% OFF',
    'FLAT 30% OFF',
    'Buy 2 Get 1 FREE',
    '20% OFF up to \u20B9100',
    'FREE delivery above \u20B999',
  ];
  String get _randomOffer =>
      _offerLabels[_r.id.hashCode.abs() % _offerLabels.length];

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final cart = ref.watch(cartProvider);
    final sections = _sections;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── SliverAppBar ──
            SliverAppBar(
              pinned: true,
              elevation: 0,
              expandedHeight: 220,
              automaticallyImplyLeading: false,
              backgroundColor: cs.surface,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(fit: StackFit.expand, children: [
                  _r.imageUrl.isNotEmpty
                      ? Image.network(_r.imageUrl, fit: BoxFit.cover)
                      : Container(
                          color: cs.surfaceContainerHighest,
                          child: Icon(Icons.restaurant,
                              size: 64, color: Colors.grey[400])),
                  // Bottom gradient
                  Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                          height: 90,
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  colors: [
                                Colors.black.withValues(alpha: 0.7),
                                Colors.transparent
                              ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter)))),
                ]),
              ),
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.4),
                    child: IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context))),
              ),
              actions: [
                _appBarAction(
                    _showSearch ? Icons.close : Icons.search,
                    () => setState(() {
                          _showSearch = !_showSearch;
                          if (!_showSearch) _searchQuery = '';
                        })),
                _appBarAction(Icons.share_outlined, () {}),
                _appBarAction(Icons.more_vert, () {}),
                const SizedBox(width: 4),
              ],
            ),

            // ── Drag handle (visual cue) ──
            SliverToBoxAdapter(
                child: Center(
                    child: Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2))),
            ))),

            // ── Restaurant header ──
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name row
                    Row(children: [
                      Expanded(
                          child: Text(_r.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22))),
                      const SizedBox(width: 8),
                      // Rating badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                            color: _r.rating >= 4.0
                                ? Colors.green[700]
                                : (_r.rating >= 3.0
                                    ? Colors.orange[700]
                                    : Colors.grey[600]),
                            borderRadius: BorderRadius.circular(8)),
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                        _r.rating > 0
                                            ? _r.rating.toStringAsFixed(1)
                                            : 'New',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14)),
                                    const SizedBox(width: 3),
                                    const Icon(Icons.star,
                                        color: Colors.white, size: 14),
                                  ]),
                              if (_r.reviewCount > 0)
                                Text(
                                    'By ${_r.reviewCount > 999 ? '${(_r.reviewCount / 1000).toStringAsFixed(1)}K' : _r.reviewCount}+',
                                    style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.8),
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600)),
                            ]),
                      ),
                    ]),
                    const SizedBox(height: 6),

                    // Info row: distance + delivery time
                    Row(children: [
                      Icon(Icons.location_on_outlined,
                          size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text('Nearby',
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey[600])),
                      const SizedBox(width: 16),
                      Icon(Icons.access_time,
                          size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(_r.formattedDuration,
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 16),
                      GestureDetector(
                          onTap: () {},
                          child: Text('Schedule for later \u203A',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: cs.primary,
                                  fontWeight: FontWeight.w600))),
                    ]),
                  ]),
            )),

            // ── Offer banner ──
            SliverToBoxAdapter(
                child: Container(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: cs.primary.withValues(alpha: 0.15))),
              child: Row(children: [
                Icon(Icons.local_offer, color: cs.primary, size: 18),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(_randomOffer,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700, fontSize: 14))),
                Text('3 offers \u25BC',
                    style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12)),
              ]),
            )),

            // ── Search field (toggleable) ──
            if (_showSearch)
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  autofocus: true,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search in menu...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor:
                        cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              )),

            // ── Diet filter chips ──
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Wrap(spacing: 8, children: [
                _filterChip(Icons.tune, 'Filters', null, theme),
                _filterChip(Icons.circle, 'Veg', 'veg', theme,
                    iconColor: Colors.green[700]),
                _filterChip(Icons.circle, 'Non-veg', 'nonveg', theme,
                    iconColor: Colors.red[700]),
                _filterChip(Icons.thumb_up_alt_outlined, 'Popular',
                    null, theme,
                    onTap: () {}),
              ]),
            )),

            // ── Menu sections ──
            for (var si = 0; si < sections.length; si++) ...[
              // Section header
              SliverToBoxAdapter(
                  child: GestureDetector(
                onTap: () => setState(() => _collapsed.contains(si)
                    ? _collapsed.remove(si)
                    : _collapsed.add(si)),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest
                          .withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Expanded(
                        child: Text(sections[si].name,
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800))),
                    Text(
                        '${(sections[si].items.length + sections[si].variants.length)} items',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[500])),
                    const SizedBox(width: 8),
                    Icon(
                        _collapsed.contains(si)
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_up,
                        size: 20,
                        color: Colors.grey[500]),
                  ]),
                ),
              )),

              // Section items
              if (!_collapsed.contains(si))
                // Show service items
                if (sections[si].items.isNotEmpty)
                  SliverList(
                      delegate: SliverChildBuilderDelegate((_, i) {
                    final item = sections[si].items[i];
                    return _buildMenuItem(item, null, theme);
                  }, childCount: sections[si].items.length))
                else
                  // Show variant items
                  SliverList(
                      delegate: SliverChildBuilderDelegate((_, i) {
                    final variant = sections[si].variants[i];
                    return _buildMenuItem(_r, variant, theme);
                  }, childCount: sections[si].variants.length)),
            ],

            // ── Empty state ──
            if (sections.isEmpty)
              SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                        Icon(Icons.restaurant_menu,
                            size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text('No menu items found',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(color: Colors.grey[500])),
                      ]))),

            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),

        // ── Floating "Menu" FAB ──
        floatingActionButton: Padding(
          padding: EdgeInsets.only(bottom: cart.isNotEmpty ? 68 : 12),
          child: FloatingActionButton.small(
            onPressed: () => _scrollController.animateTo(0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic),
            backgroundColor: cs.inverseSurface,
            child:
                Icon(Icons.restaurant_menu, color: cs.onInverseSurface, size: 18),
          ),
        ),

        // ── Cart bottom bar ──
        bottomNavigationBar: cart.isNotEmpty
            ? SafeArea(
                child: GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CartPage())),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                      color: Colors.green[700],
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.green.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4)),
                      ]),
                  child: Row(children: [
                    Text(
                        '${cart.itemCount} item${cart.itemCount > 1 ? 's' : ''}  \u2022  \u20B9${cart.subtotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15)),
                    const Spacer(),
                    const Text('View Cart',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14)),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 14),
                  ]),
                ),
              ))
            : null,
      ),
    );
  }

  // ── App-bar icon button ──
  Widget _appBarAction(IconData icon, VoidCallback onTap) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: CircleAvatar(
            radius: 18,
            backgroundColor: Colors.black.withValues(alpha: 0.35),
            child: IconButton(
                icon: Icon(icon, color: Colors.white, size: 18),
                onPressed: onTap)));
  }

  // ── Diet filter chip ──
  Widget _filterChip(
      IconData icon, String label, String? filterValue, ThemeData theme,
      {Color? iconColor, VoidCallback? onTap}) {
    final active = filterValue != null && _dietFilter == filterValue;
    return GestureDetector(
      onTap: onTap ??
          () {
            if (filterValue == null) return;
            setState(
                () => _dietFilter = active ? null : filterValue);
          },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: active
                  ? theme.colorScheme.primary
                  : theme.dividerColor.withValues(alpha: 0.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon,
              size: 12,
              color: active
                  ? Colors.white
                  : (iconColor ?? theme.colorScheme.onSurface)),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? Colors.white
                      : theme.colorScheme.onSurface)),
        ]),
      ),
    );
  }

  // ── Individual menu item ──
  Widget _buildMenuItem(
      Service item, ServiceVariant? variant, ThemeData theme) {
    final cart = ref.watch(cartProvider);
    final cartId = variant != null ? '${item.id}::${variant.id}' : item.id;
    final cartItem = cart.getItem(cartId);
    final qty = cartItem?.quantity ?? 0;

    final price = variant?.price ?? item.basePrice;
    final discountPct = 10 + (cartId.hashCode.abs() % 30);
    final mrp = (price * 100 / (100 - discountPct)).roundToDouble();

    final isVeg = cartId.hashCode.isEven; // simulated

    // Apply diet filter
    if (_dietFilter == 'veg' && !isVeg) {
      return const SizedBox.shrink();
    }
    if (_dietFilter == 'nonveg' && isVeg) {
      return const SizedBox.shrink();
    }

    final name = variant?.name ?? item.name;
    final description = variant?.description ?? item.description;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.08))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Left side: info
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // Veg / Non-veg indicator
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                    border: Border.all(
                        color: isVeg
                            ? Colors.green[700]!
                            : Colors.red[700]!,
                        width: 1.5),
                    borderRadius: BorderRadius.circular(4)),
                child: Icon(Icons.circle,
                    size: 8,
                    color:
                        isVeg ? Colors.green[700] : Colors.red[700]),
              ),
              const SizedBox(height: 8),

              // Item name
              Text(name,
                  style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800, fontSize: 15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),

              // Price
              Row(children: [
                Text('\u20B9${price.toStringAsFixed(0)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(width: 6),
                Text('\u20B9${mrp.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                        decoration: TextDecoration.lineThrough)),
                const SizedBox(width: 6),
                Text('$discountPct% OFF',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.green[700],
                        fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 6),

              // Description
              if (description.isNotEmpty)
                Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(description,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[600]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis)),

              // Action row: Save & Share
              Row(children: [
                Icon(Icons.bookmark_border,
                    size: 18, color: Colors.grey[500]),
                const SizedBox(width: 12),
                Icon(Icons.share_outlined,
                    size: 18, color: Colors.grey[500]),
              ]),
            ])),

        const SizedBox(width: 14),

        // Right side: image + ADD
        Column(children: [
          // Image
          Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.4),
                image: item.imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(item.imageUrl),
                        fit: BoxFit.cover)
                    : null),
            child: item.imageUrl.isEmpty
                ? Center(
                    child: Icon(Icons.restaurant,
                        color: Colors.grey[400], size: 32))
                : null,
          ),
          const SizedBox(height: 6),

          // ADD / quantity button
          qty > 0
              ? Container(
                  decoration: BoxDecoration(
                      color: Colors.green[700],
                      borderRadius: BorderRadius.circular(8)),
                  child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                            onTap: () => ref
                                .read(cartProvider.notifier)
                                .decrementQuantity(cartId),
                            child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 5),
                                child: Icon(Icons.remove,
                                    color: Colors.white, size: 16))),
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4),
                            child: Text('$qty',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13))),
                        InkWell(
                            onTap: () => ref
                                .read(cartProvider.notifier)
                                .incrementQuantity(cartId),
                            child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 5),
                                child: Icon(Icons.add,
                                    color: Colors.white, size: 16))),
                      ]))
              : GestureDetector(
                  onTap: () {
                    HomigoeHaptics.selectionChanged();
                    ref
                        .read(cartProvider.notifier)
                        .addItem(item.toSubService(variant: variant));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 7),
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.green[700]!),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white),
                    child: Text('ADD',
                        style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Colors.green[700],
                            fontSize: 13)),
                  )),
          // "customisable" label
          if (item.hasVariants && variant == null)
            Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('customisable',
                    style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w600))),
        ]),
      ]),
    );
  }
}

/// Internal helper to represent a menu section.
class _MenuSection {
  final String name;
  final List<Service> items;
  final List<ServiceVariant> variants;
  const _MenuSection({
    required this.name,
    this.items = const [],
    this.variants = const [],
  });
}
