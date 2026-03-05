import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

/// Auto Care world page — professional car servicing & detailing.
class AutoCareWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const AutoCareWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<AutoCareWorldPage> createState() => _AutoCareWorldPageState();
}

class _AutoCareWorldPageState extends ConsumerState<AutoCareWorldPage> {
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
              expandedHeight: 200,
              pinned: true,
              backgroundColor: Colors.blueGrey[800],
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 16),
                title: Text(widget.mainCategory.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Image.network(widget.mainCategory.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: Colors.blueGrey[800])),
                  Container(decoration: BoxDecoration(gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.blueGrey[800]!.withValues(alpha: 0.8), Colors.blueGrey[800]!],
                    stops: const [0.0, 0.6, 1.0],
                  ))),
                ]),
              ),
            ),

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
                  Icon(Icons.search, color: cs.primary, size: 22),
                  const SizedBox(width: 12),
                  Text('Search auto care services...', style: TextStyle(color: Colors.grey[500], fontSize: 15)),
                ]),
              ),
            )),

            // Service benefits
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(colors: [Colors.blueGrey[700]!, Colors.blueGrey[900]!]),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Car Care Experts', style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    _buildFeature(Icons.build_circle, 'Expert\nMechanics'),
                    _buildFeature(Icons.auto_awesome, 'Premium\nProducts'),
                    _buildFeature(Icons.home, 'Doorstep\nService'),
                    _buildFeature(Icons.workspace_premium, 'Warranty\nIncluded'),
                  ]),
                ]),
              ),
            )),

            if (subs.isNotEmpty) SliverToBoxAdapter(child: SizedBox(height: 50, child: ListView.builder(
              scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: subs.length,
              itemBuilder: (context, index) {
                final isSelected = index == _selectedSubIndex;
                return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                  label: Text(subs[index].name), selected: isSelected,
                  onSelected: (_) { setState(() => _selectedSubIndex = index); HomigoeHaptics.selectionChanged(); },
                  selectedColor: Colors.blueGrey[100],
                  labelStyle: TextStyle(color: isSelected ? Colors.blueGrey[800] : cs.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal),
                  side: isSelected ? BorderSide(color: Colors.blueGrey[300]!) : BorderSide(color: cs.outlineVariant),
                ));
              },
            ))),

            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('SERVICE PACKAGES', style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
            )),

            if (_currentServices.isNotEmpty)
              SliverList(delegate: SliverChildBuilderDelegate(
                (context, index) => _buildServiceCard(theme, _currentServices[index], subs[_selectedSubIndex]),
                childCount: _currentServices.length,
              ))
            else
              SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey[300]),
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

  Widget _buildFeature(IconData icon, String label) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      const SizedBox(height: 6),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
    ]);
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
              errorBuilder: (_, __, ___) => Container(width: 110, height: 110, color: Colors.blueGrey[50],
                child: Icon(Icons.directions_car, color: Colors.blueGrey[300], size: 36))),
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
              Text('₹${service.basePrice.toStringAsFixed(0)}',
                  style: theme.textTheme.titleSmall?.copyWith(color: Colors.blueGrey[700], fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(service.formattedDuration, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ],
          ))),
          Padding(padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
