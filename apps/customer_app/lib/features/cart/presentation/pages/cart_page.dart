import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/cart_provider.dart';
import '../../../checkout/presentation/models/checkout_models.dart';
import '../../../checkout/presentation/pages/checkout_flow_page_enhanced.dart';
import '../../domain/models/cart.dart';
import '../widgets/quantity_controls.dart';

/// Full-page cart view accessible from bottom navigation
class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        centerTitle: false,
      ),
      body: cart.isEmpty
          ? _buildEmptyState(theme)
          : _buildCartContent(context, ref, cart, theme),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'Your cart is empty',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Add services from the home page to get started',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartContent(
    BuildContext context,
    WidgetRef ref,
    Cart cart,
    ThemeData theme,
  ) {
    final container = ProviderScope.containerOf(context, listen: false);
    final cartNotifier = container.read(cartProvider.notifier);

    return Column(
      children: [
        // Cart items list
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: cart.items.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
            ),
            itemBuilder: (context, index) {
              final item = cart.items[index];
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Service info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.service.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '₹${item.service.price.toStringAsFixed(0)} per service',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Quantity controls
                          QuantityControls(
                            quantity: item.quantity,
                            onIncrement: () {
                              cartNotifier.incrementQuantity(item.service.id);
                            },
                            onDecrement: () {
                              cartNotifier.decrementQuantity(item.service.id);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Total price and remove button
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${item.totalPrice.toStringAsFixed(0)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () {
                            cartNotifier.removeItem(item.service.id);
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Remove'),
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        // Bill breakdown
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.outlineVariant,
                width: 1,
              ),
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildBillRow('Item Total', cart.subtotal, theme, isTotal: false),
              const SizedBox(height: 12),
              _buildBillRow('GST (18%)', cart.tax, theme, isTotal: false),
              const SizedBox(height: 12),
              _buildBillRow('Platform Fee', cart.platformFee, theme, isTotal: false),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              _buildBillRow('Grand Total', cart.total, theme, isTotal: true),
              const SizedBox(height: 20),
              // Checkout button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: cart.isEmpty
                      ? null
                      : () async {
                          final checkoutItems = cart.items
                              .map<CheckoutItem>(
                                (item) => CheckoutItem(
                                  id: item.service.id,
                                  name: item.service.name,
                                  price: item.service.price,
                                  quantity: item.quantity,
                                  imageUrl: item.service.imageUrl,
                                  subtotal: item.totalPrice,
                                ),
                              )
                              .toList(growable: false);

                          final result = await Navigator.of(context)
                              .push<CheckoutResult?>(
                            MaterialPageRoute(
                              builder: (context) => CheckoutFlowPageEnhanced(
                                items: checkoutItems,
                                onCheckoutComplete: cartNotifier.clear,
                              ),
                            ),
                          );

                          if (result?.success == true && context.mounted) {
                            final bookingId = result?.bookingId;
                            final message = bookingId != null
                                ? 'Booking $bookingId confirmed!'
                                : 'Checkout completed successfully!';

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(message)),
                            );
                          }
                        },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Proceed to Checkout',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBillRow(
    String label,
    double amount,
    ThemeData theme, {
    required bool isTotal,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
        ),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: isTotal
              ? theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
        ),
      ],
    );
  }
}
