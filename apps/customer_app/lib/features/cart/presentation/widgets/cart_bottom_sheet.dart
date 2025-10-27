import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/cart_provider.dart';
import '../../../checkout/presentation/models/checkout_models.dart';
import '../../../checkout/presentation/pages/checkout_flow_page_enhanced.dart';
  import '../../../checkout/presentation/pages/payment_success_page.dart';
import '../../domain/models/cart.dart';
import 'quantity_controls.dart';

/// Modal bottom sheet showing cart contents
class CartBottomSheet extends ConsumerWidget {
  const CartBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.75,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'My Cart',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  tooltip: 'Close',
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Cart items list or empty state
          Expanded(
            child: cart.isEmpty
                ? _buildEmptyState(theme)
                : _buildCartItems(context, ref, cart, theme),
          ),
          // Bill breakdown (only show if cart has items)
          if (cart.isNotEmpty) ...[
            const Divider(height: 1),
            _buildBillBreakdown(cart, theme),
            const Divider(height: 1),
            // Action button
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      Future.microtask(() async {
                        final checkoutItems = cart.items
                            .map((item) => CheckoutItem(
                                  id: item.service.id,
                                  name: item.service.name,
                                  price: item.service.price,
                                  quantity: item.quantity,
                                ))
                            .toList();

                        final result = await navigator.push<CheckoutResult>(
                          MaterialPageRoute(
                            builder: (context) => CheckoutFlowPageEnhanced(
                              items: checkoutItems,
                            ),
                          ),
                        );

                        if (result != null) {
                          ref.read(cartProvider.notifier).clear();
                          await navigator.push(
                            MaterialPageRoute(
                              builder: (context) => PaymentSuccessPage(
                                transactionId: result.transactionId,
                                simulatedTransaction: result.toTransaction(),
                              ),
                            ),
                          );
                        }
                      });
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Select Address & Slot',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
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
              size: 80,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Your cart is empty',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add services to get started',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItems(
    BuildContext context,
    WidgetRef ref,
    Cart cart,
    ThemeData theme,
  ) {
    return ListView.separated(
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
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.service.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${item.service.price.toStringAsFixed(0)} × ${item.quantity}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Quantity controls
                    QuantityControls(
                      quantity: item.quantity,
                      onIncrement: () {
                        ref
                            .read(cartProvider.notifier)
                            .incrementQuantity(item.service.id);
                      },
                      onDecrement: () {
                        ref
                            .read(cartProvider.notifier)
                            .decrementQuantity(item.service.id);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Total price
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${item.totalPrice.toStringAsFixed(0)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: () {
                      ref
                          .read(cartProvider.notifier)
                          .removeItem(item.service.id);
                    },
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Remove'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBillBreakdown(cart, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildBillRow(
            'Item Total',
            cart.subtotal,
            theme,
            isRegular: true,
          ),
          const SizedBox(height: 8),
          _buildBillRow(
            'GST (18%)',
            cart.tax,
            theme,
            isRegular: true,
          ),
          const SizedBox(height: 8),
          _buildBillRow(
            'Platform Fee',
            cart.platformFee,
            theme,
            isRegular: true,
          ),
          const Divider(height: 24),
          _buildBillRow(
            'Grand Total',
            cart.total,
            theme,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(
    String label,
    double amount,
    ThemeData theme, {
    bool isRegular = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: isTotal
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
