import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

/// Dineout world — table booking style, cuisine filter, people selector, search/sort, book-to-cart.
class DineoutWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  final String? initialSubCategoryId;
  const DineoutWorldPage({super.key, required this.mainCategory, this.initialSubCategoryId});
  @override
  ConsumerState<DineoutWorldPage> createState() => _DineoutWorldPageState();
}

class _DineoutWorldPageState extends ConsumerState<DineoutWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  String _sortBy = 'Popular';
  int _guests = 2;
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFFE53935);

  @override
  void initState() {
    super.initState();
    if (widget.initialSubCategoryId != null) {
      final idx = widget.mainCategory.subCategories.indexWhere((s) => s.id == widget.initialSubCategoryId);
      if (idx >= 0) _selectedSubIndex = idx;
    }
  }

  List<Service> get _filteredServices {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty) return [];
    var list = List<Service>.from(subs[_selectedSubIndex].services);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((s) => s.name.toLowerCase().contains(q) || s.description.toLowerCase().contains(q)).toList();
    }
    switch (_sortBy) {
      case 'Rating': list.sort((a, b) => b.rating.compareTo(a.rating));
      case 'Price: Low': list.sort((a, b) => a.basePrice.compareTo(b.basePrice));
      case 'Price: High': list.sort((a, b) => b.basePrice.compareTo(a.basePrice));
      default: list.sort((a, b) { if (a.isPopular != b.isPopular) return a.isPopular ? -1 : 1; return b.rating.compareTo(a.rating); });
    }
    return list;
  }

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final subs = widget.mainCategory.subCategories;
    final services = _filteredServices;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverAppBar(expandedHeight: 220, pinned: true, backgroundColor: kTheme,
              surfaceTintColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white),
              actions: [IconButton(icon: Icon(_showSearch ? Icons.close : Icons.search, color: Colors.white),
                  onPressed: () => setState(() { _showSearch = !_showSearch; if (!_showSearch) { _searchController.clear(); _searchQuery = ''; } }))],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 56),
                title: Text('Dineout', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Image.network(widget.mainCategory.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: kTheme)),
                  Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, kTheme.withValues(alpha: 0.8), kTheme]))),
                ]),
              ),
            ),

            if (_showSearch) SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(controller: _searchController, autofocus: true, onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(hintText: 'Search restaurants...', prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Guest picker & promo (unique feature) ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFFE53935), Color(0xFFC62828)])),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                      child: Text('FLAT 50% OFF', style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.w800, fontSize: 10))),
                    const SizedBox(height: 8),
                    Text('Book a Table', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                    Text('Pre-book & enjoy discounts', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9), fontSize: 11)),
                  ])),
                  Column(children: [
                    Text('Guests', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11)),
                    const SizedBox(height: 4),
                    Row(children: [
                      GestureDetector(onTap: () { if (_guests > 1) { setState(() => _guests--); HomigoeHaptics.selectionChanged(); } },
                        child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.remove, color: Colors.white, size: 16))),
                      Container(margin: const EdgeInsets.symmetric(horizontal: 10), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Text('$_guests', style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.w800, fontSize: 16))),
                      GestureDetector(onTap: () { if (_guests < 12) { setState(() => _guests++); HomigoeHaptics.selectionChanged(); } },
                        child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.add, color: Colors.white, size: 16))),
                    ]),
                  ]),
                ]),
              ),
            )),

            // Sort
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: SizedBox(height: 44,
              child: ListView(scrollDirection: Axis.horizontal, children: ['Popular', 'Rating', 'Price: Low', 'Price: High'].map((f) => Padding(
                padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                  label: Text(f, style: TextStyle(fontSize: 12, fontWeight: _sortBy == f ? FontWeight.w700 : FontWeight.w500, color: _sortBy == f ? Colors.white : cs.onSurface)),
                  selected: _sortBy == f, onSelected: (_) => setState(() => _sortBy = f),
                  selectedColor: kTheme, backgroundColor: cs.surface, side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              )).toList()),
            ))),

            if (subs.isNotEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: SizedBox(height: 48,
              child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: subs.length,
                itemBuilder: (_, i) { final sel = i == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(subs[i].name), selected: sel,
                    onSelected: (_) { setState(() => _selectedSubIndex = i); HomigoeHaptics.selectionChanged(); },
                    selectedColor: Colors.red[100], labelStyle: TextStyle(color: sel ? kTheme : cs.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: Colors.red[300]!) : BorderSide(color: cs.outlineVariant)));
                }),
            ))),

            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('RESTAURANTS', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ]))),

            if (services.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate((ctx, i) {
                final s = services[i]; final cart = ref.watch(cartProvider); final qty = cart.getItem(s.id)?.quantity ?? 0;
                return _buildCard(theme, s, subs[_selectedSubIndex], qty);
              }, childCount: services.length))
            else SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.restaurant_outlined, size: 64, color: Colors.grey[300]), const SizedBox(height: 16),
              Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No restaurants available',
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
            ]))),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  Widget _buildCard(ThemeData theme, Service s, SubCategory sub, int qty) {
    final hasRating = s.rating > 0 && s.reviewCount > 0;
    final ratingColor = s.rating >= 4.0 ? Colors.green[700]! : (s.rating >= 3.0 ? Colors.orange[700]! : Colors.red[600]!);
    return GestureDetector(
      onTap: () { HomigoeHaptics.selectionChanged();
        Navigator.push(context, PageRouteBuilder(
          pageBuilder: (_, __, ___) => ServiceOverviewPage(mainCategory: widget.mainCategory, subCategory: sub, service: s),
          transitionsBuilder: (_, a, __, c) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: FadeTransition(opacity: a, child: c)),
          transitionDuration: const Duration(milliseconds: 350))); },
      child: Container(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))]),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            Container(height: 160, width: double.infinity,
              decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest,
                image: s.imageUrl.isNotEmpty ? DecorationImage(image: NetworkImage(s.imageUrl), fit: BoxFit.cover) : null),
              child: s.imageUrl.isEmpty ? Center(child: Icon(Icons.restaurant, size: 48, color: Colors.grey[400])) : null),
            Positioned(bottom: 0, left: 0, right: 0, child: Container(height: 50,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withValues(alpha: 0.5), Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.topCenter)))),
            Positioned(bottom: 10, right: 12, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)]),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.people, size: 13, color: Colors.black54),
                const SizedBox(width: 4),
                Text('$_guests guests', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black87)),
              ]),
            )),
            if (s.isPopular) Positioned(top: 12, left: 12, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: kTheme, borderRadius: BorderRadius.circular(6)),
              child: const Text('POPULAR', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
            )),
          ]),
          Padding(padding: const EdgeInsets.fromLTRB(16, 14, 12, 14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 17), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(sub.name, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontSize: 13)),
              const SizedBox(height: 2),
              Text('₹${s.basePrice.toStringAsFixed(0)} for two · ${s.formattedDuration}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500], fontSize: 12)),
            ])),
            const SizedBox(width: 8),
            Column(children: [
              if (hasRating) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(color: ratingColor, borderRadius: BorderRadius.circular(8)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(s.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(width: 3), const Icon(Icons.star, color: Colors.white, size: 13),
                ])),
              const SizedBox(height: 8),
              qty > 0
                  ? Container(decoration: BoxDecoration(color: kTheme, borderRadius: BorderRadius.circular(8)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        InkWell(onTap: () => ref.read(cartProvider.notifier).decrementQuantity(s.id), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Icon(Icons.remove, color: Colors.white, size: 14))),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
                        InkWell(onTap: () => ref.read(cartProvider.notifier).incrementQuantity(s.id), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Icon(Icons.add, color: Colors.white, size: 14))),
                      ]))
                  : GestureDetector(
                      onTap: () { HomigoeHaptics.selectionChanged(); ref.read(cartProvider.notifier).addItem(s.toSubService());
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${s.name} booked'), duration: const Duration(seconds: 1))); },
                      child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(border: Border.all(color: kTheme), borderRadius: BorderRadius.circular(8), color: kTheme.withValues(alpha: 0.08)),
                        child: const Text('BOOK', style: TextStyle(fontWeight: FontWeight.w800, color: kTheme, fontSize: 12)))),
            ]),
          ])),
        ]),
      ),
    );
  }
}
