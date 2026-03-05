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

/// Entertainment world — genre filters, poster cards, age rating badges, search/sort, book action.
class EntertainmentWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const EntertainmentWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<EntertainmentWorldPage> createState() => _EntertainmentWorldPageState();
}

class _EntertainmentWorldPageState extends ConsumerState<EntertainmentWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  String _sortBy = 'Popular';
  int _genreFilter = 0; // 0=All
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFF1A1A2E);
  static const Color kAccent = Color(0xFFE94560);
  static const _genres = ['All', 'Action', 'Comedy', 'Music', 'Drama', 'Sports'];
  static const _genreIcons = [Icons.apps, Icons.local_fire_department, Icons.sentiment_very_satisfied, Icons.music_note, Icons.theater_comedy, Icons.sports_soccer];

  List<Service> get _filteredServices {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty) return [];
    var list = List<Service>.from(subs[_selectedSubIndex].services);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((s) => s.name.toLowerCase().contains(q) || s.description.toLowerCase().contains(q)).toList();
    }
    // Genre filter by keyword matching
    if (_genreFilter > 0) {
      final genre = _genres[_genreFilter].toLowerCase();
      final filtered = list.where((s) => s.name.toLowerCase().contains(genre) || s.description.toLowerCase().contains(genre)).toList();
      if (filtered.isNotEmpty) list = filtered;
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
    final subs = widget.mainCategory.subCategories;
    final services = _filteredServices;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F1A),
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverAppBar(expandedHeight: 200, pinned: true, backgroundColor: kTheme,
              surfaceTintColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white),
              actions: [IconButton(icon: Icon(_showSearch ? Icons.close : Icons.search, color: Colors.white),
                  onPressed: () => setState(() { _showSearch = !_showSearch; if (!_showSearch) { _searchController.clear(); _searchQuery = ''; } }))],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 56),
                title: Text(widget.mainCategory.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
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
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(hintText: 'Search events, shows & more...', hintStyle: TextStyle(color: Colors.grey[500]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: Icon(Icons.clear, color: Colors.grey[400]), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: Colors.white.withValues(alpha: 0.08),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Genre filters (unique feature) ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: SizedBox(height: 78, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: _genres.length,
                itemBuilder: (_, i) {
                  final sel = _genreFilter == i;
                  return GestureDetector(
                    onTap: () { setState(() => _genreFilter = i); HomigoeHaptics.selectionChanged(); },
                    child: Container(margin: const EdgeInsets.only(right: 10), width: 68,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
                        gradient: sel ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [kAccent, Color(0xFFC62828)]) : null,
                        color: sel ? null : Colors.white.withValues(alpha: 0.06),
                        border: sel ? null : Border.all(color: Colors.white.withValues(alpha: 0.1))),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(_genreIcons[i], size: 22, color: sel ? Colors.white : Colors.grey[400]),
                        const SizedBox(height: 4),
                        Text(_genres[i], style: TextStyle(fontSize: 10, fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                            color: sel ? Colors.white : Colors.grey[400])),
                      ]),
                    ),
                  );
                },
              )),
            )),

            // NOW SHOWING banner
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Container(padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(colors: [Color(0xFFE94560), Color(0xFFC62828)])),
                child: Row(children: [
                  const Icon(Icons.local_activity, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('NOW SHOWING', style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                    Text('Book events, shows & experiences near you', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9), fontSize: 11)),
                  ])),
                ]),
              ),
            )),

            // Sort
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: SizedBox(height: 44,
              child: ListView(scrollDirection: Axis.horizontal, children: ['Popular', 'Rating', 'Price: Low', 'Price: High'].map((f) => Padding(
                padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                  label: Text(f, style: TextStyle(fontSize: 12, fontWeight: _sortBy == f ? FontWeight.w700 : FontWeight.w500, color: _sortBy == f ? Colors.white : Colors.grey[400])),
                  selected: _sortBy == f, onSelected: (_) => setState(() => _sortBy = f),
                  selectedColor: kAccent, backgroundColor: Colors.white.withValues(alpha: 0.06),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              )).toList()),
            ))),

            if (subs.isNotEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: SizedBox(height: 48,
              child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: subs.length,
                itemBuilder: (_, i) { final sel = i == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(subs[i].name), selected: sel,
                    onSelected: (_) { setState(() => _selectedSubIndex = i); HomigoeHaptics.selectionChanged(); },
                    selectedColor: kAccent.withValues(alpha: 0.3),
                    labelStyle: TextStyle(color: sel ? Colors.white : Colors.grey[500], fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: kAccent.withValues(alpha: 0.5)) : BorderSide(color: Colors.white.withValues(alpha: 0.1))));
                }),
            ))),

            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('EVENTS & SHOWS', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[500], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
            ]))),

            // Poster-style cards
            if (services.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((ctx, i) {
                    final s = services[i]; final cart = ref.watch(cartProvider); final qty = cart.getItem(s.id)?.quantity ?? 0;
                    return _buildPosterCard(theme, s, subs[_selectedSubIndex], qty, i);
                  }, childCount: services.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.58),
                ),
              )
            else SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.movie_outlined, size: 64, color: Colors.grey[700]), const SizedBox(height: 16),
              Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No events available',
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[600])),
            ]))),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  Widget _buildPosterCard(ThemeData theme, Service s, SubCategory sub, int qty, int index) {
    final ageRatings = ['U', 'U/A', 'A', 'U/A 13+'];
    final ageRating = ageRatings[index % ageRatings.length];
    return GestureDetector(
      onTap: () { HomigoeHaptics.selectionChanged();
        Navigator.push(context, PageRouteBuilder(
          pageBuilder: (_, __, ___) => ServiceOverviewPage(mainCategory: widget.mainCategory, subCategory: sub, service: s),
          transitionsBuilder: (_, a, __, c) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: FadeTransition(opacity: a, child: c)),
          transitionDuration: const Duration(milliseconds: 350))); },
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
            color: Colors.white.withValues(alpha: 0.05),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08))),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Poster image
          Expanded(flex: 5, child: Stack(children: [
            Image.network(s.imageUrl, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: kAccent.withValues(alpha: 0.15),
                  child: Center(child: Icon(Icons.movie, color: kAccent.withValues(alpha: 0.4), size: 36)))),
            // Age rating badge
            Positioned(top: 8, left: 8, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 0.5)),
              child: Text(ageRating, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
            )),
            if (s.isPopular) Positioned(top: 8, right: 8, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(4)),
              child: const Text('HOT', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
            )),
            if (s.rating > 0) Positioned(bottom: 8, left: 8, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(6)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.star, size: 12, color: Colors.amber[600]),
                const SizedBox(width: 2),
                Text(s.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
            )),
          ])),
          // Info
          Expanded(flex: 3, child: Padding(padding: const EdgeInsets.all(10), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(s.name, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.white),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              Text('₹${s.basePrice.toStringAsFixed(0)} onwards', style: TextStyle(color: kAccent, fontWeight: FontWeight.w700, fontSize: 12)),
              SizedBox(width: double.infinity, child: qty > 0
                  ? Container(alignment: Alignment.center, decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(8)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        InkWell(onTap: () => ref.read(cartProvider.notifier).decrementQuantity(s.id),
                            child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Icon(Icons.remove, color: Colors.white, size: 14))),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
                        InkWell(onTap: () => ref.read(cartProvider.notifier).incrementQuantity(s.id),
                            child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Icon(Icons.add, color: Colors.white, size: 14))),
                      ]))
                  : GestureDetector(
                      onTap: () { HomigoeHaptics.selectionChanged(); ref.read(cartProvider.notifier).addItem(s.toSubService());
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${s.name} added'), duration: const Duration(seconds: 1))); },
                      child: Container(alignment: Alignment.center, padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(border: Border.all(color: kAccent), borderRadius: BorderRadius.circular(8), color: kAccent.withValues(alpha: 0.15)),
                        child: const Text('BOOK NOW', style: TextStyle(fontWeight: FontWeight.w800, color: kAccent, fontSize: 11))))),
            ],
          ))),
        ]),
      ),
    );
  }
}
