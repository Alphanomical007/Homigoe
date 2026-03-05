import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

/// Medicine & Pharmacy world page — PharmEasy/1mg inspired design with prominent search.
class MedicineWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const MedicineWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<MedicineWorldPage> createState() => _MedicineWorldPageState();
}

class _MedicineWorldPageState extends ConsumerState<MedicineWorldPage> {
  int _selectedSubIndex = -1; // -1 means show all

  List<Service> get _currentServices {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty) return [];
    if (_selectedSubIndex < 0) {
      return subs.expand((s) => s.services).toList();
    }
    return subs[_selectedSubIndex].services;
  }

  SubCategory? get _currentSub {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty || _selectedSubIndex < 0) return null;
    return subs[_selectedSubIndex];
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
            // Pharmacy-style green header
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: Colors.green[700],
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 16),
                title: Text(widget.mainCategory.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                background: Stack(fit: StackFit.expand, children: [
                  Container(decoration: BoxDecoration(gradient: LinearGradient(
                    colors: [Colors.green[600]!, Colors.green[800]!],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ))),
                  Positioned(right: -30, bottom: -30, child: Icon(Icons.local_pharmacy,
                      size: 160, color: Colors.white.withValues(alpha: 0.08))),
                  Positioned(bottom: 60, left: 16, right: 16, child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
                    ),
                    child: Row(children: [
                      const SizedBox(width: 16),
                      Icon(Icons.search, color: Colors.green[600], size: 22),
                      const SizedBox(width: 12),
                      Text('Search medicines & health products...', style: TextStyle(color: Colors.grey[500], fontSize: 14)),
                    ]),
                  )),
                ]),
              ),
            ),

            // Quick action cards
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: _buildQuickAction(theme, Icons.upload_file, 'Upload\nPrescription', Colors.green[600]!)),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickAction(theme, Icons.repeat, 'Reorder\nMedicines', Colors.teal[600]!)),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickAction(theme, Icons.local_offer, 'Health\nOffers', Colors.orange[600]!)),
              ]),
            )),

            // Category grid
            if (subs.isNotEmpty) ...[
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('SHOP BY CATEGORY', style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
              )),
              SliverToBoxAdapter(child: SizedBox(height: 50, child: ListView.builder(
                scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: subs.length + 1,
                itemBuilder: (context, index) {
                  final isAll = index == 0;
                  final isSelected = isAll ? _selectedSubIndex < 0 : index - 1 == _selectedSubIndex;
                  return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(isAll ? 'All' : subs[index - 1].name), selected: isSelected,
                    onSelected: (_) { setState(() => _selectedSubIndex = isAll ? -1 : index - 1); HomigoeHaptics.selectionChanged(); },
                    selectedColor: Colors.green[100],
                    labelStyle: TextStyle(color: isSelected ? Colors.green[800] : cs.onSurfaceVariant,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal),
                    side: isSelected ? BorderSide(color: Colors.green[300]!) : BorderSide(color: cs.outlineVariant),
                  ));
                },
              ))),
            ],

            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text('PRODUCTS & SERVICES', style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800, color: Colors.grey[600], letterSpacing: 1.2, fontSize: 12)),
            )),

            // Product grid
            if (_currentServices.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, childAspectRatio: 0.75,
                    crossAxisSpacing: 12, mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final service = _currentServices[index];
                      final sub = _currentSub ?? widget.mainCategory.subCategories.firstWhere(
                        (s) => s.services.any((svc) => svc.id == service.id),
                        orElse: () => widget.mainCategory.subCategories.first,
                      );
                      return _buildProductCard(theme, service, sub);
                    },
                    childCount: _currentServices.length,
                  ),
                ),
              )
            else
              SliverFillRemaining(hasScrollBody: false, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.local_pharmacy_outlined, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('No products available', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
              ]))),

            SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  Widget _buildQuickAction(ThemeData theme, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 6),
        Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }

  Widget _buildProductCard(ThemeData theme, Service service, SubCategory sub) {
    final hasRating = service.rating > 0 && service.reviewCount > 0;
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceOverviewPage(
          mainCategory: widget.mainCategory, subCategory: sub, service: service)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Image.network(service.imageUrl, fit: BoxFit.cover, width: double.infinity,
            errorBuilder: (_, __, ___) => Container(color: Colors.green[50],
              child: Center(child: Icon(Icons.local_pharmacy, color: Colors.green[200], size: 40))))),
          Padding(padding: const EdgeInsets.all(10), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(service.name, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              if (hasRating) Row(children: [
                Icon(Icons.star, color: Colors.amber[700], size: 12), const SizedBox(width: 2),
                Text(service.rating.toStringAsFixed(1), style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              ]),
              const SizedBox(height: 4),
              Text('₹${service.basePrice.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.green[700])),
            ],
          )),
        ]),
      ),
    );
  }
}
