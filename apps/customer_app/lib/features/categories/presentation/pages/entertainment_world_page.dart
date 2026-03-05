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

/// Entertainment world — dark theme, genre filters, poster grid, age-rating badges, provider listings.
class EntertainmentWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const EntertainmentWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<EntertainmentWorldPage> createState() => _EntertainmentWorldPageState();
}

class _EntertainmentWorldPageState extends ConsumerState<EntertainmentWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  int _genreFilter = 0;
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFF1A1A2E);
  static const Color kAccent = Color(0xFFE94560);
  static const _genres = ['All', 'Action', 'Comedy', 'Music', 'Drama', 'Sports'];
  static const _genreIcons = [Icons.apps, Icons.local_fire_department, Icons.sentiment_very_satisfied, Icons.music_note, Icons.theater_comedy, Icons.sports_soccer];

  List<SubCategory> get _subs => widget.mainCategory.subCategories;

  List<Service> get _currentServices {
    if (_subs.isEmpty) return [];
    var list = List<Service>.from(_subs[_selectedSubIndex].services);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((s) => s.name.toLowerCase().contains(q) || s.description.toLowerCase().contains(q)).toList();
    }
    if (_genreFilter > 0) {
      final genre = _genres[_genreFilter].toLowerCase();
      final filtered = list.where((s) => s.name.toLowerCase().contains(genre) || s.description.toLowerCase().contains(genre)).toList();
      if (filtered.isNotEmpty) list = filtered;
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
    final services = _currentServices;
    final providersAsync = ref.watch(nearbyProvidersStreamProvider(widget.mainCategory.id));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F1A),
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
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(hintText: 'Search events, shows & more...', hintStyle: TextStyle(color: Colors.grey[500]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: Icon(Icons.clear, color: Colors.grey[400]), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: Colors.white.withValues(alpha: 0.08),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Genre filters ──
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

            // ── NOW SHOWING banner ──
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

            // ── Subcategory tabs ──
            if (_subs.isNotEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: SizedBox(height: 48,
              child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: _subs.length,
                itemBuilder: (_, i) { final sel = i == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(_subs[i].name), selected: sel,
                    onSelected: (_) { setState(() => _selectedSubIndex = i); HomigoeHaptics.selectionChanged(); },
                    selectedColor: kAccent.withValues(alpha: 0.3),
                    labelStyle: TextStyle(color: sel ? Colors.white : Colors.grey[500], fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: kAccent.withValues(alpha: 0.5)) : BorderSide(color: Colors.white.withValues(alpha: 0.1))));
                }),
            ))),

            // ── Events header ──
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('EVENTS & SHOWS', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[500], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
            ]))),

            // ── Poster-style grid ──
            if (services.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((ctx, i) => _buildPosterCard(theme, services[i], _subs[_selectedSubIndex], i), childCount: services.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.58),
                ),
              )
            else SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.movie_outlined, size: 64, color: Colors.grey[700]), const SizedBox(height: 16),
              Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No events available',
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[600])),
            ])))),

            // ── Nearby Venues / Providers ──
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 20, 16, 8), child: Row(children: [
              Container(width: 4, height: 18, decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Text('NEARBY VENUES', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[500], letterSpacing: 1.2, fontSize: 12)),
            ]))),

            providersAsync.when(
              loading: () => const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator(color: kAccent)))),
              error: (_, __) => SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24), child: Center(
                child: Text('Unable to load venues', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]))))),
              data: (providers) {
                final filtered = _filterProviders(providers);
                if (filtered.isEmpty) {
                  return SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(24), child: Center(
                    child: Text('No venues available nearby', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])))));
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

  // ── Poster card (dark theme) ──
  Widget _buildPosterCard(ThemeData theme, Service s, SubCategory sub, int index) {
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
          Expanded(flex: 5, child: Stack(children: [
            Image.network(s.imageUrl, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: kAccent.withValues(alpha: 0.15),
                  child: Center(child: Icon(Icons.movie, color: kAccent.withValues(alpha: 0.4), size: 36)))),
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
          Expanded(flex: 3, child: Padding(padding: const EdgeInsets.all(10), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(s.name, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.white),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              Text('₹${s.basePrice.toStringAsFixed(0)} onwards', style: TextStyle(color: kAccent, fontWeight: FontWeight.w700, fontSize: 12)),
              Row(children: [
                Text('VIEW DETAILS', style: TextStyle(fontWeight: FontWeight.w700, color: kAccent, fontSize: 10)),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward, size: 12, color: kAccent),
              ]),
            ],
          ))),
        ]),
      ),
    );
  }

  // ── Provider card (dark theme) ──
  Widget _buildProviderCard(ThemeData theme, ServiceProvider p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => ProviderProfileSheet.show(context, provider: p, themeColor: kAccent, categoryName: widget.mainCategory.name),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08))),
            child: Row(children: [
              _avatar(_initials(p.name), p.photoUrl, 24),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(p.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Colors.white), overflow: TextOverflow.ellipsis)),
                  if (p.isVerified) ...[const SizedBox(width: 4), Icon(Icons.verified, size: 14, color: Colors.blue[300])],
                ]),
                const SizedBox(height: 2),
                Row(children: [
                  Icon(Icons.star, size: 12, color: Colors.amber[600]), const SizedBox(width: 2),
                  Text(p.rating.toStringAsFixed(1), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[400])),
                  Text(' (${p.reviewCount})', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                  const SizedBox(width: 8),
                  Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: p.isAvailable ? Colors.green : Colors.grey)),
                  const SizedBox(width: 4),
                  Text(p.isAvailable ? 'Open' : 'Closed', style: TextStyle(fontSize: 10, color: p.isAvailable ? Colors.green[400] : Colors.grey[600], fontWeight: FontWeight.w500)),
                ]),
                if (p.services != null && p.services!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6),
                  child: Wrap(spacing: 4, runSpacing: 4, children: p.services!.take(3).map((sv) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: kAccent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                    child: Text(sv, style: TextStyle(fontSize: 10, color: kAccent, fontWeight: FontWeight.w500)),
                  )).toList()),
                ),
              ])),
              Icon(Icons.chevron_right, color: Colors.grey[600]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _avatar(String initials, String? url, double radius) {
    if (url != null && url.isNotEmpty) {
      return CircleAvatar(radius: radius, backgroundImage: NetworkImage(url),
        backgroundColor: kAccent.withValues(alpha: 0.15), onBackgroundImageError: (_, __) {});
    }
    return CircleAvatar(radius: radius, backgroundColor: kAccent.withValues(alpha: 0.15),
      child: Text(initials, style: TextStyle(color: kAccent, fontWeight: FontWeight.w700, fontSize: radius * 0.8)));
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
