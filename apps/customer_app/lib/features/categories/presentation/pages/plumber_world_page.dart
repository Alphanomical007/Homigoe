import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../../search/domain/models/service_provider.dart';
import '../../application/nearby_providers_provider.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';
import '../widgets/provider_profile_sheet.dart';
import 'service_overview_page.dart';

/// Plumber world — browse services from category data, SOS emergency,
/// find nearby plumbers from Firestore, view profiles & book.
class PlumberWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const PlumberWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<PlumberWorldPage> createState() => _PlumberWorldPageState();
}

class _PlumberWorldPageState extends ConsumerState<PlumberWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFF00796B);

  List<SubCategory> get _subs => widget.mainCategory.subCategories;

  List<Service> get _currentServices {
    if (_subs.isEmpty) return [];
    return List<Service>.from(_subs[_selectedSubIndex].services);
  }

  List<ServiceProvider> _filterProviders(List<ServiceProvider> raw) {
    if (_searchQuery.isEmpty) return raw;
    final q = _searchQuery.toLowerCase();
    return raw
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            (p.services ?? []).any((s) => s.toLowerCase().contains(q)) ||
            (p.description ?? '').toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showEmergencySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).padding.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.red[50], shape: BoxShape.circle),
              child: Icon(Icons.plumbing, size: 48, color: Colors.red[700])),
          const SizedBox(height: 16),
          Text('Emergency Plumbing',
              style: Theme.of(ctx)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Choose the type of emergency',
              style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 20),
          ...[
            ('Burst Pipe', Icons.water_damage, Colors.red[700]!),
            ('Severe Leak', Icons.water_drop, Colors.orange[700]!),
            ('Blocked Drain', Icons.warning_amber, Colors.amber[700]!),
            ('Overflowing Toilet', Icons.bathroom, Colors.teal[700]!),
          ].map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: e.$3.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12)),
                      child: Icon(e.$2, color: e.$3)),
                  title:
                      Text(e.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Technician arrives in ~30 min',
                      style:
                          TextStyle(color: Colors.grey[500], fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  tileColor: Colors.grey[100],
                  onTap: () {
                    Navigator.pop(ctx);
                    HomigoeHaptics.selectionChanged();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            '${e.$1} request submitted! A plumber will contact you shortly.'),
                        duration: const Duration(seconds: 3)));
                  },
                ),
              )),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final providersAsync =
        ref.watch(nearbyProvidersStreamProvider(widget.mainCategory.id));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cs.surface,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showEmergencySheet,
          backgroundColor: Colors.red[700],
          foregroundColor: Colors.white,
          icon: const Icon(Icons.sos),
          label: const Text('SOS',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── App bar ─────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: kTheme,
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                IconButton(
                    icon: Icon(
                        _showSearch ? Icons.close : Icons.search,
                        color: Colors.white),
                    onPressed: () => setState(() {
                          _showSearch = !_showSearch;
                          if (!_showSearch) {
                            _searchController.clear();
                            _searchQuery = '';
                          }
                        }))
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsets.only(left: 56, bottom: 16, right: 56),
                title: Text(widget.mainCategory.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Image.network(widget.mainCategory.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: kTheme)),
                  Container(
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                        Colors.transparent,
                        kTheme.withValues(alpha: 0.8),
                        kTheme,
                      ]))),
                ]),
              ),
            ),

            // ── Search ──────────────────────────────────────────────
            if (_showSearch)
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                        hintText: 'Search plumbers or services...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                })
                            : null,
                        filled: true,
                        fillColor: cs.surfaceContainerHighest
                            .withValues(alpha: 0.4),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none))),
              )),

            // ── Quick response banner ───────────────────────────────
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                        colors: [Color(0xFF00796B), Color(0xFF004D40)])),
                child: Row(children: [
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle),
                        child: const Icon(Icons.timer,
                            color: Colors.white, size: 24)),
                    const SizedBox(height: 4),
                    const Text('30 min',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12)),
                  ]),
                  const SizedBox(width: 16),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick Response',
                          style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                          'Average arrival time 30 min • Available 24/7',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9))),
                    ],
                  )),
                ]),
              ),
            )),

            // ── Sub-category tabs ───────────────────────────────────
            if (_subs.isNotEmpty)
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: SizedBox(
                    height: 48,
                    child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _subs.length,
                        itemBuilder: (_, i) {
                          final sel = i == _selectedSubIndex;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(_subs[i].name),
                              selected: sel,
                              onSelected: (_) {
                                setState(() => _selectedSubIndex = i);
                                HomigoeHaptics.selectionChanged();
                              },
                              selectedColor: Colors.teal[100],
                              labelStyle: TextStyle(
                                  color: sel ? kTheme : cs.onSurfaceVariant,
                                  fontWeight: sel
                                      ? FontWeight.w600
                                      : FontWeight.normal),
                              side: sel
                                  ? BorderSide(color: Colors.teal[300]!)
                                  : BorderSide(color: cs.outlineVariant),
                            ),
                          );
                        })),
              )),

            // ── Services from selected sub-category ────────────────
            if (_currentServices.isNotEmpty) ...[
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text('AVAILABLE SERVICES',
                    style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.grey[600],
                        letterSpacing: 1.2,
                        fontSize: 12)),
              )),
              SliverList(
                  delegate: SliverChildBuilderDelegate((_, i) {
                final s = _currentServices[i];
                return _buildServiceCard(theme, s);
              }, childCount: _currentServices.length)),
            ],

            // ── Nearby providers header ─────────────────────────────
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(children: [
                const Icon(Icons.location_on, color: kTheme, size: 18),
                const SizedBox(width: 6),
                Text('NEARBY PLUMBERS',
                    style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.grey[600],
                        letterSpacing: 1.2,
                        fontSize: 12)),
              ]),
            )),

            // ── Provider list (real-time from Firestore) ────────────
            providersAsync.when(
              loading: () => const SliverToBoxAdapter(
                  child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()))),
              error: (e, _) => SliverToBoxAdapter(
                  child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Center(
                          child: Text('Could not load providers',
                              style: TextStyle(color: Colors.grey[500]))))),
              data: (raw) {
                final providers = _filterProviders(raw);
                if (providers.isEmpty) {
                  return SliverToBoxAdapter(
                      child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person_search,
                              size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text('No plumbers found nearby',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: Colors.grey[500])),
                        ]),
                  ));
                }
                return SliverList(
                    delegate: SliverChildBuilderDelegate(
                        (_, i) =>
                            _buildProviderCard(theme, providers[i]),
                        childCount: providers.length));
              },
            ),

            SliverPadding(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 80)),
          ],
        ),
      ),
    );
  }

  // ── Service card (navigates to ServiceOverviewPage) ──────────────────
  Widget _buildServiceCard(ThemeData theme, Service s) {
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => ServiceOverviewPage(
                  mainCategory: widget.mainCategory,
                  subCategory: _subs[_selectedSubIndex],
                  service: s),
              transitionsBuilder: (_, a, __, c) => SlideTransition(
                  position: Tween<Offset>(
                          begin: const Offset(0, 0.15), end: Offset.zero)
                      .animate(CurvedAnimation(
                          parent: a, curve: Curves.easeOutCubic)),
                  child: FadeTransition(opacity: a, child: c)),
              transitionDuration: const Duration(milliseconds: 350),
            ));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16)),
            child: Image.network(s.imageUrl,
                width: 110,
                height: 110,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                    width: 110,
                    height: 110,
                    color: kTheme.withValues(alpha: 0.08),
                    child: Icon(Icons.plumbing,
                        color: kTheme.withValues(alpha: 0.4), size: 36))),
          ),
          Expanded(
              child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              if (s.rating > 0)
                Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(children: [
                      Icon(Icons.star, color: Colors.amber[700], size: 14),
                      const SizedBox(width: 3),
                      Text(
                          '${s.rating.toStringAsFixed(1)} (${s.reviewCount})',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500)),
                    ])),
              Row(children: [
                if (s.basePrice > 0)
                  Text('₹${s.basePrice.toStringAsFixed(0)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                          color: kTheme, fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.teal[50],
                        borderRadius: BorderRadius.circular(4)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.timer, size: 10, color: Colors.teal[700]),
                      const SizedBox(width: 2),
                      Text(s.formattedDuration,
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.teal[700],
                              fontWeight: FontWeight.w600)),
                    ])),
              ]),
            ]),
          )),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right, color: Colors.grey[400]),
          ),
        ]),
      ),
    );
  }

  // ── Provider card ────────────────────────────────────────────────────
  Widget _buildProviderCard(ThemeData theme, ServiceProvider p) {
    final initials = _initials(p.name);
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        ProviderProfileSheet.show(context,
            provider: p,
            themeColor: kTheme,
            categoryName: widget.mainCategory.name);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: p.isAvailable
                  ? theme.dividerColor.withValues(alpha: 0.15)
                  : Colors.red.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _avatar(initials, p.photoUrl, 26),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Flexible(
                        child: Text(p.name,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis)),
                    if (p.isVerified) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.verified, color: Colors.blue[600], size: 16)
                    ],
                  ]),
                  const SizedBox(height: 2),
                  Row(children: [
                    if (p.rating > 0) ...[
                      Icon(Icons.star, color: Colors.amber[700], size: 14),
                      Text(
                          ' ${p.rating.toStringAsFixed(1)} (${p.reviewCount})',
                          style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                              fontWeight: FontWeight.w500)),
                    ] else
                      Text('New',
                          style: TextStyle(
                              color: Colors.grey[500], fontSize: 12)),
                  ]),
                ])),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: p.isAvailable
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(p.isAvailable ? 'Online' : 'Offline',
                  style: TextStyle(
                      color:
                          p.isAvailable ? Colors.green[700] : Colors.red[600],
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
          if (p.services != null && p.services!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
                spacing: 6,
                runSpacing: 4,
                children: p.services!
                    .take(4)
                    .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: kTheme.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12)),
                        child: Text(s,
                            style: TextStyle(
                                color: kTheme.withValues(alpha: 0.8),
                                fontSize: 11,
                                fontWeight: FontWeight.w500))))
                    .toList()),
          ],
          const SizedBox(height: 10),
          Row(children: [
            if (p.description != null && p.description!.isNotEmpty)
              Expanded(
                  child: Text(p.description!,
                      style:
                          TextStyle(color: Colors.grey[500], fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis)),
            const Spacer(),
            Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: kTheme, borderRadius: BorderRadius.circular(8)),
                child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View Profile',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios,
                          color: Colors.white, size: 10),
                    ])),
          ]),
        ]),
      ),
    );
  }

  Widget _avatar(String initials, String? photoUrl, double radius) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(photoUrl),
        onBackgroundImageError: (_, __) {},
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: kTheme.withValues(alpha: 0.12),
      child: Text(initials,
          style: const TextStyle(
              color: kTheme, fontWeight: FontWeight.w800, fontSize: 14)),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }
}
