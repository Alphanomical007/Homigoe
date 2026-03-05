import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

/// Taxi & Ride world page — Uber/Ola inspired ride-hailing design.
class MobilityWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const MobilityWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<MobilityWorldPage> createState() => _MobilityWorldPageState();
}

class _MobilityWorldPageState extends ConsumerState<MobilityWorldPage> {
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
            // Dark sleek header
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: const Color(0xFF212121),
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 16),
                title: Text(widget.mainCategory.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Image.network(widget.mainCategory.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: const Color(0xFF212121))),
                  Container(decoration: const BoxDecoration(gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC212121), Color(0xFF212121)],
                    stops: [0.0, 0.6, 1.0],
                  ))),
                ]),
              ),
            ),

            // Where to? search
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
                ),
                child: Row(children: [
                  const Icon(Icons.circle, color: Colors.green, size: 10),
                  const SizedBox(width: 12),
                  Text('Where to?', style: TextStyle(color: Colors.grey[500], fontSize: 16, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.access_time, size: 14, color: cs.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text('Now', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ]),
              ),
            )),

            // Ride type subcategory cards
            if (subs.isNotEmpty) ...[
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text('CHOOSE YOUR RIDE', style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              )),
              SliverToBoxAdapter(child: SizedBox(height: 110, child: ListView.builder(
                scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: subs.length,
                itemBuilder: (context, index) {
                  final sub = subs[index];
                  final isSelected = index == _selectedSubIndex;
                  return GestureDetector(
                    onTap: () { setState(() => _selectedSubIndex = index); HomigoeHaptics.selectionChanged(); },
                    child: Container(
                      width: 100, margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: isSelected ? const Color(0xFF212121) : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        border: isSelected ? Border.all(color: Colors.white, width: 1.5) : Border.all(color: cs.outlineVariant),
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(
                          height: 40, width: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? Colors.white.withValues(alpha: 0.15) : cs.surfaceContainerHighest,
                            image: sub.imageUrl.isNotEmpty
                                ? DecorationImage(image: NetworkImage(sub.imageUrl), fit: BoxFit.cover) : null,
                          ),
                          child: sub.imageUrl.isEmpty ? Icon(Icons.local_taxi,
                              color: isSelected ? Colors.white : cs.onSurfaceVariant, size: 20) : null,
                        ),
                        const SizedBox(height: 8),
                        Text(sub.name, style: TextStyle(fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.white : cs.onSurfaceVariant),
                            textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                  );
                },
              ))),
            ],

            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('AVAILABLE OPTIONS', style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
            )),

            if (_currentServices.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate(
                (context, index) => _buildRideCard(theme, _currentServices[index], subs[_selectedSubIndex]),
                childCount: _currentServices.length,
              ))
            else
              SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.local_taxi_outlined, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('No rides available', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
              ]))),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  Widget _buildRideCard(ThemeData theme, Service service, SubCategory sub) {
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceOverviewPage(
          mainCategory: widget.mainCategory, subCategory: sub, service: service)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          // Vehicle image
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: theme.colorScheme.surfaceContainerHighest,
              image: service.imageUrl.isNotEmpty
                  ? DecorationImage(image: NetworkImage(service.imageUrl), fit: BoxFit.cover) : null,
            ),
            child: service.imageUrl.isEmpty ? Icon(Icons.local_taxi, color: Colors.grey[400], size: 28) : null,
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(service.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(service.formattedDuration, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            if (service.description.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(service.description, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ])),
          Column(children: [
            Text('₹${service.basePrice.toStringAsFixed(0)}',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            if (service.rating > 0) ...[
              const SizedBox(height: 4),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.star, color: Colors.amber[700], size: 12),
                Text(' ${service.rating.toStringAsFixed(1)}', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              ]),
            ],
          ]),
        ]),
      ),
    );
  }
}
