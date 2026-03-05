import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'grocery_subcategory_page.dart';
import 'service_overview_page.dart';

class GroceryWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const GroceryWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<GroceryWorldPage> createState() => _GroceryWorldPageState();
}

class _GroceryWorldPageState extends ConsumerState<GroceryWorldPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildHeader(theme),
          _buildSearchBar(theme),
          if (widget.mainCategory.subCategories.isNotEmpty) ...[
            _buildCategoriesGrid(theme),
          ],
          ..._buildProductShelves(theme),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomNavigationBar: const PersistentCartBar(),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return SliverAppBar(
      pinned: true,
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
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.mainCategory.name,
              style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: Colors.black87)),
          Text(
            '${widget.mainCategory.subCategories.length} categories available',
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person_outline, color: Colors.black87),
          onPressed: () {},
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Container(
        color: Colors.yellow[700],
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: 'Search for groceries...',
            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear),
                    onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); })
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesGrid(ThemeData theme) {
    final subcategories = widget.mainCategory.subCategories;

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 10,
          childAspectRatio: 0.72,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final sub = subcategories[index];
            return GestureDetector(
              onTap: () {
                HomigoeHaptics.selectionChanged();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GrocerySubcategoryPage(
                      mainCategory: widget.mainCategory,
                      initialSubcategory: sub,
                    ),
                  ),
                );
              },
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(14),
                        image: sub.imageUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(sub.imageUrl),
                                fit: BoxFit.cover)
                            : null,
                        border: Border.all(
                            color:
                                theme.dividerColor.withValues(alpha: 0.1)),
                      ),
                      child: sub.imageUrl.isEmpty
                          ? Icon(Icons.shopping_basket,
                              color: Colors.grey[400])
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(sub.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            );
          },
          childCount: subcategories.length,
        ),
      ),
    );
  }

  List<Widget> _buildProductShelves(ThemeData theme) {
    final List<Widget> slivers = [];

    for (var sub in widget.mainCategory.subCategories) {
      final services = _searchQuery.isEmpty
          ? sub.services
          : sub.services.where((s) {
              final q = _searchQuery.toLowerCase();
              return s.name.toLowerCase().contains(q) ||
                  s.description.toLowerCase().contains(q) ||
                  sub.name.toLowerCase().contains(q);
            }).toList();
      if (services.isEmpty) continue;

      // Section header
      slivers.add(SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(sub.name,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GrocerySubcategoryPage(
                        mainCategory: widget.mainCategory,
                        initialSubcategory: sub,
                      ),
                    ),
                  );
                },
                child: Text('See All >',
                    style: TextStyle(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ),
            ],
          ),
        ),
      ));

      // Horizontal product list
      slivers.add(SliverToBoxAdapter(
        child: SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final item = services[index];
              return _buildProductCard(item, sub, theme);
            },
          ),
        ),
      ));
    }
    return slivers;
  }

  Widget _buildProductCard(
      Service item, SubCategory subCategory, ThemeData theme) {
    final cart = ref.watch(cartProvider);
    final cartItem = cart.getItem(item.id);
    final quantity = cartItem?.quantity ?? 0;

    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(
            context,
            PageRouteBuilder(
                pageBuilder: (_, __, ___) => ServiceOverviewPage(
                      service: item,
                      mainCategory: widget.mainCategory,
                      subCategory: subCategory,
                    ),
                transitionsBuilder: (_, a, __, c) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: FadeTransition(opacity: a, child: c)),
                transitionDuration: const Duration(milliseconds: 350)));
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 10, left: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2)),
          ],
        ),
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
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(12)),
                  image: item.imageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(item.imageUrl),
                          fit: BoxFit.cover)
                      : null,
                ),
                child: item.imageUrl.isEmpty
                    ? Center(
                        child: Icon(Icons.image,
                            color: Colors.grey[400], size: 32))
                    : null,
              ),
            ),
            // Details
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
                        Text(item.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600, fontSize: 12),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(item.formattedDuration,
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey[500])),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('\u20B9${item.basePrice.toStringAsFixed(0)}',
                            style: theme.textTheme.titleSmall?.copyWith(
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
                                        content: Text(
                                            '${item.name} added'),
                                        duration:
                                            const Duration(seconds: 1)),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 5),
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.green[700]!),
                                    borderRadius: BorderRadius.circular(6),
                                    color: Colors.green[50],
                                  ),
                                  child: Text('ADD',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green[700],
                                          fontSize: 12)),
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
