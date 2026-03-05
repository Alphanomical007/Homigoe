import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/service_variant.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../cart/presentation/pages/cart_page.dart';

class RestaurantMenuPage extends ConsumerStatefulWidget {
  final Service restaurant;
  final MainCategory mainCategory;

  const RestaurantMenuPage({
    super.key,
    required this.restaurant,
    required this.mainCategory,
  });

  @override
  ConsumerState<RestaurantMenuPage> createState() =>
      _RestaurantMenuPageState();
}

class _RestaurantMenuPageState extends ConsumerState<RestaurantMenuPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = ref.watch(cartProvider);
    final hasCartItems = cart.isNotEmpty;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(theme),
          _buildRestaurantHeader(theme),
          _buildOfferBanner(theme),
          _buildMenuHeader(theme),
          _buildMenuItems(theme),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
      bottomSheet: hasCartItems ? _buildCartBar(theme, cart) : null,
    );
  }

  Widget _buildAppBar(ThemeData theme) {
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      backgroundColor: theme.colorScheme.surface,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(widget.restaurant.name,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700)),
      actions: [
        IconButton(
            icon: Icon(Icons.search, color: theme.colorScheme.onSurface),
            onPressed: () {}),
        IconButton(
            icon:
                Icon(Icons.favorite_border, color: theme.colorScheme.onSurface),
            onPressed: () {}),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildRestaurantHeader(ThemeData theme) {
    final r = widget.restaurant;
    final hasRating = r.rating > 0 && r.reviewCount > 0;

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name and rating row
            Row(
              children: [
                Expanded(
                  child: Text(r.name,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: hasRating ? Colors.green[700] : Colors.grey[400],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                          hasRating
                              ? r.rating.toStringAsFixed(1)
                              : 'New',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14)),
                      const SizedBox(width: 3),
                      const Icon(Icons.star, color: Colors.white, size: 14),
                    ],
                  ),
                ),
              ],
            ),
            if (r.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(r.description,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.grey[600]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 12),
            // Info chips
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoChip(Icons.timer_outlined, r.formattedDuration, theme),
                  Container(width: 1, height: 24, color: Colors.grey[300]),
                  _buildInfoChip(Icons.monetization_on_outlined, r.formattedPrice, theme),
                  if (hasRating) ...[
                    Container(width: 1, height: 24, color: Colors.grey[300]),
                    _buildInfoChip(Icons.reviews_outlined,
                        '${r.reviewCount} reviews', theme),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text,
              style: theme.textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }

  Widget _buildOfferBanner(ThemeData theme) {
    final badges = widget.restaurant.badges;
    if (badges.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue[100]!),
          ),
          child: Row(
            children: [
              Icon(Icons.local_offer, color: Colors.blue[700], size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(badges.first,
                    style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuHeader(ThemeData theme) {
    final count = widget.restaurant.variants.length;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Row(
          children: [
            Container(width: 4, height: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text('Menu',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(width: 8),
            Text('($count items)',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItems(ThemeData theme) {
    if (widget.restaurant.variants.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.menu_book, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('No menu items yet',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: Colors.grey[500])),
                const SizedBox(height: 8),
                Text('Items will appear here once added by the restaurant',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: Colors.grey[400]),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final variant = widget.restaurant.variants[index];
          return _buildMenuItem(variant, index, theme);
        },
        childCount: widget.restaurant.variants.length,
      ),
    );
  }

  Widget _buildMenuItem(ServiceVariant variant, int index, ThemeData theme) {
    final cart = ref.watch(cartProvider);
    final cartItemId = '${widget.restaurant.id}::${variant.id}';
    final cartItem = cart.getItem(cartItemId);
    final quantity = cartItem?.quantity ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border(
            bottom:
                BorderSide(color: theme.dividerColor.withValues(alpha: 0.08))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item info (left)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Veg/Non-veg indicator
                Icon(Icons.stop_circle,
                    color: index.isEven ? Colors.green : Colors.red, size: 16),
                const SizedBox(height: 6),
                Text(variant.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  '\u20B9${variant.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                if (variant.isDefault) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.orange[400], size: 14),
                      const SizedBox(width: 4),
                      Text('Bestseller',
                          style: TextStyle(
                              color: Colors.orange[600],
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
                if (variant.description != null &&
                    variant.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(variant.description!,
                      style: TextStyle(
                          color: Colors.grey[600], fontSize: 13, height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Image + Add button (right)
          Column(
            children: [
              Container(
                width: 120,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  image: widget.restaurant.imageUrl.isNotEmpty
                      ? DecorationImage(
                          image:
                              NetworkImage(widget.restaurant.imageUrl),
                          fit: BoxFit.cover)
                      : null,
                ),
                child: widget.restaurant.imageUrl.isEmpty
                    ? Icon(Icons.fastfood,
                        color: Colors.grey[400], size: 32)
                    : null,
              ),
              const SizedBox(height: 8),
              // Add / Quantity control
              quantity > 0
                  ? Container(
                      decoration: BoxDecoration(
                        color: Colors.green[700],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              HomigoeHaptics.selectionChanged();
                              ref
                                  .read(cartProvider.notifier)
                                  .decrementQuantity(cartItemId);
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              child: Icon(Icons.remove,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            child: Text('$quantity',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15)),
                          ),
                          InkWell(
                            onTap: () {
                              HomigoeHaptics.selectionChanged();
                              ref
                                  .read(cartProvider.notifier)
                                  .incrementQuantity(cartItemId);
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              child: Icon(Icons.add,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ],
                      ),
                    )
                  : GestureDetector(
                      onTap: () {
                        HomigoeHaptics.selectionChanged();
                        final subService = widget.restaurant
                            .toSubService(variant: variant);
                        ref.read(cartProvider.notifier).addItem(subService);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text('${variant.name} added to cart'),
                              duration: const Duration(seconds: 1)),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green[600]!),
                          boxShadow: [
                            BoxShadow(
                                color:
                                    Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2))
                          ],
                        ),
                        child: Text('ADD',
                            style: TextStyle(
                                color: Colors.green[700],
                                fontWeight: FontWeight.w900,
                                fontSize: 15)),
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartBar(ThemeData theme, dynamic cart) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CartPage()),
            );
          },
          child: Container(
            height: 54,
            decoration: BoxDecoration(
                color: Colors.green[700],
                borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${cart.itemCount} ${cart.itemCount == 1 ? "item" : "items"} | \u20B9${cart.subtotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    ),
                    const Text('Extra charges may apply',
                        style:
                            TextStyle(color: Colors.white70, fontSize: 10)),
                  ],
                ),
                const Row(
                  children: [
                    Text('View Cart',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 14),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

