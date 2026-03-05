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

/// Electrician world — browse services from category data, find nearby
/// electricians from Firestore, view profiles & book.
class ElectricianWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const ElectricianWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<ElectricianWorldPage> createState() =>
      _ElectricianWorldPageState();
}

class _ElectricianWorldPageState extends ConsumerState<ElectricianWorldPage> {
  int _selectedSubIndex = 0;
  bool _isEmergency = false;
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  static const Color kTheme = Color(0xFFEF6C00);

  // ── Derived from MainCategory model ──────────────────────────────────
  List<SubCategory> get _subs => widget.mainCategory.subCategories;

  List<Service> get _services {
    if (_subs.isEmpty) return [];
    final all = <Service>[];
    for (final sub in _subs) {
      all.addAll(sub.services);
    }
    return all;
  }

  List<Service> get _currentServices {
    if (_subs.isEmpty) return [];
    return List<Service>.from(_subs[_selectedSubIndex].services);
  }

  List<ServiceProvider> _filterProviders(List<ServiceProvider> raw) {
    var list = List<ServiceProvider>.from(raw);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              (p.services ?? []).any((s) => s.toLowerCase().contains(q)) ||
              (p.description ?? '').toLowerCase().contains(q))
          .toList();
    }
    if (_isEmergency) {
      list = list.where((p) => p.isAvailable).toList();
    }
    return list;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── App bar ─────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: kTheme,
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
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
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                      hintText: 'Search providers or services...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              })
                          : null,
                      filled: true,
                      fillColor:
                          cs.surfaceContainerHighest.withValues(alpha: 0.4),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none))),
            )),

            // ── Emergency toggle ────────────────────────────────────
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                        colors: _isEmergency
                            ? [Colors.red[700]!, Colors.red[900]!]
                            : [
                                const Color(0xFFEF6C00),
                                const Color(0xFFE65100)
                              ]),
                  ),
                  child: Row(children: [
                    Icon(
                        _isEmergency
                            ? Icons.warning_amber
                            : Icons.verified_user,
                        color: Colors.white,
                        size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            _isEmergency
                                ? 'Emergency Mode ON'
                                : 'Licensed & Certified',
                            style: theme.textTheme.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                        Text(
                            _isEmergency
                                ? 'Showing available nearby'
                                : 'Background verified electricians',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9))),
                      ],
                    )),
                    Switch(
                        value: _isEmergency,
                        onChanged: (v) {
                          setState(() => _isEmergency = v);
                          HomigoeHaptics.selectionChanged();
                        },
                        activeThumbColor: Colors.white,
                        activeTrackColor: Colors.red[300],
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor:
                            Colors.white.withValues(alpha: 0.3)),
                  ])),
            )),

            // ── Sub-category tabs ───────────────────────────────────
            if (_subs.isNotEmpty)
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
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
                              selectedColor: kTheme.withValues(alpha: 0.15),
                              labelStyle: TextStyle(
                                  color: sel ? kTheme : cs.onSurfaceVariant,
                                  fontWeight:
                                      sel ? FontWeight.w700 : FontWeight.normal),
                              side: sel
                                  ? const BorderSide(color: kTheme)
                                  : BorderSide(color: cs.outlineVariant),
                            ),
                          );
                        })),
              )),

            // ── Services from selected sub-category ────────────────
            if (_currentServices.isNotEmpty) ...[
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('SERVICES',
                    style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.grey[600],
                        letterSpacing: 1.2,
                        fontSize: 12)),
              )),
              SliverToBoxAdapter(
                  child: SizedBox(
                height: 110,
                child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _currentServices.length,
                    itemBuilder: (_, i) {
                      final svc = _currentServices[i];
                      return GestureDetector(
                        onTap: () {
                          HomigoeHaptics.selectionChanged();
                          Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) =>
                                    ServiceOverviewPage(
                                        mainCategory: widget.mainCategory,
                                        subCategory:
                                            _subs[_selectedSubIndex],
                                        service: svc),
                                transitionsBuilder: (_, a, __, c) =>
                                    SlideTransition(
                                        position: Tween<Offset>(
                                                begin: const Offset(0, 0.15),
                                                end: Offset.zero)
                                            .animate(CurvedAnimation(
                                                parent: a,
                                                curve:
                                                    Curves.easeOutCubic)),
                                        child: FadeTransition(
                                            opacity: a, child: c)),
                                transitionDuration:
                                    const Duration(milliseconds: 350),
                              ));
                        },
                        child: Container(
                          width: 110,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: kTheme.withValues(alpha: 0.15)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (svc.imageUrl.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(svc.imageUrl,
                                      width: 40,
                                      height: 40,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Icon(
                                          Icons.electrical_services,
                                          color: kTheme,
                                          size: 28)),
                                )
                              else
                                Icon(Icons.electrical_services,
                                    color: kTheme, size: 28),
                              const SizedBox(height: 6),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(svc.name,
                                    style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                              ),
                              if (svc.basePrice > 0)
                                Text('₹${svc.basePrice.toStringAsFixed(0)}',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: kTheme,
                                        fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      );
                    }),
              )),
            ],

            // ── Nearby providers header ─────────────────────────────
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(children: [
                const Icon(Icons.location_on, color: kTheme, size: 18),
                const SizedBox(width: 6),
                Text('NEARBY ELECTRICIANS',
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
                          Text('No electricians found nearby',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: Colors.grey[500])),
                          Text(
                              'Try changing your search or disable emergency mode',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[400]),
                              textAlign: TextAlign.center),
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
                    bottom: MediaQuery.of(context).padding.bottom + 24)),
          ],
        ),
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
                      Text(' ${p.rating.toStringAsFixed(1)} (${p.reviewCount})',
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: p.isAvailable
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(p.isAvailable ? 'Online' : 'Offline',
                  style: TextStyle(
                      color: p.isAvailable ? Colors.green[700] : Colors.red[600],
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
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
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
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }
}
