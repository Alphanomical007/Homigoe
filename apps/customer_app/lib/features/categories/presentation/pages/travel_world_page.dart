import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../search/domain/models/service_provider.dart';
import '../../application/nearby_providers_provider.dart';
import '../widgets/provider_profile_sheet.dart';
import 'service_overview_page.dart';

/// Travel world — trip planner, guest count stepper, large image cards, provider listings.
class TravelWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const TravelWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<TravelWorldPage> createState() => _TravelWorldPageState();
}

class _TravelWorldPageState extends ConsumerState<TravelWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  int _guests = 2;
  int _tripType = 0; // 0=One Way, 1=Round Trip
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFF7B1FA2);

  List<SubCategory> get _subs => widget.mainCategory.subCategories;

  List<Service> get _currentServices {
    if (_subs.isEmpty) return [];
    var list = List<Service>.from(_subs[_selectedSubIndex].services);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((s) => s.name.toLowerCase().contains(q) || s.description.toLowerCase().contains(q)).toList();
    }
    list.sort((a, b) { if (a.isPopular != b.isPopular) return a.isPopular ? -1 : 1; return b.rating.compareTo(a.rating); });
    return list;
  }

  List<ServiceProvider> _filterProviders(List<ServiceProvider> all) {
    if (_searchQuery.isEmpty) return all;
    final q = _searchQuery.toLowerCase();
    return all.where((p) => p.name.toLowerCase().contains(q) || (p.description?.toLowerCase().contains(q) ?? false)).toList();
  }

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final subs = _subs;
    final services = _currentServices;
    final providersAsync = ref.watch(nearbyProvidersStreamProvider(widget.mainCategory.id));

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
                decoration: InputDecoration(hintText: 'Search destinations & packages...', prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Trip planner ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFF4A148C)])),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.flight_takeoff, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text('Plan Your Trip', style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 12),

                  // Trip type toggle
                  Container(padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.white.withValues(alpha: 0.15)),
                    child: Row(children: [0, 1].map((i) {
                      final sel = _tripType == i;
                      return Expanded(child: GestureDetector(
                        onTap: () { setState(() => _tripType = i); HomigoeHaptics.selectionChanged(); },
                        child: Container(padding: const EdgeInsets.symmetric(vertical: 8), alignment: Alignment.center,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: sel ? Colors.white : Colors.transparent),
                          child: Text(i == 0 ? 'One Way' : 'Round Trip',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: sel ? kTheme : Colors.white.withValues(alpha: 0.8))),
                        ),
                      ));
                    }).toList()),
                  ),
                  const SizedBox(height: 12),

                  // Guest count
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Travellers', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(children: [
                        GestureDetector(onTap: () { if (_guests > 1) { setState(() => _guests--); HomigoeHaptics.selectionChanged(); } },
                          child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.remove, color: Colors.white, size: 16))),
                        Container(margin: const EdgeInsets.symmetric(horizontal: 12), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                          child: Text('$_guests', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16))),
                        GestureDetector(onTap: () { if (_guests < 10) { setState(() => _guests++); HomigoeHaptics.selectionChanged(); } },
                          child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.add, color: Colors.white, size: 16))),
                      ]),
                    ])),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('Per person from', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10)),
                      Text('₹${_tripType == 1 ? "1,999" : "999"}', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                    ]),
                  ]),
                ]),
              ),
            )),

            // Subcategory tabs
            if (subs.isNotEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: SizedBox(height: 48,
              child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: subs.length,
                itemBuilder: (_, i) { final sel = i == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(subs[i].name), selected: sel,
                    onSelected: (_) { setState(() => _selectedSubIndex = i); HomigoeHaptics.selectionChanged(); },
                    selectedColor: Colors.purple[100], labelStyle: TextStyle(color: sel ? kTheme : cs.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: Colors.purple[300]!) : BorderSide(color: cs.outlineVariant)));
                }),
            ))),

            // Services header
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('PACKAGES & SERVICES', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ]))),

            // Large image cards for travel
            if (services.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate((ctx, i) => _buildServiceCard(theme, services[i], subs[_selectedSubIndex]),
                childCount: services.length))
            else SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.travel_explore, size: 64, color: Colors.grey[300]), const SizedBox(height: 16),
                Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No packages available',
                    style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
              ])))),

            // ── Nearby travel agents ──
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 20, 16, 8), child:
              Text('NEARBY TRAVEL AGENTS', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)))),

            providersAsync.when(
              loading: () => const SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: kTheme)))),
              error: (_, __) => SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24),
                child: Center(child: Text('Unable to load travel agents', style: TextStyle(color: Colors.grey[500]))))),
              data: (providers) {
                final filtered = _filterProviders(providers);
                if (filtered.isEmpty) {
                  return SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24),
                    child: Center(child: Text('No travel agents available nearby', style: TextStyle(color: Colors.grey[500])))));
                }
                return SliverList(delegate: SliverChildBuilderDelegate((_, i) => _buildProviderCard(theme, filtered[i]), childCount: filtered.length));
              },
            ),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard(ThemeData theme, Service s, SubCategory sub) {
    final hasRating = s.rating > 0 && s.reviewCount > 0;
    return GestureDetector(
      onTap: () { HomigoeHaptics.selectionChanged();
        Navigator.push(context, PageRouteBuilder(
          pageBuilder: (_, __, ___) => ServiceOverviewPage(mainCategory: widget.mainCategory, subCategory: sub, service: s),
          transitionsBuilder: (_, a, __, c) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: FadeTransition(opacity: a, child: c)),
          transitionDuration: const Duration(milliseconds: 350))); },
      child: Container(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))]),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          // Large image
          Stack(children: [
            Image.network(s.imageUrl, height: 160, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 160, color: kTheme.withValues(alpha: 0.08),
                  child: Center(child: Icon(Icons.travel_explore, size: 48, color: kTheme.withValues(alpha: 0.3))))),
            Positioned(top: 10, right: 10, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.people, color: Colors.white, size: 14),
                const SizedBox(width: 4),
                Text('$_guests pax', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
            )),
            if (s.isPopular) Positioned(top: 10, left: 10, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: kTheme, borderRadius: BorderRadius.circular(8)),
              child: const Text('TRENDING', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
            )),
          ]),
          Padding(padding: const EdgeInsets.all(14), child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              if (hasRating) Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [
                Icon(Icons.star, color: Colors.amber[700], size: 14), const SizedBox(width: 3),
                Text('${s.rating.toStringAsFixed(1)} (${s.reviewCount})', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
              ])),
              Text('₹${(s.basePrice * _guests).toStringAsFixed(0)} total · ${s.formattedDuration}',
                  style: TextStyle(color: kTheme, fontWeight: FontWeight.w700)),
            ])),
            const SizedBox(width: 12),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ])),
        ]),
      ),
    );
  }

  Widget _buildProviderCard(ThemeData theme, ServiceProvider p) {
    return GestureDetector(
      onTap: () => ProviderProfileSheet.show(context, provider: p, themeColor: kTheme, categoryName: widget.mainCategory.name),
      child: Container(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))]),
        child: Row(children: [
          _avatar(_initials(p.name), p.photoUrl, 22),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(p.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
              if (p.isVerified) Padding(padding: const EdgeInsets.only(left: 4),
                child: Icon(Icons.verified, size: 15, color: Colors.purple[400])),
            ]),
            const SizedBox(height: 3),
            Row(children: [
              if (p.rating > 0) ...[Icon(Icons.star, size: 13, color: Colors.amber[700]), const SizedBox(width: 2),
                Text(p.rating.toStringAsFixed(1), style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 11)),
                if (p.reviewCount > 0) Text(' (${p.reviewCount})', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500], fontSize: 10)),
                const SizedBox(width: 8)],
              Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(color: p.isAvailable ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(p.isAvailable ? 'Online' : 'Offline',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: p.isAvailable ? Colors.green[700] : Colors.grey[500]))),
            ]),
            if (p.services != null && p.services!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5),
              child: Wrap(spacing: 4, runSpacing: 4, children: p.services!.take(3).map((s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: kTheme.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(4)),
                child: Text(s, style: TextStyle(fontSize: 9, color: kTheme.withValues(alpha: 0.8), fontWeight: FontWeight.w500)),
              )).toList())),
          ])),
          Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
        ]),
      ),
    );
  }

  Widget _avatar(String initials, String? photoUrl, double radius) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(radius: radius, backgroundImage: NetworkImage(photoUrl),
        backgroundColor: kTheme.withValues(alpha: 0.1));
    }
    return CircleAvatar(radius: radius, backgroundColor: kTheme.withValues(alpha: 0.1),
      child: Text(initials, style: TextStyle(color: kTheme, fontWeight: FontWeight.w700, fontSize: radius * 0.8)));
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '?';
  }
}
