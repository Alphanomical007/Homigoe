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

/// Appliance repair world — sort, search, quick add-to-cart, warranty badges.
class ApplianceWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const ApplianceWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<ApplianceWorldPage> createState() => _ApplianceWorldPageState();
}

class _ApplianceWorldPageState extends ConsumerState<ApplianceWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  String _sortBy = 'Popular';
  final _searchController = TextEditingController();
  bool _showSearch = false;

  List<Service> get _filteredServices {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty) return [];
    var services = List<Service>.from(subs[_selectedSubIndex].services);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      services = services.where((s) =>
          s.name.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q)).toList();
    }
    switch (_sortBy) {
      case 'Rating':
        services.sort((a, b) => b.rating.compareTo(a.rating));
      case 'Price: Low':
        services.sort((a, b) => a.basePrice.compareTo(b.basePrice));
      case 'Price: High':
        services.sort((a, b) => b.basePrice.compareTo(a.basePrice));
      default:
        services.sort((a, b) {
          if (a.isPopular != b.isPopular) return a.isPopular ? -1 : 1;
          return b.rating.compareTo(a.rating);
        });
    }
    return services;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final subs = widget.mainCategory.subCategories;
    final services = _filteredServices;
    const Color kTheme = Color(0xFF1565C0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── App Bar ──
            SliverAppBar(
              expandedHeight: 200, pinned: true,
              backgroundColor: kTheme,
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                IconButton(
                  icon: Icon(_showSearch ? Icons.close : Icons.search, color: Colors.white),
                  onPressed: () => setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) { _searchController.clear(); _searchQuery = ''; }
                  }),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 56),
                title: Text(widget.mainCategory.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Image.network(widget.mainCategory.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: kTheme)),
                  Container(decoration: BoxDecoration(gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, kTheme.withValues(alpha: 0.8), kTheme]))),
                ]),
              ),
            ),

            // ── Search ──
            if (_showSearch)
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search appliance services...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(icon: const Icon(Icons.clear),
                            onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); })
                        : null,
                    filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
              )),

            // ── Promo banner ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF0D47A1)]),
                ),
                child: Row(children: [
                  Container(padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.verified_user, color: Colors.white, size: 28)),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Expert Technicians', style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('90-day warranty on all repairs • Genuine parts', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
                  ])),
                ]),
              ),
            )),

            // ── Sort chips ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: SizedBox(height: 44, child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['Popular', 'Rating', 'Price: Low', 'Price: High'].map((f) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f, style: TextStyle(fontSize: 12, fontWeight: _sortBy == f ? FontWeight.w700 : FontWeight.w500,
                        color: _sortBy == f ? Colors.white : cs.onSurface)),
                    selected: _sortBy == f,
                    onSelected: (_) => setState(() => _sortBy = f),
                    selectedColor: kTheme, backgroundColor: cs.surface,
                    side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                )).toList(),
              )),
            )),

            // ── Subcategory chips ──
            if (subs.isNotEmpty) SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: SizedBox(height: 48, child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: subs.length,
                itemBuilder: (context, i) {
                  final sel = i == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(subs[i].name), selected: sel,
                    onSelected: (_) { setState(() => _selectedSubIndex = i); HomigoeHaptics.selectionChanged(); },
                    selectedColor: Colors.blue[100],
                    labelStyle: TextStyle(color: sel ? kTheme : cs.onSurfaceVariant,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? const BorderSide(color: Color(0xFF64B5F6)) : BorderSide(color: cs.outlineVariant),
                  ));
                },
              )),
            )),

            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(children: [
                Text('AVAILABLE SERVICES', style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
                const Spacer(),
                Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
              ]),
            )),

            // ── Service cards ──
            if (services.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate(
                (context, i) => _ServiceCard(
                  service: services[i], sub: subs[_selectedSubIndex],
                  mainCategory: widget.mainCategory, ref: ref, themeColor: kTheme),
                childCount: services.length,
              ))
            else
              SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.build_outlined, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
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
}

class _ServiceCard extends StatelessWidget {
  final Service service;
  final SubCategory sub;
  final MainCategory mainCategory;
  final WidgetRef ref;
  final Color themeColor;
  const _ServiceCard({required this.service, required this.sub, required this.mainCategory, required this.ref, required this.themeColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = ref.watch(cartProvider);
    final qty = cart.getItem(service.id)?.quantity ?? 0;
    final hasRating = service.rating > 0 && service.reviewCount > 0;

    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(context, PageRouteBuilder(
            pageBuilder: (_, __, ___) => ServiceOverviewPage(
                mainCategory: mainCategory, subCategory: sub, service: service),
            transitionsBuilder: (_, a, __, c) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: FadeTransition(opacity: a, child: c)),
            transitionDuration: const Duration(milliseconds: 350)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            child: Stack(children: [
              Image.network(service.imageUrl, width: 110, height: 120, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(width: 110, height: 120, color: themeColor.withValues(alpha: 0.08),
                    child: Icon(Icons.build, color: themeColor.withValues(alpha: 0.4), size: 36))),
              if (service.isPopular) Positioned(top: 6, left: 6, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.deepOrange, borderRadius: BorderRadius.circular(4)),
                child: const Text('POPULAR', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
              )),
              if (service.isNew && !service.isPopular) Positioned(top: 6, left: 6, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.amber[700], borderRadius: BorderRadius.circular(4)),
                child: const Text('NEW', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
              )),
            ]),
          ),
          Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(service.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              if (hasRating) Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [
                Icon(Icons.star, color: Colors.amber[700], size: 14), const SizedBox(width: 3),
                Text('${service.rating.toStringAsFixed(1)} (${service.reviewCount})',
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontWeight: FontWeight.w500)),
              ])),
              Row(children: [
                Text('₹${service.basePrice.toStringAsFixed(0)}',
                    style: theme.textTheme.titleSmall?.copyWith(color: themeColor, fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Icon(Icons.schedule, size: 12, color: Colors.grey[500]),
                const SizedBox(width: 2),
                Text(service.formattedDuration, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500], fontSize: 11)),
              ]),
              const SizedBox(height: 4),
              // Warranty badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.green[200]!)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.verified, size: 10, color: Colors.green[700]),
                  const SizedBox(width: 3),
                  Text('90-day warranty', style: TextStyle(fontSize: 9, color: Colors.green[700], fontWeight: FontWeight.w600)),
                ]),
              ),
            ],
          ))),
          // ADD / Qty
          Padding(padding: const EdgeInsets.only(right: 12), child: qty > 0
              ? _QuantityCtrl(serviceId: service.id, qty: qty, color: themeColor, ref: ref)
              : _AddBtn(service: service, color: themeColor, ref: ref, ctx: context)),
        ]),
      ),
    );
  }
}

class _AddBtn extends StatelessWidget {
  final Service service; final Color color; final WidgetRef ref; final BuildContext ctx;
  const _AddBtn({required this.service, required this.color, required this.ref, required this.ctx});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        ref.read(cartProvider.notifier).addItem(service.toSubService());
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('${service.name} added'), duration: const Duration(seconds: 1)));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(8), color: color.withValues(alpha: 0.08)),
        child: Text('ADD', style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 12)),
      ),
    );
  }
}

class _QuantityCtrl extends StatelessWidget {
  final String serviceId; final int qty; final Color color; final WidgetRef ref;
  const _QuantityCtrl({required this.serviceId, required this.qty, required this.color, required this.ref});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        InkWell(onTap: () => ref.read(cartProvider.notifier).decrementQuantity(serviceId),
            child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Icon(Icons.remove, color: Colors.white, size: 14))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
        InkWell(onTap: () => ref.read(cartProvider.notifier).incrementQuantity(serviceId),
            child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Icon(Icons.add, color: Colors.white, size: 14))),
      ]),
    );
  }
}
