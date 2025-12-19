import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../bookings/data/booking_repository.dart';
import '../../../bookings/models/booking.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import 'live_tracking_page.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/states/skeleton.dart';

/// "Orders" tab page.
/// Logic:
/// - 0 Active -> Empty State
/// - 1 Active -> Show LiveTrackingPage (Map) directly
/// - >1 Active -> Show List of active orders
class ActiveOrdersPage extends ConsumerWidget {
  const ActiveOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We filter for active statuses: confirmed, inProgress
    // Pending might also be considered active depending on definition, but usually "Live Tracking" applies to confirmed/in-progress.
    // Let's include pending for now so the user sees their request.
    final bookingsState = ref.watch(userBookingsProvider);

    return bookingsState.when(
      data: (bookings) {
        final activeOrders = bookings.where((b) => 
          b.status == BookingStatus.pending || 
          b.status == BookingStatus.confirmed || 
          b.status == BookingStatus.inProgress
        ).toList();

        if (activeOrders.isEmpty) {
          return const _EmptyActiveOrdersView();
        }

        if (activeOrders.length == 1) {
          // Direct map for single active order
          // TODO: In Phase 4, replace with full map. For now, let's show detail/tracking.
          final order = activeOrders.first;
          // If in progress/confirmed, show tracking. If pending, maybe just detail?
          // For Zomato feel, even finding a provider is "tracking".
          return LiveTrackingPage(booking: order);
        }

        return _ActiveOrdersListView(orders: activeOrders);
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Active Orders')),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 3,
          itemBuilder: (context, index) => Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
               borderRadius: BorderRadius.circular(12),
               color: Colors.white, 
               boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: Row(
              children: [
                const Skeleton(height: 48, width: 48, borderRadius: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Skeleton(height: 16, width: 120),
                      const SizedBox(height: 8),
                      const Skeleton(height: 12, width: 80),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: EmptyStateCard(
            icon: Icons.error_outline_rounded,
            title: 'Something went wrong',
            message: 'Unable to load active orders: $err',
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
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey),
              const SizedBox(height: 24),
              Text(
                'No active orders',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const Text(
                'Book a service to see live tracking here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: 'Book a Service',
                onPressed: () {
                  // Navigate to Home or specific booking flow
                  // Assuming index 0 of AppShell is Home
                  // But we are inside AppShell, so maybe just context.go or similar if using GoRouter,
                  // or just let user tap Home tab.
                  // For now, simple snackbar or find a way to switch tab.
                  /* 
                     Ideally, we'd access the AppShell state to switch tabs, 
                     but standard Navigator pushNamed('/home') might not work if it's indexed stack.
                  */
                },
              ),
            ],
          ),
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
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(order.serviceIconData),
              ),
              title: Text(order.serviceName),
              subtitle: Text(order.statusText),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                 Navigator.of(context).push(
                   MaterialPageRoute(builder: (_) => LiveTrackingPage(booking: order)),
                 );
              },
            ),
          );
        },
      ),
    );
  }
}
