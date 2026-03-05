import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'grocery_subcategory_page.dart';
import 'service_overview_page.dart';

/* ────────────────────────────────────────────────────────────────────────
   Blinkit-style Grocery World Page
   • White / light-grey background with green header
   • "Delivery in 10 minutes" yellow badge
   • Promo banner carousel
   • 4-col category grid → GrocerySubcategoryPage
   • Horizontal product shelves with Blinkit-style cards
   • PersistentCartBar
   ──────────────────────────────────────────────────────────────────── */

const _kBG = Color(0xFFF2F3F2);
const _kGreen = Color(0xFF0D8043);
const _kDarkGreen = Color(0xFF064828);
const _kYellow = Color(0xFFF5C518);
const _kAccent = Color(0xFF26A845);

class GroceryWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const GroceryWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<GroceryWorldPage> createState() => _GroceryWorldPageState();
}

class _GroceryWorldPageState extends ConsumerState<GroceryWorldPage> {
  final _searchCtrl = TextEditingController();
  final _bannerCtrl = PageController(viewportFraction: 0.92);
  int _bannerIdx = 0;

  List<SubCategory> get _subs => widget.mainCategory.subCategories;
  List<Service> get _allItems => _subs.expand((s) => s.services).toList();

  @override
  void dispose() {
    _searchCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  // ── BUILD ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final popular = _allItems.where((s) => s.isPopular).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _kBG,
        body: CustomScrollView(
          slivers: [
            _buildHeader(),
            _buildBannerCarousel(),
            _buildCategoryGrid(),
            if (popular.isNotEmpty) _buildShelf('Bestsellers', popular),
            for (final sub in _subs.where((s) => s.services.isNotEmpty))
              _buildShelf(sub.name, sub.services, subcategory: sub),
            _buildLastMile(),
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      elevation: 0,
      backgroundColor: _kGreen,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Grocery & Essentials',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 17,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.favorite_border, color: Colors.white),
          onPressed: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_kDarkGreen, _kGreen],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 52, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Delivery badge
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _kYellow,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.flash_on,
                                color: _kDarkGreen, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'Delivery in 10 minutes',
                              style: TextStyle(
                                color: _kDarkGreen,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Search bar
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search "atta, dal, coke"',
                        hintStyle:
                            TextStyle(color: Colors.grey[400], fontSize: 14),
                        prefixIcon:
                            Icon(Icons.search, color: Colors.grey[400], size: 22),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── BANNER CAROUSEL ───────────────────────────────────────────────

  Widget _buildBannerCarousel() {
    final deals = [
      _Deal('Fresh Vegetables', 'Up to 50% off',
          [const Color(0xFF00C853), const Color(0xFF009624)], Icons.eco),
      _Deal('Dairy & Bread', 'Starting ₹29',
          [const Color(0xFF2196F3), const Color(0xFF0D47A1)], Icons.breakfast_dining),
      _Deal('Snacks & More', 'Buy 2 Get 1',
          [const Color(0xFFFF6D00), const Color(0xFFE65100)], Icons.fastfood),
    ];

    return SliverToBoxAdapter(
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: PageView.builder(
              controller: _bannerCtrl,
              onPageChanged: (i) => setState(() => _bannerIdx = i),
              itemCount: deals.length,
              itemBuilder: (_, i) {
                final d = deals[i];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(colors: d.colors),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(d.title,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(d.subtitle,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                        ),
                        Icon(d.icon,
                            size: 56,
                            color: Colors.white.withValues(alpha: 0.3)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Dot indicators
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              deals.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _bannerIdx ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: i == _bannerIdx
                      ? _kGreen
                      : Colors.grey.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── CATEGORY GRID ─────────────────────────────────────────────────

  Widget _buildCategoryGrid() {
    const icons = [
      Icons.eco_outlined,
      Icons.egg_outlined,
      Icons.local_drink_outlined,
      Icons.bakery_dining_outlined,
      Icons.rice_bowl_outlined,
      Icons.cookie_outlined,
      Icons.cleaning_services_outlined,
      Icons.pets_outlined,
      Icons.local_cafe_outlined,
      Icons.emoji_food_beverage_outlined,
      Icons.icecream_outlined,
      Icons.water_drop_outlined,
    ];

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Shop by Category',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 10,
                childAspectRatio: 0.72,
              ),
              itemCount: _subs.length,
              itemBuilder: (_, i) {
                final sub = _subs[i];
                return GestureDetector(
                  onTap: () {
                    HomigoeHaptics.selectionChanged();
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        transitionDuration:
                            const Duration(milliseconds: 300),
                        pageBuilder: (_, __, ___) =>
                            GrocerySubcategoryPage(
                          mainCategory: widget.mainCategory,
                          initialSubcategory: sub,
                        ),
                        transitionsBuilder: (_, a, __, child) =>
                            FadeTransition(opacity: a, child: child),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _kAccent.withValues(alpha: 0.07),
                          border: Border.all(
                              color: _kAccent.withValues(alpha: 0.15)),
                          image: sub.imageUrl.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(sub.imageUrl),
                                  fit: BoxFit.cover)
                              : null,
                        ),
                        child: sub.imageUrl.isEmpty
                            ? Icon(icons[i % icons.length],
                                color: _kGreen, size: 24)
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sub.name,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── PRODUCT SHELF (horizontal scroll per section) ─────────────────

  Widget _buildShelf(String title, List<Service> items,
      {SubCategory? subcategory}) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w900)),
                ),
                if (subcategory != null)
                  GestureDetector(
                    onTap: () {
                      HomigoeHaptics.selectionChanged();
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          transitionDuration:
                              const Duration(milliseconds: 300),
                          pageBuilder: (_, __, ___) =>
                              GrocerySubcategoryPage(
                            mainCategory: widget.mainCategory,
                            initialSubcategory: subcategory,
                          ),
                          transitionsBuilder: (_, a, __, child) =>
                              FadeTransition(opacity: a, child: child),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Text('see all',
                            style: TextStyle(
                                color: _kGreen,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(width: 2),
                        Icon(Icons.chevron_right, color: _kGreen, size: 18),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 205,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: items.length,
              itemBuilder: (_, i) => _buildProductCard(items[i]),
            ),
          ),
        ],
      ),
    );
  }

  // ── PRODUCT CARD (Blinkit-style) ──────────────────────────────────

  Widget _buildProductCard(Service item) {
    final cart = ref.watch(cartProvider);
    final cartItem = cart.getItem(item.id);
    final qty = cartItem?.quantity ?? 0;

    final dv = item.defaultVariant;
    final hasDiscount = dv != null && dv.price < item.basePrice;
    final displayPrice = hasDiscount ? dv.price : item.basePrice;
    final mrp = hasDiscount ? item.basePrice : null;

    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        final sub = _subs.firstWhere(
          (s) => s.services.contains(item),
          orElse: () => _subs.first,
        );
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (_, __, ___) => ServiceOverviewPage(
              service: item,
              mainCategory: widget.mainCategory,
              subCategory: sub,
            ),
            transitionsBuilder: (_, a, __, child) =>
                FadeTransition(opacity: a, child: child),
          ),
        );
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image area ──
            SizedBox(
              height: 100,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      image: item.imageUrl.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(item.imageUrl),
                              fit: BoxFit.cover)
                          : null,
                    ),
                    child: item.imageUrl.isEmpty
                        ? Icon(Icons.image, color: Colors.grey[300], size: 32)
                        : null,
                  ),
                  // Timer badge
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.flash_on,
                              size: 9, color: _kGreen),
                          const SizedBox(width: 2),
                          Text(item.formattedDuration,
                              style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                  color: _kDarkGreen)),
                        ],
                      ),
                    ),
                  ),
                  // Bestseller badge
                  if (item.isPopular)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        color: _kDarkGreen.withValues(alpha: 0.85),
                        child: const Text('BESTSELLER',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8)),
                      ),
                    ),
                ],
              ),
            ),

            // ── Details ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.name,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            height: 1.2),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    // Variant / weight info
                    if (dv != null)
                      Text(dv.name,
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                              fontWeight: FontWeight.w500)),
                    // Price + ADD
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '\u20B9${displayPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900),
                              ),
                              if (mrp != null)
                                Text(
                                  '\u20B9${mrp.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey[400],
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        qty > 0
                            ? _buildQtyStepper(item, qty)
                            : _buildAddBtn(item),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddBtn(Service item) {
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        ref.read(cartProvider.notifier).addItem(item.toSubService());
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _kAccent.withValues(alpha: 0.08),
          border: Border.all(color: _kAccent),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text('ADD',
            style: TextStyle(
                color: _kAccent,
                fontWeight: FontWeight.w800,
                fontSize: 11)),
      ),
    );
  }

  Widget _buildQtyStepper(Service item, int qty) {
    return Container(
      decoration: BoxDecoration(
        color: _kAccent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () =>
                ref.read(cartProvider.notifier).decrementQuantity(item.id),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              child: Icon(Icons.remove, color: Colors.white, size: 13),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('$qty',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12)),
          ),
          InkWell(
            onTap: () =>
                ref.read(cartProvider.notifier).incrementQuantity(item.id),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              child: Icon(Icons.add, color: Colors.white, size: 13),
            ),
          ),
        ],
      ),
    );
  }

  // ── LAST MILE INFO ────────────────────────────────────────────────

  Widget _buildLastMile() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              _infoRow(
                Icons.verified_user,
                _kAccent.withValues(alpha: 0.08),
                _kGreen,
                'Quality Guaranteed',
                'Freshness checked before dispatch',
              ),
              const Divider(height: 20),
              _infoRow(
                Icons.flash_on,
                _kYellow.withValues(alpha: 0.15),
                const Color(0xFFE6A800),
                'Superfast Delivery',
                'Get your order in as fast as 10 minutes',
              ),
              const Divider(height: 20),
              _infoRow(
                Icons.replay,
                Colors.blue.withValues(alpha: 0.08),
                Colors.blue,
                'Easy Returns',
                'Not happy? Get a refund within 2 hours',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, Color bg, Color fg, String t, String s) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, color: fg, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 13)),
              Text(s,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Helper ──────────────────────────────────────────────────────────

class _Deal {
  final String title, subtitle;
  final List<Color> colors;
  final IconData icon;
  const _Deal(this.title, this.subtitle, this.colors, this.icon);
}
