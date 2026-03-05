import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

class GrocerySubcategoryPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  final SubCategory initialSubcategory;

  const GrocerySubcategoryPage({
    super.key,
    required this.mainCategory,
    required this.initialSubcategory,
  });

  @override
  ConsumerState<GrocerySubcategoryPage> createState() =>
      _GrocerySubcategoryPageState();
}

class _GrocerySubcategoryPageState
    extends ConsumerState<GrocerySubcategoryPage> {
  late SubCategory _selectedSubcategory;

  @override
  void initState() {
    super.initState();
    _selectedSubcategory = widget.initialSubcategory;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.yellow[700],
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_selectedSubcategory.name,
            style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w800,
                fontSize: 17)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: Row(
        children: [
          // LEFT SIDEBAR - Category selector
          Container(
            width: 80,
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.25),
            child: ListView.builder(
              itemCount: widget.mainCategory.subCategories.length,
              itemBuilder: (context, index) {
                final sub = widget.mainCategory.subCategories[index];
                final isSelected = sub.id == _selectedSubcategory.id;

                return GestureDetector(
                  onTap: () {
                    HomigoeHaptics.selectionChanged();
                    setState(() => _selectedSubcategory = sub);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.surface
                          : Colors.transparent,
                      border: isSelected
                          ? Border(
                              left: BorderSide(
                                  color: Colors.green[700]!, width: 3))
                          : null,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.colorScheme.surface,
                            image: sub.imageUrl.isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(sub.imageUrl),
                                    fit: BoxFit.cover)
                                : null,
                          ),
                          child: sub.imageUrl.isEmpty
                              ? Icon(Icons.shopping_basket,
                                  color: Colors.grey[400], size: 20)
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Text(sub.name,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: isSelected
                                  ? theme.colorScheme.onSurface
                                  : Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // RIGHT CONTENT - Product grid
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subcategory heading
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_selectedSubcategory.name,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(
                        '${_selectedSubcategory.services.length} products',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // Products grid
                Expanded(
                  child: _selectedSubcategory.services.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inventory_2_outlined,
                                  size: 48, color: Colors.grey[300]),
                              const SizedBox(height: 12),
                              Text('No products yet',
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(color: Colors.grey[500])),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(10),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.6,
                          ),
                          itemCount: _selectedSubcategory.services.length,
                          itemBuilder: (context, index) {
                            final item =
                                _selectedSubcategory.services[index];
                            return _buildProductCard(item, theme);
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const PersistentCartBar(),
    );
  }

  Widget _buildProductCard(Service item, ThemeData theme) {
    final cart = ref.watch(cartProvider);
    final cartItem = cart.getItem(item.id);
    final quantity = cartItem?.quantity ?? 0;

    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ServiceOverviewPage(
              service: item,
              mainCategory: widget.mainCategory,
              subCategory: _selectedSubcategory,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.1)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.3),
                  image: item.imageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(item.imageUrl),
                          fit: BoxFit.cover)
                      : null,
                ),
                child: Stack(
                  children: [
                    if (item.imageUrl.isEmpty)
                      Center(
                          child: Icon(Icons.image,
                              color: Colors.grey[400], size: 36)),
                    if (item.isPopular)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: const BoxDecoration(
                            color: Colors.deepOrange,
                            borderRadius: BorderRadius.only(
                                bottomRight: Radius.circular(8)),
                          ),
                          child: const Text('POPULAR',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Info
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.timer, size: 10, color: Colors.grey[600]),
                            const SizedBox(width: 3),
                            Text(item.formattedDuration,
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[600])),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(item.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                height: 1.2),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('\u20B9${item.basePrice.toStringAsFixed(0)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900, fontSize: 14)),
                        // Add / Quantity
                        quantity > 0
                            ? Container(
                                decoration: BoxDecoration(
                                  color: Colors.green[700],
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        ref
                                            .read(cartProvider.notifier)
                                            .decrementQuantity(item.id);
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 4),
                                        child: Icon(Icons.remove,
                                            color: Colors.white, size: 14),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      child: Text('$quantity',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12)),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        ref
                                            .read(cartProvider.notifier)
                                            .incrementQuantity(item.id);
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 4),
                                        child: Icon(Icons.add,
                                            color: Colors.white, size: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : GestureDetector(
                                onTap: () {
                                  HomigoeHaptics.selectionChanged();
                                  final subService = item.toSubService();
                                  ref
                                      .read(cartProvider.notifier)
                                      .addItem(subService);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('${item.name} added'),
                                        duration:
                                            const Duration(seconds: 1)),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.green[700]!),
                                    borderRadius: BorderRadius.circular(6),
                                    color: Colors.green[50],
                                  ),
                                  child: Text('ADD',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green[700],
                                          fontSize: 11)),
                                ),
                              ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
