import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/cart_provider.dart';
import '../../../bookings/data/booking_repository.dart';
import '../../domain/models/cart.dart';
import '../../../../features/profile/domain/models/saved_address.dart';
import '../widgets/quantity_controls.dart';
import '../../../checkout/presentation/pages/checkout_page.dart';
import '../../../checkout/domain/models/checkout_models.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;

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
        actions: cart.isEmpty
            ? null
            : [
                IconButton(
                  tooltip: 'Clear cart',
                  onPressed: () => _confirmClearCart(context, ref),
                  icon: const Icon(Icons.remove_shopping_cart_outlined),
                ),
              ],
      ),
      body: cart.isEmpty
          ? const CartEmptyState()
          : _buildContent(context, ref, cart, theme),
    );
  }

  Future<void> _confirmClearCart(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cart'),
        content: const Text('Remove all items from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    ref.read(cartProvider.notifier).clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cart cleared')),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    Cart cart,
    ThemeData theme,
  ) {
    final cartNotifier = ref.read(cartProvider.notifier);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalInset = screenWidth >= 1200
        ? 40.0
        : screenWidth >= 900
            ? 24.0
            : 16.0;

    return Column(
      children: [
        // Cart items list
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(horizontalInset, 8, horizontalInset, 8),
            itemCount: cart.items.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
            ),
            itemBuilder: (context, index) {
              final item = cart.items[index];
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: Padding(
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
                              HomigoeHaptics.lightImpact();
                              cartNotifier.incrementQuantity(item.service.id);
                            },
                            onDecrement: () {
                              HomigoeHaptics.lightImpact();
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
                            HomigoeHaptics.mediumImpact();
                            final removedItem = item;
                            cartNotifier.removeItem(item.service.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Item removed from cart'),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () {
                                    cartNotifier.addItem(
                                      removedItem.service,
                                      quantity: removedItem.quantity,
                                      date: removedItem.date,
                                      time: removedItem.time,
                                      recurrence: removedItem.recurrence,
                                    );
                                  },
                                ),
                              ),
                            );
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
                  ),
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
          padding: EdgeInsets.fromLTRB(horizontalInset, 20, horizontalInset, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
              CartBillRow(label: 'Item Total', amount: cart.subtotal, isTotal: false),
              const SizedBox(height: 12),
              CartBillRow(label: 'GST (18%)', amount: cart.tax, isTotal: false),
              const SizedBox(height: 12),
              CartBillRow(label: 'Platform Fee', amount: cart.platformFee, isTotal: false),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              CartBillRow(label: 'Grand Total', amount: cart.total, isTotal: true),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Continue shopping'),
                ),
              ),
              const SizedBox(height: 8),
              // Checkout button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: cart.isEmpty
                      ? null
                      : () async {
                          HomigoeHaptics.heavyImpact();
                          final checkoutItems = cart.items.map((item) => CheckoutItem(
                            id: item.service.id,
                            name: item.service.name,
                            subtotal: item.totalPrice,
                            price: item.service.price,
                            quantity: item.quantity,
                            imageUrl: item.service.imageUrl,
                            serviceCategory: item.service.parentServiceId,
                          )).toList();

                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CheckoutPage(
                                items: checkoutItems,
                                onCheckoutComplete: () {
                                  ref.read(cartProvider.notifier).clear();
                                },
                                onPlaceOrder: ({
                                  required items,
                                  required SavedAddress address,
                                  required scheduledDate,
                                  required timeSlot,
                                }) async {
                                  final repository = ref.read(bookingRepositoryProvider);
                                  
                                  // Create booking submissions from cart items
                                  final submissions = cart.items.map((item) {
                                     // Calculate item total using quantity
                                     final itemTotal = item.service.price * item.quantity;
                                     
                                     return BookingSubmission(
                                      serviceId: item.service.id,
                                      serviceName: item.service.name,
                                      serviceDescription: item.service.description,
                                      serviceIcon: item.service.imageUrl ?? '',
                                      amount: itemTotal,
                                      currency: 'INR',
                                      scheduledAt: scheduledDate,
                                      timeSlot: timeSlot,
                                      address: address.formattedAddress ?? '${address.line1}, ${address.city}',
                                      latitude: address.latitude,
                                      longitude: address.longitude,
                                      recurrence: item.recurrence,
                                      // We don't map preferred provider here yet widely, 
                                      // but could come from cart item if supported
                                    );
                                  }).toList();

                                  await repository.createBatchBookings(submissions);


                                  return CheckoutResult(
                                    success: true,
                                    bookingId: 'batch',
                                    transactionId: 'batch',
                                    items: items,
                                    subtotal: cart.subtotal,
                                    gst: cart.tax,
                                    platformFee: cart.platformFee,
                                    discount: 0,
                                    total: cart.total,
                                    createdAt: DateTime.now(),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Proceed to Checkout'),
                ),
              ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CartEmptyState extends StatelessWidget {
  const CartEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
}

class CartBillRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;

  const CartBillRow({
    super.key,
    required this.label,
    required this.amount,
    required this.isTotal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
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
