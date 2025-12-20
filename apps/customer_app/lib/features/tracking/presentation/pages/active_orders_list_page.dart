import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../bookings/data/booking_repository.dart';
import '../../../bookings/models/booking.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../bookings/presentation/pages/active_order_tracking_page.dart';
import '../../../../shared/widgets/states/skeleton.dart';

/// "Active Orders" List Page.
/// Used when a user has multiple active orders to choose which one to track.
class ActiveOrdersListPage extends ConsumerWidget {
  const ActiveOrdersListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsState = ref.watch(userBookingsProvider);

    return bookingsState.when(
      data: (bookings) {
        final activeOrders = bookings.where((b) => 
          b.status == BookingStatus.pending || 
          b.status == BookingStatus.confirmed || 
          b.status == BookingStatus.inProgress ||
          b.status == BookingStatus.searching
        ).toList();

        if (activeOrders.isEmpty) {
          // Should normally not reach here if entry point checks count, but safe fallback
          return const _EmptyActiveOrdersView();
        }

        if (activeOrders.length == 1) {
          // If only 1, redirect directly (though usually handled by parent)
          return ActiveOrderTrackingPage(bookingId: activeOrders.first.id);
        }

        return _ActiveOrdersListView(orders: activeOrders);
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Active Orders')),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 3,
          itemBuilder: (context, index) => const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Skeleton(height: 80, width: double.infinity, borderRadius: 12),
          ),
        ),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: EmptyStateCard(
            icon: Icons.error_outline_rounded,
            title: 'Something went wrong',
            message: 'Unable to load active orders',
            actionLabel: 'Retry',
            onAction: () => ref.refresh(userBookingsProvider),
          ),
        ),
      ),
    );
  }
}

class _EmptyActiveOrdersView extends StatelessWidget {
  const _EmptyActiveOrdersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Active Orders')),
      body: Center(
        child: EmptyStateCard(
          icon: Icons.receipt_long_outlined,
          title: 'No active orders',
          message: 'Book a service to see live tracking here.',
          actionLabel: 'Book a Service',
          onAction: () => Navigator.of(context).pop(), // Go back home
        ),
      ),
    );
  }
}

class _ActiveOrdersListView extends StatelessWidget {
  final List<Booking> orders;

  const _ActiveOrdersListView({required this.orders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Active Orders')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(order.serviceIconData, color: Theme.of(context).colorScheme.onPrimaryContainer),
              ),
              title: Text(order.serviceName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  order.statusText,
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w500),
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                 Navigator.of(context).push(
                   MaterialPageRoute(builder: (_) => ActiveOrderTrackingPage(bookingId: order.id)),
                 );
              },
            ),
          );
        },
      ),
    );
  }
}
