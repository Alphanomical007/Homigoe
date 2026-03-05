import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../../bookings/presentation/pages/active_order_tracking_page.dart';

/// Dineout world — Zomato Dineout–style with direct table reservation.
/// No cart/checkout — tap restaurant → pick date/time/guests → reserve → tracking.
class DineoutWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  final String? initialSubCategoryId;
  const DineoutWorldPage({super.key, required this.mainCategory, this.initialSubCategoryId});
  @override
  ConsumerState<DineoutWorldPage> createState() => _DineoutWorldPageState();
}

class _DineoutWorldPageState extends ConsumerState<DineoutWorldPage> {
  int _selectedSubIndex = 0;
  String _searchQuery = '';
  String _sortBy = 'Popular';
  int _guests = 2;
  final _searchController = TextEditingController();
  bool _showSearch = false;
  bool _isReserving = false;

  static const Color kTheme = Color(0xFFE53935);
  static const Color kGold = Color(0xFFFFB300);

  // Time slots for reservation
  static const _timeSlots = ['12:00 PM', '12:30 PM', '1:00 PM', '1:30 PM', '7:00 PM', '7:30 PM', '8:00 PM', '8:30 PM', '9:00 PM'];

  @override
  void initState() {
    super.initState();
    if (widget.initialSubCategoryId != null) {
      final idx = widget.mainCategory.subCategories.indexWhere((s) => s.id == widget.initialSubCategoryId);
      if (idx >= 0) _selectedSubIndex = idx;
    }
  }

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

  void _showReservationSheet(Service restaurant) {
    DateTime selectedDate = DateTime.now();
    int selectedSlot = 4; // default 7:00 PM
    int sheetGuests = _guests;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheetState) {
        final today = DateTime.now();
        final dates = List.generate(7, (i) => today.add(Duration(days: i)));
        final dayNames = ['Today', 'Tomorrow', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Handle
                Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),

                // Restaurant header
                Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(12),
                    child: Image.network(restaurant.imageUrl, width: 60, height: 60, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(width: 60, height: 60, color: kTheme.withValues(alpha: 0.1),
                        child: const Icon(Icons.restaurant, color: kTheme)))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(restaurant.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('₹${restaurant.basePrice.toStringAsFixed(0)} for two',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ])),
                ]),
                const SizedBox(height: 20),

                // Date selector
                Text('SELECT DATE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1)),
                const SizedBox(height: 10),
                SizedBox(height: 72, child: ListView.builder(
                  scrollDirection: Axis.horizontal, itemCount: dates.length,
                  itemBuilder: (_, i) {
                    final d = dates[i];
                    final sel = d.day == selectedDate.day && d.month == selectedDate.month;
                    final label = i < 2 ? dayNames[i] : dayNames[d.weekday + 1];
                    return GestureDetector(
                      onTap: () => setSheetState(() => selectedDate = d),
                      child: Container(
                        width: 58, margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: sel ? kTheme : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: sel ? null : Border.all(color: Colors.grey[300]!),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: sel ? Colors.white : Colors.grey[600])),
                          const SizedBox(height: 4),
                          Text('${d.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: sel ? Colors.white : Colors.black87)),
                        ]),
                      ),
                    );
                  },
                )),
                const SizedBox(height: 20),

                // Time slots
                Text('SELECT TIME', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: List.generate(_timeSlots.length, (i) {
                  final sel = selectedSlot == i;
                  return GestureDetector(
                    onTap: () => setSheetState(() => selectedSlot = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: sel ? kTheme : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: sel ? null : Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(_timeSlots[i], style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : Colors.grey[700],
                      )),
                    ),
                  );
                })),
                const SizedBox(height: 20),

                // Guest counter
                Text('GUESTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1)),
                const SizedBox(height: 10),
                Row(children: [
                  GestureDetector(
                    onTap: () { if (sheetGuests > 1) setSheetState(() => sheetGuests--); },
                    child: Container(padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey[300]!)),
                      child: const Icon(Icons.remove, size: 18)),
                  ),
                  Container(margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('$sheetGuests', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
                  GestureDetector(
                    onTap: () { if (sheetGuests < 20) setSheetState(() => sheetGuests++); },
                    child: Container(padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey[300]!)),
                      child: const Icon(Icons.add, size: 18)),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: kGold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.local_offer, size: 14, color: kGold),
                      const SizedBox(width: 4),
                      Text('FLAT 50% OFF', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: kGold)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 24),

                // Reserve button
                SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
                  onPressed: _isReserving ? null : () async {
                    setState(() => _isReserving = true);
                    setSheetState(() {});
                    Navigator.pop(ctx);

                    // Simulate reservation → navigate to tracking
                    await Future.delayed(const Duration(milliseconds: 800));
                    if (!mounted) return;
                    setState(() { _isReserving = false; _guests = sheetGuests; });

                    Navigator.push(context, PageRouteBuilder(
                      pageBuilder: (_, __, ___) => ActiveOrderTrackingPage(bookingId: 'dineout_${DateTime.now().millisecondsSinceEpoch}'),
                      transitionsBuilder: (_, a, __, c) => SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
                          .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                        child: FadeTransition(opacity: a, child: c)),
                      transitionDuration: const Duration(milliseconds: 350),
                    ));

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Table reserved at ${restaurant.name} for $sheetGuests guests'),
                        backgroundColor: kTheme,
                      ));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kTheme,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _isReserving
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : Text('Reserve Table · $sheetGuests guests · ${_timeSlots[selectedSlot]}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                )),
              ]),
            ),
          ),
        );
      }),
    );
  }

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
            SliverAppBar(expandedHeight: 220, pinned: true, backgroundColor: kTheme,
              surfaceTintColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white),
              actions: [IconButton(icon: Icon(_showSearch ? Icons.close : Icons.search, color: Colors.white),
                  onPressed: () => setState(() { _showSearch = !_showSearch; if (!_showSearch) { _searchController.clear(); _searchQuery = ''; } }))],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 56),
                title: Text('Dineout', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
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
                decoration: InputDecoration(hintText: 'Search restaurants...', prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
                    filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            )),

            // ── Guest picker & offer banner ──
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFFE53935), Color(0xFFC62828)])),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                      child: Text('FLAT 50% OFF', style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.w800, fontSize: 10))),
                    const SizedBox(height: 8),
                    Text('Reserve a Table', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                    Text('Pick date, time & guests — no cart needed', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9), fontSize: 11)),
                  ])),
                  Column(children: [
                    Text('Guests', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11)),
                    const SizedBox(height: 4),
                    Row(children: [
                      GestureDetector(onTap: () { if (_guests > 1) { setState(() => _guests--); HomigoeHaptics.selectionChanged(); } },
                        child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.remove, color: Colors.white, size: 16))),
                      Container(margin: const EdgeInsets.symmetric(horizontal: 10), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Text('$_guests', style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.w800, fontSize: 16))),
                      GestureDetector(onTap: () { if (_guests < 20) { setState(() => _guests++); HomigoeHaptics.selectionChanged(); } },
                        child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.add, color: Colors.white, size: 16))),
                    ]),
                  ]),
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
                    selectedColor: Colors.red[100], labelStyle: TextStyle(color: sel ? kTheme : cs.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                    side: sel ? BorderSide(color: Colors.red[300]!) : BorderSide(color: cs.outlineVariant)));
                }),
            ))),

            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 6), child: Row(children: [
              Text('RESTAURANTS', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              const Spacer(), Text('${services.length} found', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ]))),

            if (services.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate((ctx, i) {
                final s = services[i];
                return _buildCard(theme, s, subs[_selectedSubIndex]);
              }, childCount: services.length))
            else SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.restaurant_outlined, size: 64, color: Colors.grey[300]), const SizedBox(height: 16),
              Text(_searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No restaurants available',
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
            ]))),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(ThemeData theme, Service s, subCategory) {
    final hasRating = s.rating > 0 && s.reviewCount > 0;
    final ratingColor = s.rating >= 4.0 ? Colors.green[700]! : (s.rating >= 3.0 ? Colors.orange[700]! : Colors.red[600]!);
    final discount = (s.basePrice * 0.5).toStringAsFixed(0);
    return GestureDetector(
      onTap: () { HomigoeHaptics.selectionChanged(); _showReservationSheet(s); },
      child: Container(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))]),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            Container(height: 160, width: double.infinity,
              decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest,
                image: s.imageUrl.isNotEmpty ? DecorationImage(image: NetworkImage(s.imageUrl), fit: BoxFit.cover) : null),
              child: s.imageUrl.isEmpty ? Center(child: Icon(Icons.restaurant, size: 48, color: Colors.grey[400])) : null),
            Positioned(bottom: 0, left: 0, right: 0, child: Container(height: 50,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withValues(alpha: 0.5), Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.topCenter)))),
            // Offer tag
            Positioned(bottom: 10, left: 12, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: const Color(0xFF1565C0), borderRadius: BorderRadius.circular(6)),
              child: Text('FLAT 50% OFF up to ₹$discount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
            )),
            if (s.isPopular) Positioned(top: 12, left: 12, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: kTheme, borderRadius: BorderRadius.circular(6)),
              child: const Text('POPULAR', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
            )),
          ]),
          Padding(padding: const EdgeInsets.fromLTRB(16, 14, 12, 14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 17), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(s.description, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Row(children: [
                Icon(Icons.currency_rupee, size: 13, color: Colors.grey[600]),
                Text('${s.basePrice.toStringAsFixed(0)} for two', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(width: 12),
                Icon(Icons.schedule, size: 13, color: Colors.grey[500]),
                const SizedBox(width: 2),
                Text(s.formattedDuration, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500], fontSize: 12)),
              ]),
            ])),
            const SizedBox(width: 8),
            Column(children: [
              if (hasRating) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(color: ratingColor, borderRadius: BorderRadius.circular(8)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(s.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(width: 3), const Icon(Icons.star, color: Colors.white, size: 13),
                ])),
              const SizedBox(height: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: kTheme, borderRadius: BorderRadius.circular(10)),
                child: const Text('RESERVE', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 12))),
            ]),
          ])),
        ]),
      ),
    );
  }
}
