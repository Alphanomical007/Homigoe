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

/// Medicine world — grid layout, prescription upload, quick actions, nearby pharmacies.
class MedicineWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const MedicineWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<MedicineWorldPage> createState() => _MedicineWorldPageState();
}

class _MedicineWorldPageState extends ConsumerState<MedicineWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  static const Color kTheme = Color(0xFF2E7D32);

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
              automaticallyImplyLeading: false,
              leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), tooltip: '', onPressed: () => Navigator.pop(context)),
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

            // ── Search bar (always visible) ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(controller: _searchController, onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(hintText: 'Search medicines & health products...', prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear),
                        onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Quick actions ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(children: [
                _quickAction(Icons.upload_file, 'Upload\nPrescription', Colors.red[50]!, Colors.red[700]!,
                    () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prescription upload coming soon!')))),
                const SizedBox(width: 8),
                _quickAction(Icons.replay, 'Reorder\nMedicines', Colors.blue[50]!, Colors.blue[700]!,
                    () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Check your order history to reorder')))),
                const SizedBox(width: 8),
                _quickAction(Icons.local_offer, 'Health\nOffers', Colors.orange[50]!, Colors.orange[700]!,
                    () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Special offers on health products!')))),
              ]),
            )),

            // ── Delivery info banner ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)])),
                child: Row(children: [
                  const Icon(Icons.delivery_dining, color: Colors.white, size: 22),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Free Delivery', style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text('On orders above ₹499 • Delivery in 2-4 hours', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9), fontSize: 11)),
                  ])),
                ]),
              ),
            )),

            // ── Subcategory tabs ──
            if (_subs.isNotEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: SizedBox(height: 48,
              child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: _subs.length,
                itemBuilder: (_, i) { final sel = i == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(_subs[i].name), selected: sel,
                    onSelected: (_) { setState(() => _selectedSubIndex = i); HomigoeHaptics.selectionChanged(); },
                    selectedColor: Colors.green[100], labelStyle: TextStyle(color: sel ? kTheme : cs.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: Colors.green[300]!) : BorderSide(color: cs.outlineVariant)));
                }),
            ))),

            // ── Products header ──
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('PRODUCTS', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ]))),

            // ── Grid layout ──
            if (services.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((ctx, i) => _buildGridCard(theme, services[i], _subs[_selectedSubIndex]), childCount: services.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.72),
                ),
              )
            else SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.medication_outlined, size: 64, color: Colors.grey[300]), const SizedBox(height: 16),
              Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No products available',
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
            ])))),

            // ── Nearby Pharmacies ──
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 20, 16, 8), child: Row(children: [
              Container(width: 4, height: 18, decoration: BoxDecoration(color: kTheme, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Text('NEARBY PHARMACIES', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
            ]))),

            providersAsync.when(
              loading: () => const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator(color: kTheme)))),
              error: (_, __) => SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24), child: Center(
                child: Text('Unable to load pharmacies', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500]))))),
              data: (providers) {
                final filtered = _filterProviders(providers);
                if (filtered.isEmpty) {
                  return SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24), child: Center(
                    child: Text('No pharmacies available nearby', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500])))));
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

  // ── Quick action button ──
  Widget _quickAction(IconData icon, String label, Color bg, Color fg, VoidCallback onTap) {
    return Expanded(child: GestureDetector(
      onTap: () { onTap(); HomigoeHaptics.selectionChanged(); },
      child: Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: bg),
        child: Column(children: [
          Icon(icon, size: 24, color: fg), const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg, height: 1.2)),
        ]),
      ),
    ));
  }

  // ── Grid card (medicine-style) ──
  Widget _buildGridCard(ThemeData theme, Service s, SubCategory sub) {
    return GestureDetector(
      onTap: () { HomigoeHaptics.selectionChanged();
        Navigator.push(context, PageRouteBuilder(
          pageBuilder: (_, __, ___) => ServiceOverviewPage(mainCategory: widget.mainCategory, subCategory: sub, service: s),
          transitionsBuilder: (_, a, __, c) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: FadeTransition(opacity: a, child: c)),
          transitionDuration: const Duration(milliseconds: 350))); },
      child: Container(
        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Stack(children: [
              Image.network(s.imageUrl, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: kTheme.withValues(alpha: 0.08),
                    child: Center(child: Icon(Icons.medication, color: kTheme.withValues(alpha: 0.3), size: 32)))),
              if (s.isPopular) Positioned(top: 6, left: 6, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.green[700], borderRadius: BorderRadius.circular(4)),
                child: const Text('POPULAR', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
              )),
            ]),
          )),
          Expanded(flex: 3, child: Padding(padding: const EdgeInsets.all(10), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(s.name, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 12),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              if (s.rating > 0) Row(children: [
                Icon(Icons.star, size: 12, color: Colors.amber[700]), const SizedBox(width: 2),
                Text(s.rating.toStringAsFixed(1), style: TextStyle(fontSize: 10, color: Colors.grey[600], fontWeight: FontWeight.w500)),
              ]),
              Row(children: [
                Text('₹${s.basePrice.toStringAsFixed(0)}', style: TextStyle(color: kTheme, fontWeight: FontWeight.w800, fontSize: 14)),
                const Spacer(),
                Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
              ]),
            ],
          ))),
        ]),
      ),
    );
  }

  // ── Provider card ──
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
                  if (p.isVerified) ...[const SizedBox(width: 4), Icon(Icons.verified, size: 14, color: Colors.green[700])],
                ]),
                const SizedBox(height: 2),
                Row(children: [
                  Icon(Icons.star, size: 12, color: Colors.amber[700]), const SizedBox(width: 2),
                  Text(p.rating.toStringAsFixed(1), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[700])),
                  Text(' (${p.reviewCount})', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                  const SizedBox(width: 8),
                  Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: p.isAvailable ? Colors.green : Colors.grey)),
                  const SizedBox(width: 4),
                  Text(p.isAvailable ? 'Open' : 'Closed', style: TextStyle(fontSize: 10, color: p.isAvailable ? Colors.green[700] : Colors.grey[500], fontWeight: FontWeight.w500)),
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
