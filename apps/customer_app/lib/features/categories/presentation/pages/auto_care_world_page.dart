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

/// Auto Care world — vehicle type selector, adjusted pricing, provider listings.
class AutoCareWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const AutoCareWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<AutoCareWorldPage> createState() => _AutoCareWorldPageState();
}

class _AutoCareWorldPageState extends ConsumerState<AutoCareWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  int _vehicleType = 0; // 0=Bike, 1=Hatchback, 2=Sedan, 3=SUV
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFF455A64);
  static const _types = ['Bike', 'Hatchback', 'Sedan', 'SUV'];
  static const _typeIcons = [Icons.two_wheeler, Icons.directions_car, Icons.directions_car_filled, Icons.airport_shuttle];
  static const _multipliers = [0.6, 1.0, 1.2, 1.5];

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
                decoration: InputDecoration(hintText: 'Search auto care services...', prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Vehicle type selector ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFF455A64), Color(0xFF263238)])),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Select Your Vehicle', style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(children: List.generate(4, (i) {
                    final sel = _vehicleType == i;
                    return Expanded(child: GestureDetector(
                      onTap: () { setState(() => _vehicleType = i); HomigoeHaptics.selectionChanged(); },
                      child: Container(margin: EdgeInsets.only(right: i < 3 ? 8 : 0), padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
                          color: sel ? Colors.white : Colors.white.withValues(alpha: 0.12),
                          border: sel ? null : Border.all(color: Colors.white.withValues(alpha: 0.2))),
                        child: Column(children: [
                          Icon(_typeIcons[i], size: 24, color: sel ? kTheme : Colors.white.withValues(alpha: 0.8)),
                          const SizedBox(height: 4),
                          Text(_types[i], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                              color: sel ? kTheme : Colors.white.withValues(alpha: 0.8))),
                        ]),
                      ),
                    ));
                  })),
                  const SizedBox(height: 8),
                  Text('Prices adjusted for ${_types[_vehicleType]}',
                      style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7))),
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
                    selectedColor: Colors.blueGrey[100], labelStyle: TextStyle(color: sel ? kTheme : cs.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: Colors.blueGrey[300]!) : BorderSide(color: cs.outlineVariant)));
                }),
            ))),

            // Services header
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('SERVICES FOR ${_types[_vehicleType].toUpperCase()}', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ]))),

            if (services.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate((ctx, i) => _buildServiceCard(theme, services[i], subs[_selectedSubIndex]),
                childCount: services.length))
            else SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey[300]), const SizedBox(height: 16),
                Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No services available',
                    style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
              ])))),

            // ── Nearby auto care ──
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 20, 16, 8), child:
              Text('NEARBY AUTO CARE', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)))),

            providersAsync.when(
              loading: () => const SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: kTheme)))),
              error: (_, __) => SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24),
                child: Center(child: Text('Unable to load auto care providers', style: TextStyle(color: Colors.grey[500]))))),
              data: (providers) {
                final filtered = _filterProviders(providers);
                if (filtered.isEmpty) {
                  return SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24),
                    child: Center(child: Text('No auto care providers available nearby', style: TextStyle(color: Colors.grey[500])))));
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
    final adjustedPrice = (s.basePrice * _multipliers[_vehicleType]).round();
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
                  child: Icon(Icons.car_repair, color: kTheme.withValues(alpha: 0.4), size: 36)))),
          Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (s.isPopular) Container(margin: const EdgeInsets.only(bottom: 4), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: kTheme.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
              child: Text('POPULAR', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: kTheme, letterSpacing: 0.5))),
            Text(s.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            if (hasRating) Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [
              Icon(Icons.star, color: Colors.amber[700], size: 14), const SizedBox(width: 3),
              Text('${s.rating.toStringAsFixed(1)} (${s.reviewCount})', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontWeight: FontWeight.w500)),
            ])),
            Row(children: [
              Text('₹$adjustedPrice', style: theme.textTheme.titleSmall?.copyWith(color: kTheme, fontWeight: FontWeight.w800)),
              if (_vehicleType != 1) Text(' (${_types[_vehicleType]})', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
              const SizedBox(width: 6),
              Text(s.formattedDuration, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500], fontSize: 11)),
            ]),
          ]))),
          Padding(padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right, color: Colors.grey[400])),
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
                child: Icon(Icons.verified, size: 15, color: Colors.blueGrey[400])),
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
