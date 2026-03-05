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

/// Moving world — home size selector, insurance, cost estimator, checklist, provider listings.
class MovingWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const MovingWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<MovingWorldPage> createState() => _MovingWorldPageState();
}

class _MovingWorldPageState extends ConsumerState<MovingWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  int _homeSize = 0;
  bool _includeInsurance = false;
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFF283593);
  static const _sizes = ['1 BHK', '2 BHK', '3 BHK', 'Villa'];
  static const _baseCosts = [3999, 6999, 9999, 14999];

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
    final services = _currentServices;
    final est = _baseCosts[_homeSize] + (_includeInsurance ? 999 : 0);
    final providersAsync = ref.watch(nearbyProvidersStreamProvider(widget.mainCategory.id));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── App Bar ──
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

            // ── Search ──
            if (_showSearch) SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(controller: _searchController, autofocus: true, onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(hintText: 'Search moving services...', prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Moving Estimator ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFF283593), Color(0xFF1A237E)])),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.local_shipping, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text('Moving Estimator', style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: List.generate(4, (i) {
                    final sel = _homeSize == i;
                    return Expanded(child: GestureDetector(
                      onTap: () { setState(() => _homeSize = i); HomigoeHaptics.selectionChanged(); },
                      child: Container(margin: EdgeInsets.only(right: i < 3 ? 8 : 0), padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),
                          color: sel ? Colors.white : Colors.white.withValues(alpha: 0.15)),
                        child: Column(children: [
                          Icon(i == 3 ? Icons.villa : Icons.apartment, size: 18, color: sel ? kTheme : Colors.white.withValues(alpha: 0.8)),
                          const SizedBox(height: 2),
                          Text(_sizes[i], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: sel ? kTheme : Colors.white.withValues(alpha: 0.8))),
                        ]),
                      ),
                    ));
                  })),
                  const SizedBox(height: 12),
                  Row(children: [
                    GestureDetector(
                      onTap: () { setState(() => _includeInsurance = !_includeInsurance); HomigoeHaptics.selectionChanged(); },
                      child: Row(children: [
                        Container(width: 20, height: 20, decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.white, width: 2),
                            color: _includeInsurance ? Colors.white : Colors.transparent),
                          child: _includeInsurance ? Icon(Icons.check, size: 14, color: kTheme) : null),
                        const SizedBox(width: 8),
                        Text('Insurance (+₹999)', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12, fontWeight: FontWeight.w500)),
                      ]),
                    ),
                    const Spacer(),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('Est. Cost', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10)),
                      Text('₹$est+', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                    ]),
                  ]),
                ]),
              ),
            )),

            // ── Checklist ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(children: [
                _checkItem(Icons.inventory_2, 'Packing', cs),
                const SizedBox(width: 8),
                _checkItem(Icons.local_shipping, 'Transport', cs),
                const SizedBox(width: 8),
                _checkItem(Icons.unarchive, 'Unpacking', cs),
              ]),
            )),

            // ── Subcategory tabs ──
            if (_subs.isNotEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: SizedBox(height: 48,
              child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: _subs.length,
                itemBuilder: (_, i) { final sel = i == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(_subs[i].name), selected: sel,
                    onSelected: (_) { setState(() => _selectedSubIndex = i); HomigoeHaptics.selectionChanged(); },
                    selectedColor: Colors.indigo[100], labelStyle: TextStyle(color: sel ? kTheme : cs.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: Colors.indigo[300]!) : BorderSide(color: cs.outlineVariant)));
                }),
            ))),

            // ── Services header ──
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('SERVICES', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ]))),

            // ── Service cards ──
            if (services.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate((ctx, i) => _buildServiceCard(theme, services[i], _subs[_selectedSubIndex]), childCount: services.length))
            else SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.local_shipping_outlined, size: 64, color: Colors.grey[300]), const SizedBox(height: 16),
              Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No services available',
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
            ])))),

            // ── Nearby Movers ──
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 20, 16, 8), child: Row(children: [
              Container(width: 4, height: 18, decoration: BoxDecoration(color: kTheme, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Text('NEARBY MOVERS', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
            ]))),

            providersAsync.when(
              loading: () => const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator(color: kTheme)))),
              error: (_, __) => SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24), child: Center(
                child: Text('Unable to load movers', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500]))))),
              data: (providers) {
                final filtered = _filterProviders(providers);
                if (filtered.isEmpty) {
                  return SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24), child: Center(
                    child: Text('No movers available nearby', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])))));
                }
                return SliverList(delegate: SliverChildBuilderDelegate(
                  (_, i) => _buildProviderCard(theme, filtered[i]), childCount: filtered.length));
              },
            ),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 24)),
          ],
        ),
      ),
    );
  }

  Widget _checkItem(IconData icon, String label, ColorScheme cs) {
    return Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: cs.surfaceContainerHighest.withValues(alpha: 0.3)),
      child: Column(children: [
        Icon(icon, size: 20, color: kTheme), const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurface)),
        Text('Included', style: TextStyle(fontSize: 9, color: Colors.green[600], fontWeight: FontWeight.w500)),
      ]),
    ));
  }

  Widget _buildServiceCard(ThemeData theme, Service s, SubCategory sub) {
    final hasRating = s.rating > 0 && s.reviewCount > 0;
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
                  child: Icon(Icons.local_shipping, color: kTheme.withValues(alpha: 0.4), size: 36)))),
          Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            if (hasRating) Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [
              Icon(Icons.star, color: Colors.amber[700], size: 14), const SizedBox(width: 3),
              Text('${s.rating.toStringAsFixed(1)} (${s.reviewCount})', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontWeight: FontWeight.w500)),
            ])),
            Row(children: [
              Text('₹${s.basePrice.toStringAsFixed(0)}', style: theme.textTheme.titleSmall?.copyWith(color: kTheme, fontWeight: FontWeight.w800)),
              const SizedBox(width: 6),
              Text(s.formattedDuration, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500], fontSize: 11)),
            ]),
            if (_includeInsurance) Padding(padding: const EdgeInsets.only(top: 4), child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.green[200]!)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.shield, size: 10, color: Colors.green[700]), const SizedBox(width: 3),
                Text('Insured', style: TextStyle(fontSize: 9, color: Colors.green[700], fontWeight: FontWeight.w600)),
              ]))),
          ]))),
          Padding(padding: const EdgeInsets.only(right: 12), child: Icon(Icons.chevron_right, color: Colors.grey[400])),
        ]),
      ),
    );
  }

  Widget _buildProviderCard(ThemeData theme, ServiceProvider p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => ProviderProfileSheet.show(context, provider: p, themeColor: kTheme, categoryName: widget.mainCategory.name),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.dividerColor.withValues(alpha: 0.12))),
            child: Row(children: [
              _avatar(_initials(p.name), p.photoUrl, 24),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(p.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                  if (p.isVerified) ...[const SizedBox(width: 4), Icon(Icons.verified, size: 14, color: Colors.indigo[400])],
                ]),
                const SizedBox(height: 2),
                Row(children: [
                  Icon(Icons.star, size: 12, color: Colors.amber[700]), const SizedBox(width: 2),
                  Text(p.rating.toStringAsFixed(1), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[700])),
                  Text(' (${p.reviewCount})', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                  const SizedBox(width: 8),
                  Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: p.isAvailable ? Colors.green : Colors.grey)),
                  const SizedBox(width: 4),
                  Text(p.isAvailable ? 'Online' : 'Offline', style: TextStyle(fontSize: 10, color: p.isAvailable ? Colors.green[700] : Colors.grey[500], fontWeight: FontWeight.w500)),
                ]),
                if (p.services != null && p.services!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6),
                  child: Wrap(spacing: 4, runSpacing: 4, children: p.services!.take(3).map((sv) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: kTheme.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                    child: Text(sv, style: TextStyle(fontSize: 10, color: kTheme, fontWeight: FontWeight.w500)),
                  )).toList()),
                ),
              ])),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _avatar(String initials, String? url, double radius) {
    if (url != null && url.isNotEmpty) {
      return CircleAvatar(radius: radius, backgroundImage: NetworkImage(url),
        backgroundColor: kTheme.withValues(alpha: 0.1), onBackgroundImageError: (_, __) {});
    }
    return CircleAvatar(radius: radius, backgroundColor: kTheme.withValues(alpha: 0.1),
      child: Text(initials, style: TextStyle(color: kTheme, fontWeight: FontWeight.w700, fontSize: radius * 0.8)));
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
