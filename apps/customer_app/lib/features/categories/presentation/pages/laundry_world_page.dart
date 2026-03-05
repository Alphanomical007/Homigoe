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

/// Laundry world — service mode toggle (Wash&Fold/Wash&Iron/Dry Clean), express, search/sort, add-to-cart.
class LaundryWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const LaundryWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<LaundryWorldPage> createState() => _LaundryWorldPageState();
}

class _LaundryWorldPageState extends ConsumerState<LaundryWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  String _sortBy = 'Popular';
  int _serviceMode = 0; // 0=Wash&Fold, 1=Wash&Iron, 2=Dry Clean
  bool _expressDelivery = false;
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFF0288D1);
  static const _modes = ['Wash & Fold', 'Wash & Iron', 'Dry Clean'];
  static const _modeIcons = [Icons.local_laundry_service, Icons.iron, Icons.dry_cleaning];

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
                decoration: InputDecoration(hintText: 'Search laundry services...', prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Service mode toggle (unique feature) ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: cs.surfaceContainerHighest.withValues(alpha: 0.4)),
                child: Row(children: List.generate(3, (i) {
                  final sel = _serviceMode == i;
                  return Expanded(child: GestureDetector(
                    onTap: () { setState(() => _serviceMode = i); HomigoeHaptics.selectionChanged(); },
                    child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10), alignment: Alignment.center,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: sel ? kTheme : Colors.transparent),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(_modeIcons[i], size: 16, color: sel ? Colors.white : cs.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Flexible(child: Text(_modes[i], style: TextStyle(fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                            color: sel ? Colors.white : cs.onSurfaceVariant, fontSize: 11), overflow: TextOverflow.ellipsis)),
                      ]),
                    ),
                  ));
                })),
              ),
            )),

            // Express delivery toggle
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
                  color: _expressDelivery ? Colors.amber[50] : cs.surfaceContainerHighest.withValues(alpha: 0.2),
                  border: Border.all(color: _expressDelivery ? Colors.amber[400]! : cs.outlineVariant)),
                child: Row(children: [
                  Icon(Icons.bolt, color: _expressDelivery ? Colors.amber[700] : Colors.grey[500], size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Express Delivery', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13,
                        color: _expressDelivery ? Colors.amber[800] : cs.onSurface)),
                    Text('Get it within 6 hours', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                  ])),
                  Switch(value: _expressDelivery,
                    onChanged: (v) { setState(() => _expressDelivery = v); HomigoeHaptics.selectionChanged(); },
                    activeThumbColor: Colors.amber[700]),
                ]),
              ),
            )),

            // Pricing info
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Container(padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFF0288D1), Color(0xFF01579B)])),
                child: Row(children: [
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.local_laundry_service, color: Colors.white, size: 26)),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_modes[_serviceMode], style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text(_expressDelivery ? 'Express: 6hr delivery included' : 'Standard: 24-48hr delivery',
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
                  ])),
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
                    selectedColor: Colors.lightBlue[100], labelStyle: TextStyle(color: sel ? kTheme : cs.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: Colors.lightBlue[300]!) : BorderSide(color: cs.outlineVariant)));
                }),
            ))),

            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('SERVICES', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ]))),

            if (services.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate((ctx, i) {
                final s = services[i]; final cart = ref.watch(cartProvider); final qty = cart.getItem(s.id)?.quantity ?? 0;
                return _buildCard(theme, s, subs[_selectedSubIndex], qty);
              }, childCount: services.length))
            else SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.local_laundry_service_outlined, size: 64, color: Colors.grey[300]), const SizedBox(height: 16),
              Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No services available',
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
    final displayPrice = _expressDelivery ? s.basePrice * 1.3 : s.basePrice;
    return GestureDetector(
      onTap: () { HomigoeHaptics.selectionChanged();
        Navigator.push(context, PageRouteBuilder(
          pageBuilder: (_, __, ___) => ServiceOverviewPage(mainCategory: widget.mainCategory, subCategory: sub, service: s),
          transitionsBuilder: (_, a, __, c) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: FadeTransition(opacity: a, child: c)),
          transitionDuration: const Duration(milliseconds: 350))); },
      child: Container(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))]),
        child: Row(children: [
          ClipRRect(borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            child: Image.network(s.imageUrl, width: 110, height: 120, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 110, height: 120, color: kTheme.withValues(alpha: 0.08),
                  child: Icon(Icons.local_laundry_service, color: kTheme.withValues(alpha: 0.4), size: 36)))),
          Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            if (hasRating) Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [
              Icon(Icons.star, color: Colors.amber[700], size: 14), const SizedBox(width: 3),
              Text('${s.rating.toStringAsFixed(1)} (${s.reviewCount})', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontWeight: FontWeight.w500)),
            ])),
            Row(children: [
              Text('₹${displayPrice.toStringAsFixed(0)}', style: theme.textTheme.titleSmall?.copyWith(color: kTheme, fontWeight: FontWeight.w800)),
              if (_expressDelivery) ...[
                const SizedBox(width: 4),
                Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(4)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.bolt, size: 10, color: Colors.amber[800]),
                    Text('Express', style: TextStyle(fontSize: 8, color: Colors.amber[800], fontWeight: FontWeight.w700)),
                  ])),
              ],
            ]),
          ]))),
          Padding(padding: const EdgeInsets.only(right: 12), child: qty > 0
              ? Container(decoration: BoxDecoration(color: kTheme, borderRadius: BorderRadius.circular(8)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    InkWell(onTap: () => ref.read(cartProvider.notifier).decrementQuantity(s.id), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Icon(Icons.remove, color: Colors.white, size: 14))),
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
                    InkWell(onTap: () => ref.read(cartProvider.notifier).incrementQuantity(s.id), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Icon(Icons.add, color: Colors.white, size: 14))),
                  ]))
              : GestureDetector(
                  onTap: () { HomigoeHaptics.selectionChanged(); ref.read(cartProvider.notifier).addItem(s.toSubService());
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${s.name} added'), duration: const Duration(seconds: 1))); },
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(border: Border.all(color: kTheme), borderRadius: BorderRadius.circular(8), color: kTheme.withValues(alpha: 0.08)),
                    child: const Text('ADD', style: TextStyle(fontWeight: FontWeight.w800, color: kTheme, fontSize: 12))))),
        ]),
      ),
    );
  }
}
