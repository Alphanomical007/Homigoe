import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'grocery_subcategory_page.dart';
import 'service_overview_page.dart';

/// Grocery world — Blinkit/Zepto–inspired with dark green header,
/// category tabs, deal banners, 4-col category grid, and product shelves.
class GroceryWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const GroceryWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<GroceryWorldPage> createState() => _GroceryWorldPageState();
}

class _GroceryWorldPageState extends ConsumerState<GroceryWorldPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  static const _kDarkGreen = Color(0xFF0B3D2E);
  static const _kAccent = Color(0xFF1BA672);

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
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
            // ── Dark-green header with search ──
            SliverAppBar(
              pinned: true,
              elevation: 0,
              backgroundColor: _kDarkGreen,
              automaticallyImplyLeading: false,
              toolbarHeight: 64,
              title: Row(children: [
                IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context)),
                const SizedBox(width: 4),
                Expanded(
                    child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search for atta, dal, coke and more',
                    hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: Colors.white70),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            })
                        : const Icon(Icons.mic, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.12),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                )),
              ]),
            ),

            // ── Category icon tabs (horizontal scroll, dark-green bg) ──
            SliverToBoxAdapter(
                child: Container(
              color: _kDarkGreen,
              padding: const EdgeInsets.only(bottom: 12),
              height: 86,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: subs.length,
                itemBuilder: (_, i) {
                  final sub = subs[i];
                  return GestureDetector(
                    onTap: () {
                      HomigoeHaptics.selectionChanged();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => GrocerySubcategoryPage(
                                  mainCategory: widget.mainCategory,
                                  initialSubcategory: sub)));
                    },
                    child: Container(
                      width: 72,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      Colors.white.withValues(alpha: 0.12),
                                  image: sub.imageUrl.isNotEmpty
                                      ? DecorationImage(
                                          image:
                                              NetworkImage(sub.imageUrl),
                                          fit: BoxFit.cover)
                                      : null),
                              child: sub.imageUrl.isEmpty
                                  ? const Icon(Icons.shopping_basket,
                                      color: Colors.white, size: 18)
                                  : null,
                            ),
                            const SizedBox(height: 6),
                            Text(sub.name,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        Colors.white.withValues(alpha: 0.85)),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ]),
                    ),
                  );
                },
              ),
            )),

            // ── Top Deals promo banner ──
            SliverToBoxAdapter(
                child: Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF0D47A1), Color(0xFF1565C0)]),
                  borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                              color: Colors.yellow[700],
                              borderRadius: BorderRadius.circular(4)),
                          child: const Text('TOP DEALS',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10))),
                      const SizedBox(height: 8),
                      const Text('See all top deals \u203A',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
                      Text('Save big on everyday essentials',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 11)),
                    ])),
                Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.local_offer,
                        color: Colors.white, size: 28)),
              ]),
            )),

            // ── "Frequently bought" section header ──
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Row(children: [
                Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: _kAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)),
                    child: Icon(Icons.replay, color: _kAccent, size: 18)),
                const SizedBox(width: 10),
                Text('Frequently bought',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900)),
              ]),
            )),

            // ── Frequently bought - horizontal category groups ──
            SliverToBoxAdapter(
                child: SizedBox(
              height: 130,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                itemCount: subs.length.clamp(0, 6),
                itemBuilder: (_, i) {
                  final sub = subs[i];
                  final count = sub.services.length;
                  return GestureDetector(
                    onTap: () {
                      HomigoeHaptics.selectionChanged();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => GrocerySubcategoryPage(
                                  mainCategory: widget.mainCategory,
                                  initialSubcategory: sub)));
                    },
                    child: Container(
                      width: 140,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: _kDarkGreen.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: _kAccent.withValues(alpha: 0.15))),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(children: [
                              // Show 2 mini product images side by side
                              ...sub.services
                                  .take(2)
                                  .map((s) => Container(
                                        height: 36,
                                        width: 36,
                                        margin:
                                            const EdgeInsets.only(right: 4),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            color: cs
                                                .surfaceContainerHighest
                                                .withValues(alpha: 0.3),
                                            image: s.imageUrl.isNotEmpty
                                                ? DecorationImage(
                                                    image: NetworkImage(
                                                        s.imageUrl),
                                                    fit: BoxFit.cover)
                                                : null),
                                        child: s.imageUrl.isEmpty
                                            ? Icon(
                                                Icons.shopping_basket,
                                                size: 14,
                                                color: Colors.grey[400])
                                            : null,
                                      )),
                              if (count > 2)
                                Container(
                                    height: 36,
                                    width: 36,
                                    decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        color: _kAccent.withValues(
                                            alpha: 0.12)),
                                    child: Center(
                                        child: Text('+${count - 2}',
                                            style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: _kAccent)))),
                            ]),
                            const SizedBox(height: 8),
                            Text(sub.name,
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                          ]),
                    ),
                  );
                },
              ),
            )),

            // ── Shop by Category (4-col grid) ──
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Text('Shop by Category',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
            )),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.72),
                delegate: SliverChildBuilderDelegate((_, i) {
                  final sub = subs[i];
                  return GestureDetector(
                    onTap: () {
                      HomigoeHaptics.selectionChanged();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => GrocerySubcategoryPage(
                                  mainCategory: widget.mainCategory,
                                  initialSubcategory: sub)));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          color: _kDarkGreen.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: _kAccent.withValues(alpha: 0.12))),
                      child: Column(children: [
                        Expanded(
                            child: Container(
                          margin: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: cs.surfaceContainerHighest
                                  .withValues(alpha: 0.3),
                              image: sub.imageUrl.isNotEmpty
                                  ? DecorationImage(
                                      image:
                                          NetworkImage(sub.imageUrl),
                                      fit: BoxFit.cover)
                                  : null),
                          child: sub.imageUrl.isEmpty
                              ? Icon(Icons.shopping_basket,
                                  color: Colors.grey[400])
                              : null,
                        )),
                        Padding(
                            padding:
                                const EdgeInsets.fromLTRB(4, 2, 4, 8),
                            child: Text(sub.name,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis)),
                      ]),
                    ),
                  );
                }, childCount: subs.length),
              ),
            ),

            // ── Product shelves per subcategory ──
            ..._buildProductShelves(theme),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  // ── Product shelves: one horizontal scroll per subcategory ──
  List<Widget> _buildProductShelves(ThemeData theme) {
    final slivers = <Widget>[];
    for (var sub in widget.mainCategory.subCategories) {
      final services = _searchQuery.isEmpty
          ? sub.services
          : sub.services.where((s) {
              final q = _searchQuery.toLowerCase();
              return s.name.toLowerCase().contains(q) ||
                  s.description.toLowerCase().contains(q);
            }).toList();
      if (services.isEmpty) continue;

      slivers.add(SliverToBoxAdapter(
          child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
        child: Row(children: [
          Expanded(
              child: Text(sub.name,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900))),
          GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => GrocerySubcategoryPage(
                          mainCategory: widget.mainCategory,
                          initialSubcategory: sub))),
              child: Text('See All \u203A',
                  style: TextStyle(
                      color: _kAccent,
                      fontWeight: FontWeight.w700,
                      fontSize: 13))),
        ]),
      )));

      slivers.add(SliverToBoxAdapter(
          child: SizedBox(
        height: 244,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: services.length,
          itemBuilder: (_, i) => _buildProductCard(services[i], sub, theme),
        ),
      )));
    }
    return slivers;
  }

  // ── Individual product card (Blinkit-style) ──
  Widget _buildProductCard(
      Service item, SubCategory sub, ThemeData theme) {
    final cart = ref.watch(cartProvider);
    final cartItem = cart.getItem(item.id);
    final qty = cartItem?.quantity ?? 0;
    final discountPct = 10 + (item.id.hashCode.abs() % 25); // 10-35% off
    final mrp =
        (item.basePrice * 100 / (100 - discountPct)).roundToDouble();

    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(
            context,
            PageRouteBuilder(
                pageBuilder: (_, __, ___) => ServiceOverviewPage(
                    service: item,
                    mainCategory: widget.mainCategory,
                    subCategory: sub),
                transitionsBuilder: (_, a, __, c) => SlideTransition(
                    position: Tween<Offset>(
                            begin: const Offset(0, 0.15),
                            end: Offset.zero)
                        .animate(CurvedAnimation(
                            parent: a, curve: Curves.easeOutCubic)),
                    child: FadeTransition(opacity: a, child: c)),
                transitionDuration: const Duration(milliseconds: 350)));
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 10, left: 4),
        decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: theme.dividerColor.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2)),
            ]),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Image with discount badge + ADD overlay
          Expanded(
              flex: 5,
              child: Stack(children: [
                Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.3),
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(14)),
                        image: item.imageUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(item.imageUrl),
                                fit: BoxFit.cover)
                            : null),
                    child: item.imageUrl.isEmpty
                        ? Center(
                            child: Icon(Icons.image,
                                color: Colors.grey[400], size: 32))
                        : null),
                // Discount badge
                Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                          color: Colors.green[700],
                          borderRadius: BorderRadius.circular(4)),
                      child: Text('$discountPct% OFF',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800)),
                    )),
                // Favourite icon
                Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_border,
                          color: Colors.white, size: 14),
                    )),
                // ADD button
                Positioned(
                    bottom: 6,
                    right: 6,
                    child: qty > 0
                        ? Container(
                            decoration: BoxDecoration(
                                color: Colors.green[700],
                                borderRadius: BorderRadius.circular(6)),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                      onTap: () => ref
                                          .read(cartProvider.notifier)
                                          .decrementQuantity(item.id),
                                      child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 4),
                                          child: Icon(Icons.remove,
                                              color: Colors.white,
                                              size: 14))),
                                  Padding(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 4),
                                      child: Text('$qty',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12))),
                                  InkWell(
                                      onTap: () => ref
                                          .read(cartProvider.notifier)
                                          .incrementQuantity(item.id),
                                      child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 4),
                                          child: Icon(Icons.add,
                                              color: Colors.white,
                                              size: 14))),
                                ]))
                        : GestureDetector(
                            onTap: () {
                              HomigoeHaptics.selectionChanged();
                              ref
                                  .read(cartProvider.notifier)
                                  .addItem(item.toSubService());
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content:
                                          Text('${item.name} added'),
                                      duration: const Duration(
                                          seconds: 1)));
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 5),
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      color: Colors.green[700]!),
                                  borderRadius:
                                      BorderRadius.circular(6),
                                  color: Colors.white),
                              child: Text('ADD',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Colors.green[700],
                                      fontSize: 12)),
                            ))),
              ])),
          // Details
          Expanded(
              flex: 5,
              child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    // Delivery time
                    Row(children: [
                      Icon(Icons.circle,
                          size: 6, color: Colors.green[600]),
                      const SizedBox(width: 4),
                      Text(item.formattedDuration,
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 4),
                    Text(item.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700, fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ]),
                  // Price row
                  Row(children: [
                    Text(
                        '\u20B9${item.basePrice.toStringAsFixed(0)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                        'MRP \u20B9${mrp.toStringAsFixed(0)}',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                            decoration: TextDecoration.lineThrough)),
                  ]),
                ]),
          )),
        ]),
      ),
    );
  }
}
