import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

/// Movies & Leisure world page — BookMyShow-inspired dark theme with event/poster cards.
class EntertainmentWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const EntertainmentWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<EntertainmentWorldPage> createState() => _EntertainmentWorldPageState();
}

class _EntertainmentWorldPageState extends ConsumerState<EntertainmentWorldPage> {
  int _selectedSubIndex = 0;

  List<Service> get _currentServices {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty) return [];
    return subs[_selectedSubIndex].services;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subs = widget.mainCategory.subCategories;
    // Grab popular/new events across all subcategories
    final allServices = subs.expand((s) => s.services).toList();
    final featured = allServices.where((s) => s.isPopular || s.isNew).take(6).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // Dark cinematic header
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: const Color(0xFF1A1A2E),
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 16),
                title: Text(widget.mainCategory.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Image.network(widget.mainCategory.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1A1A2E))),
                  Container(decoration: const BoxDecoration(gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC1A1A2E), Color(0xFF1A1A2E)],
                    stops: [0.0, 0.5, 1.0],
                  ))),
                ]),
              ),
            ),

            // Search
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Row(children: [
                  Icon(Icons.search, color: Colors.deepPurple[200], size: 22),
                  const SizedBox(width: 12),
                  Text('Search movies, events & more...', style: TextStyle(color: Colors.grey[500], fontSize: 15)),
                ]),
              ),
            )),

            // Featured / Now Showing horizontal scroll
            if (featured.isNotEmpty) ...[
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text('NOW SHOWING', style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800, color: Colors.deepPurple[200], letterSpacing: 1.5, fontSize: 12)),
              )),
              SliverToBoxAdapter(child: SizedBox(height: 200, child: ListView.builder(
                scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: featured.length,
                itemBuilder: (context, index) {
                  final service = featured[index];
                  final sub = subs.firstWhere((s) => s.services.any((svc) => svc.id == service.id),
                      orElse: () => subs.first);
                  return _buildPosterCard(theme, service, sub);
                },
              ))),
            ],

            // Category chips
            if (subs.isNotEmpty) ...[
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('BROWSE BY CATEGORY', style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800, color: Colors.deepPurple[200], letterSpacing: 1.5, fontSize: 12)),
              )),
              SliverToBoxAdapter(child: SizedBox(height: 50, child: ListView.builder(
                scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: subs.length,
                itemBuilder: (context, index) {
                  final isSelected = index == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(subs[index].name), selected: isSelected,
                    onSelected: (_) { setState(() => _selectedSubIndex = index); HomigoeHaptics.selectionChanged(); },
                    selectedColor: Colors.deepPurple[700],
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.grey[400],
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal),
                    side: isSelected
                        ? BorderSide(color: Colors.deepPurple[300]!)
                        : BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                  ));
                },
              ))),
            ],

            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text('ALL EVENTS', style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800, color: Colors.deepPurple[200], letterSpacing: 1.5, fontSize: 12)),
            )),

            // Event list cards
            if (_currentServices.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate(
                (context, index) => _buildEventCard(theme, _currentServices[index], subs[_selectedSubIndex]),
                childCount: _currentServices.length,
              ))
            else
              SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.movie_outlined, size: 64, color: Colors.grey[700]),
                const SizedBox(height: 16),
                Text('No events available', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[600])),
              ]))),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  Widget _buildPosterCard(ThemeData theme, Service service, SubCategory sub) {
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceOverviewPage(
          mainCategory: widget.mainCategory, subCategory: sub, service: service)));
      },
      child: Container(
        width: 130, margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.deepPurple.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [
          Image.network(service.imageUrl, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: BoxDecoration(gradient: LinearGradient(
                colors: [Colors.deepPurple[800]!, Colors.purple[900]!], begin: Alignment.topLeft, end: Alignment.bottomRight)),
              child: Center(child: Icon(Icons.movie, color: Colors.white.withValues(alpha: 0.3), size: 36)),
            )),
          Container(decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black87], stops: [0.5, 1.0],
          ))),
          Positioned(bottom: 8, left: 8, right: 8, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(service.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('₹${service.basePrice.toStringAsFixed(0)}',
                  style: TextStyle(color: Colors.deepPurple[200], fontWeight: FontWeight.w800, fontSize: 11)),
            ],
          )),
          if (service.isNew) Positioned(top: 8, left: 8, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: Colors.red[600], borderRadius: BorderRadius.circular(4)),
            child: const Text('NEW', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
          )),
        ]),
      ),
    );
  }

  Widget _buildEventCard(ThemeData theme, Service service, SubCategory sub) {
    final hasRating = service.rating > 0 && service.reviewCount > 0;
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceOverviewPage(
          mainCategory: widget.mainCategory, subCategory: sub, service: service)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            child: Image.network(service.imageUrl, width: 100, height: 100, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 100, height: 100,
                  color: Colors.deepPurple[900], child: Icon(Icons.movie, color: Colors.deepPurple[400], size: 32))),
          ),
          Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(service.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              if (hasRating) Row(children: [
                Icon(Icons.star, color: Colors.amber[600], size: 14), const SizedBox(width: 4),
                Text('${service.rating.toStringAsFixed(1)} (${service.reviewCount})',
                    style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                Text('₹${service.basePrice.toStringAsFixed(0)}',
                    style: TextStyle(color: Colors.deepPurple[200], fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(width: 8),
                Text(service.formattedDuration, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
              ]),
            ],
          ))),
          Padding(padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right, color: Colors.grey[600])),
        ]),
      ),
    );
  }
}
