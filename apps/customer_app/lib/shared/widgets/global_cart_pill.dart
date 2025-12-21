import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/bookings/data/booking_repository.dart';
import '../../features/cart/application/cart_provider.dart';
import '../../features/cart/presentation/widgets/cart_bottom_sheet.dart';
import '../../features/checkout/domain/models/checkout_models.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/profile/domain/models/saved_address.dart';

class GlobalCartPill extends ConsumerWidget {
  const GlobalCartPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    if (cart.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.6),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const CartBottomSheet(),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.shopping_bag_rounded,
                                color: colorScheme.primary,
                                size: 18,
                              ),
                            ),
                            Positioned(
                              right: -6,
                              top: -6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: colorScheme.surface,
                                    width: 2,
                                  ),
                                ),
                                child: Text(
                                  '${cart.itemCount}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.w800,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View cart',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                          '${cart.itemCount} item${cart.itemCount == 1 ? '' : 's'}',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '  •  ',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        color: colorScheme.onSurface
                                            .withValues(alpha: 0.55),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '₹${cart.total.toStringAsFixed(0)}',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: () async {
                  final cartNotifier = ref.read(cartProvider.notifier);
                  final repository = ref.read(bookingRepositoryProvider);

                  final items = cart.items
                      .map(
                        (item) => CheckoutItem(
                          id: item.service.id,
                          name: item.service.name,
                          subtotal: item.totalPrice,
                          price: item.service.price,
                          quantity: item.quantity,
                          imageUrl: item.service.imageUrl,
                          serviceCategory: item.service.parentServiceId,
                        ),
                      )
                      .toList(growable: false);

                  await Navigator.of(context).push<CheckoutResult?>(
                    MaterialPageRoute(
                      builder: (_) => CheckoutPage(
                        items: items,
                        onCheckoutComplete: cartNotifier.clear,
                        onPlaceOrder: ({
                          required List<CheckoutItem> items,
                          required SavedAddress address,
                          required DateTime scheduledDate,
                          required String timeSlot,
                        }) async {
                          final submissions = cart.items.map((item) {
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
                              address: address.formattedAddress ??
                                  '${address.line1}, ${address.city}',
                              latitude: address.latitude,
                              longitude: address.longitude,
                              recurrence: item.recurrence,
                            );
                          }).toList(growable: false);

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
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                child: Text(
                  'Checkout ₹${cart.total.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
