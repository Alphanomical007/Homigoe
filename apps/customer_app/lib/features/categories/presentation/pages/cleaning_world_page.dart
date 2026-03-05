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

/// Cleaning world — room selector, regular/deep toggle, browse services
/// from category data, find nearby cleaners from Firestore.
class CleaningWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const CleaningWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<CleaningWorldPage> createState() => _CleaningWorldPageState();
}

class _CleaningWorldPageState extends ConsumerState<CleaningWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  int _cleaningMode = 0; // 0=Regular, 1=Deep Clean
  int _rooms = 2;
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const Color kTheme = Color(0xFF0277BD);
  static const _modes = ['Regular', 'Deep Clean'];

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
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: kTheme,
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                IconButton(
                    icon: Icon(_showSearch ? Icons.close : Icons.search,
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

            if (_showSearch)
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                        hintText: 'Search cleaning services...',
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

            // ── Cleaning mode + room selector ───────────────────────
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                        colors: [Color(0xFF0277BD), Color(0xFF01579B)])),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white.withValues(alpha: 0.15)),
                        child: Row(
                            children: List.generate(2, (i) {
                          final sel = _cleaningMode == i;
                          return Expanded(
                              child: GestureDetector(
                            onTap: () {
                              setState(() => _cleaningMode = i);
                              HomigoeHaptics.selectionChanged();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: sel
                                      ? Colors.white
                                      : Colors.transparent),
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                        i == 0
                                            ? Icons.cleaning_services
                                            : Icons.auto_awesome,
                                        size: 16,
                                        color: sel
                                            ? kTheme
                                            : Colors.white
                                                .withValues(alpha: 0.8)),
                                    const SizedBox(width: 6),
                                    Text(_modes[i],
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                            color: sel
                                                ? kTheme
                                                : Colors.white.withValues(
                                                    alpha: 0.8))),
                                  ]),
                            ),
                          ));
                        })),
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text('Number of Rooms',
                                  style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12)),
                              const SizedBox(height: 4),
                              Row(children: [
                                GestureDetector(
                                    onTap: () {
                                      if (_rooms > 1) {
                                        setState(() => _rooms--);
                                        HomigoeHaptics.selectionChanged();
                                      }
                                    },
                                    child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        child: const Icon(Icons.remove,
                                            color: Colors.white, size: 16))),
                                Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 4),
                                    decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.2),
                                        borderRadius:
                                            BorderRadius.circular(8)),
                                    child: Text('$_rooms',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16))),
                                GestureDetector(
                                    onTap: () {
                                      if (_rooms < 10) {
                                        setState(() => _rooms++);
                                        HomigoeHaptics.selectionChanged();
                                      }
                                    },
                                    child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        child: const Icon(Icons.add,
                                            color: Colors.white, size: 16))),
                              ]),
                            ])),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Mode',
                                  style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.7),
                                      fontSize: 10)),
                              Text(_modes[_cleaningMode],
                                  style: theme.textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900)),
                            ]),
                      ]),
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
                              selectedColor: Colors.lightBlue[100],
                              labelStyle: TextStyle(
                                  color: sel ? kTheme : cs.onSurfaceVariant,
                                  fontWeight: sel
                                      ? FontWeight.w600
                                      : FontWeight.normal),
                              side: sel
                                  ? BorderSide(color: Colors.lightBlue[300]!)
                                  : BorderSide(color: cs.outlineVariant),
                            ),
                          );
                        })),
              )),

            // ── Services ────────────────────────────────────────────
            if (_currentServices.isNotEmpty) ...[
              SliverToBoxAdapter(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text('CLEANING SERVICES',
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

            // ── Nearby providers ────────────────────────────────────
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(children: [
                const Icon(Icons.location_on, color: kTheme, size: 18),
                const SizedBox(width: 6),
                Text('NEARBY CLEANERS',
                    style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.grey[600],
                        letterSpacing: 1.2,
                        fontSize: 12)),
              ]),
            )),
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
                        mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.person_search,
                          size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('No cleaners found nearby',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: Colors.grey[500])),
                    ]),
                  ));
                }
                return SliverList(
                    delegate: SliverChildBuilderDelegate(
                        (_, i) => _buildProviderCard(theme, providers[i]),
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
          border:
              Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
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
                    child: Icon(Icons.cleaning_services,
                        color: kTheme.withValues(alpha: 0.4), size: 36))),
          ),
          Expanded(
              child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(s.name,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis)),
                    if (_cleaningMode == 1)
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(4)),
                          child: Text('DEEP',
                              style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.blue[700]))),
                  ]),
                  const SizedBox(height: 4),
                  if (s.rating > 0)
                    Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(children: [
                          Icon(Icons.star,
                              color: Colors.amber[700], size: 14),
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
                    const SizedBox(width: 6),
                    Text(s.formattedDuration,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500], fontSize: 11)),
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
        child: Row(children: [
          _avatar(initials, p.photoUrl, 24),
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
                if (p.rating > 0)
                  Row(children: [
                    Icon(Icons.star, color: Colors.amber[700], size: 14),
                    Text(
                        ' ${p.rating.toStringAsFixed(1)} (${p.reviewCount})',
                        style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ]),
              ])),
          Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: p.isAvailable
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8)),
              child: Text(p.isAvailable ? 'Online' : 'Offline',
                  style: TextStyle(
                      color: p.isAvailable
                          ? Colors.green[700]
                          : Colors.red[600],
                      fontSize: 11,
                      fontWeight: FontWeight.w600))),
        ]),
      ),
    );
  }

  Widget _avatar(String initials, String? photoUrl, double radius) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
          radius: radius,
          backgroundImage: NetworkImage(photoUrl),
          onBackgroundImageError: (_, __) {});
    }
    return CircleAvatar(
        radius: radius,
        backgroundColor: kTheme.withValues(alpha: 0.12),
        child: Text(initials,
            style: const TextStyle(
                color: kTheme, fontWeight: FontWeight.w800, fontSize: 13)));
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
