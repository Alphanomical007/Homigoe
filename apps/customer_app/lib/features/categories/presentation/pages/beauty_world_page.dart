import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

/// Beauty & Salon world page — inspired by Urban Company / Nykaa salon booking.
/// Features a premium pink/rose theme with trending services showcase.
class BeautyWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const BeautyWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<BeautyWorldPage> createState() => _BeautyWorldPageState();
}

class _BeautyWorldPageState extends ConsumerState<BeautyWorldPage> {
  int _selectedSubIndex = 0;

  List<Service> get _currentServices {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty) return [];
    return subs[_selectedSubIndex].services;
  }

  List<Service> get _popularServices {
    final all = <Service>[];
    for (final sub in widget.mainCategory.subCategories) {
      all.addAll(sub.services.where((s) => s.isPopular || s.rating >= 4.0));
    }
    return all.take(6).toList();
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
            // Glamorous header
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: Colors.pink[600],
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 16),
                title: Text('Salon at Home',
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Image.network(widget.mainCategory.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(gradient: LinearGradient(
                          colors: [Colors.pink[400]!, Colors.pink[800]!],
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                        )),
                      )),
                  Container(decoration: BoxDecoration(gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.pink[600]!.withValues(alpha: 0.7), Colors.pink[600]!],
                    stops: const [0.0, 0.5, 1.0],
                  ))),
                  Positioned(bottom: 60, left: 16, right: 16, child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Row(children: [
                      const SizedBox(width: 16),
                      Icon(Icons.search, color: Colors.pink[400], size: 22),
                      const SizedBox(width: 12),
                      Text('Search beauty services...', style: TextStyle(color: Colors.grey[500], fontSize: 15)),
                    ]),
                  )),
                ]),
              ),
            ),

            // Trending services horizontal scroll
            if (_popularServices.isNotEmpty) ...[
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('TRENDING SERVICES', style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              )),
              SliverToBoxAdapter(child: SizedBox(height: 160, child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _popularServices.length,
                itemBuilder: (context, index) {
                  final service = _popularServices[index];
                  return GestureDetector(
                    onTap: () {
                      HomigoeHaptics.selectionChanged();
                      final sub = widget.mainCategory.subCategories.firstWhere(
                        (s) => s.services.any((svc) => svc.id == service.id),
                        orElse: () => widget.mainCategory.subCategories.first,
                      );
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceOverviewPage(
                        mainCategory: widget.mainCategory, subCategory: sub, service: service)));
                    },
                    child: Container(
                      width: 130, margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 3))]),
                      clipBehavior: Clip.antiAlias,
                      child: Column(children: [
                        Expanded(child: Image.network(service.imageUrl, fit: BoxFit.cover, width: double.infinity,
                          errorBuilder: (_, __, ___) => Container(color: Colors.pink[50],
                            child: Icon(Icons.spa, color: Colors.pink[200], size: 32)))),
                        Container(color: theme.colorScheme.surface, padding: const EdgeInsets.all(8),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(service.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('₹${service.basePrice.toStringAsFixed(0)}',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.pink[600])),
                          ])),
                      ]),
                    ),
                  );
                },
              ))),
            ],

            // Browse by category
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text('BROWSE BY CATEGORY', style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
            )),

            // Subcategory circles
            if (subs.isNotEmpty) SliverToBoxAdapter(child: SizedBox(height: 100, child: ListView.builder(
              scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: subs.length,
              itemBuilder: (context, index) {
                final sub = subs[index];
                final isSelected = index == _selectedSubIndex;
                return GestureDetector(
                  onTap: () { setState(() => _selectedSubIndex = index); HomigoeHaptics.selectionChanged(); },
                  child: Container(
                    width: 80, margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(children: [
                      Container(
                        height: 60, width: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? Colors.pink[100] : cs.surfaceContainerHighest,
                          border: isSelected ? Border.all(color: Colors.pink[400]!, width: 2) : null,
                          image: sub.imageUrl.isNotEmpty
                              ? DecorationImage(image: NetworkImage(sub.imageUrl), fit: BoxFit.cover) : null,
                        ),
                        child: sub.imageUrl.isEmpty ? Icon(Icons.spa, color: Colors.pink[300], size: 24) : null,
                      ),
                      const SizedBox(height: 6),
                      Text(sub.name, style: TextStyle(fontSize: 10, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.pink[700] : cs.onSurfaceVariant),
                          textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                );
              },
            ))),

            // Services list
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(subs.isNotEmpty ? subs[_selectedSubIndex].name.toUpperCase() : 'SERVICES',
                  style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
            )),

            if (_currentServices.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate(
                (context, index) => _buildServiceCard(theme, _currentServices[index], subs[_selectedSubIndex]),
                childCount: _currentServices.length,
              ))
            else
              SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.spa_outlined, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('No services available', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
              ]))),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  Widget _buildServiceCard(ThemeData theme, Service service, SubCategory sub) {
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
          color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            child: Image.network(service.imageUrl, width: 110, height: 110, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 110, height: 110, color: Colors.pink[50],
                child: Icon(Icons.spa, color: Colors.pink[300], size: 36))),
          ),
          Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(service.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              if (hasRating) ...[
                Row(children: [
                  Icon(Icons.star, color: Colors.amber[700], size: 14), const SizedBox(width: 4),
                  Text('${service.rating.toStringAsFixed(1)} (${service.reviewCount})',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontWeight: FontWeight.w500)),
                ]),
                const SizedBox(height: 4),
              ],
              Row(children: [
                Text('₹${service.basePrice.toStringAsFixed(0)}',
                    style: theme.textTheme.titleSmall?.copyWith(color: Colors.pink[600], fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Text('• ${service.formattedDuration}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
              ]),
            ],
          ))),
          Padding(padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
