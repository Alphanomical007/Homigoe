import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

/// Hotel & Travel world page — booking/travel style with destination cards.
class TravelWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const TravelWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<TravelWorldPage> createState() => _TravelWorldPageState();
}

class _TravelWorldPageState extends ConsumerState<TravelWorldPage> {
  int _selectedSubIndex = 0;

  List<Service> get _currentServices {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty) return [];
    return subs[_selectedSubIndex].services;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final subs = widget.mainCategory.subCategories;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: Colors.purple[700],
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 16),
                title: Text('Hotels & Travel',
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Image.network(widget.mainCategory.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(gradient: LinearGradient(
                          colors: [Colors.purple[600]!, Colors.indigo[800]!],
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                        )),
                      )),
                  Container(decoration: BoxDecoration(gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.purple[700]!.withValues(alpha: 0.7), Colors.purple[700]!],
                    stops: const [0.0, 0.5, 1.0],
                  ))),
                  Positioned(bottom: 60, left: 16, right: 16, child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
                    ),
                    child: Row(children: [
                      const SizedBox(width: 16),
                      Icon(Icons.search, color: Colors.purple[400], size: 22),
                      const SizedBox(width: 12),
                      Text('Search hotels & travel packages...', style: TextStyle(color: Colors.grey[500], fontSize: 14)),
                    ]),
                  )),
                ]),
              ),
            ),

            // Deals banner
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(colors: [Colors.purple[600]!, Colors.deepPurple[700]!]),
                ),
                child: Row(children: [
                  Container(padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.local_offer, color: Colors.white, size: 28)),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Best Travel Deals', style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('Exclusive offers on hotels & holiday packages', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
                  ])),
                ]),
              ),
            )),

            // Category browsing
            if (subs.isNotEmpty) ...[
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text('BROWSE CATEGORIES', style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              )),

              SliverToBoxAdapter(child: SizedBox(height: 100, child: ListView.builder(
                scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: subs.length,
                itemBuilder: (context, index) {
                  final sub = subs[index];
                  final isSelected = index == _selectedSubIndex;
                  return GestureDetector(
                    onTap: () { setState(() => _selectedSubIndex = index); HomigoeHaptics.selectionChanged(); },
                    child: Container(
                      width: 90, margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(children: [
                        Container(
                          height: 56, width: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: isSelected ? Colors.purple[100] : cs.surfaceContainerHighest,
                            border: isSelected ? Border.all(color: Colors.purple[400]!, width: 2) : null,
                            image: sub.imageUrl.isNotEmpty
                                ? DecorationImage(image: NetworkImage(sub.imageUrl), fit: BoxFit.cover) : null,
                          ),
                          child: sub.imageUrl.isEmpty ? Icon(Icons.hotel, color: Colors.purple[300], size: 24) : null,
                        ),
                        const SizedBox(height: 6),
                        Text(sub.name, style: TextStyle(fontSize: 10, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.purple[700] : cs.onSurfaceVariant),
                            textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                  );
                },
              ))),
            ],

            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text('LISTINGS', style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
            )),

            // Travel listing cards (larger, more visual)
            if (_currentServices.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final service = _currentServices[index];
                  final sub = subs.isNotEmpty ? subs[_selectedSubIndex] : widget.mainCategory.subCategories.first;
                  return _buildTravelCard(theme, service, sub);
                },
                childCount: _currentServices.length,
              ))
            else
              SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.hotel_outlined, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('No listings available', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
              ]))),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  Widget _buildTravelCard(ThemeData theme, Service service, SubCategory sub) {
    final hasRating = service.rating > 0 && service.reviewCount > 0;
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceOverviewPage(
          mainCategory: widget.mainCategory, subCategory: sub, service: service)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Large image
          Stack(children: [
            Container(
              height: 160, width: double.infinity,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                image: service.imageUrl.isNotEmpty
                    ? DecorationImage(image: NetworkImage(service.imageUrl), fit: BoxFit.cover) : null,
              ),
              child: service.imageUrl.isEmpty ? Center(child: Icon(Icons.hotel, size: 48, color: Colors.grey[400])) : null,
            ),
            if (hasRating) Positioned(top: 12, right: 12, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.green[700], borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(service.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                const SizedBox(width: 2),
                const Icon(Icons.star, color: Colors.white, size: 12),
              ]),
            )),
          ]),
          Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(service.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(sub.name, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
              const SizedBox(height: 8),
              Row(children: [
                Text('₹${service.basePrice.toStringAsFixed(0)}',
                    style: theme.textTheme.titleSmall?.copyWith(color: Colors.purple[700], fontWeight: FontWeight.w800)),
                const SizedBox(width: 4),
                Text('onwards', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
                const Spacer(),
                Text(service.formattedDuration, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
              ]),
            ],
          )),
        ]),
      ),
    );
  }
}
