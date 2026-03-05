import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/booking_repository.dart';
import '../../models/booking.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import 'active_order_tracking_page.dart';
import '../../../../shared/widgets/states/skeleton.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;


/// "Active Orders" List Page — rich order cards with status progress, provider info, ETA.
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
          b.status == BookingStatus.enRoute ||
          b.status == BookingStatus.inProgress ||
          b.status == BookingStatus.searching ||
          b.status == BookingStatus.paymentProcessing
        ).toList();

        if (activeOrders.isEmpty) {
          return const _EmptyActiveOrdersView();
        }

        if (activeOrders.length == 1) {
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
            child: Skeleton(height: 120, width: double.infinity, borderRadius: 16),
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
          onAction: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

class _ActiveOrdersListView extends StatelessWidget {
  final List<Booking> orders;

  const _ActiveOrdersListView({required this.orders});

  static const _statusSteps = [
    BookingStatus.pending,
    BookingStatus.searching,
    BookingStatus.confirmed,
    BookingStatus.enRoute,
    BookingStatus.inProgress,
  ];

  int _progressIndex(BookingStatus status) {
    final idx = _statusSteps.indexOf(status);
    return idx >= 0 ? idx : 0;
  }

  String _statusSubtitle(Booking order) {
    return switch (order.status) {
      BookingStatus.pending => 'Waiting for confirmation',
      BookingStatus.searching || BookingStatus.paymentProcessing => 'Finding a provider near you...',
      BookingStatus.confirmed => 'Provider assigned — arriving soon',
      BookingStatus.enRoute => 'Provider is on the way',
      BookingStatus.inProgress => 'Service in progress',
      _ => order.statusText,
    };
  }

  bool _isProbablyHttpUrl(String? value) {
    if (value == null) return false;
    final v = value.trim();
    return v.startsWith('http://') || v.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          'Active Orders (${orders.length})',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          final progress = _progressIndex(order.status);
          final hasProvider = (order.providerId ?? '').trim().isNotEmpty;
          final isSearching = order.status == BookingStatus.searching || order.status == BookingStatus.paymentProcessing;

          return GestureDetector(
            onTap: () {
              HomigoeHaptics.lightImpact();
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => ActiveOrderTrackingPage(bookingId: order.id),
                  transitionsBuilder: (_, a, __, c) => SlideTransition(
                    position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                        .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                    child: c,
                  ),
                  transitionDuration: const Duration(milliseconds: 300),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSearching
                      ? order.statusColor.withValues(alpha: 0.35)
                      : cs.outlineVariant.withValues(alpha: 0.4),
                  width: isSearching ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: Service icon + name + status badge
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: order.statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(order.serviceIconData, color: order.statusColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.serviceName,
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _statusSubtitle(order),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isSearching ? order.statusColor : cs.onSurfaceVariant,
                                fontWeight: isSearching ? FontWeight.w600 : FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: order.statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          order.statusText,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: order.statusColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Row 2: Progress stepper
                  _buildProgressBar(theme, cs, progress),

                  const SizedBox(height: 14),

                  // Row 3: Provider info + price + arrow
                  Row(
                    children: [
                      if (hasProvider) ...[
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.surfaceContainerHighest,
                            border: Border.all(color: cs.primary.withValues(alpha: 0.4), width: 1.5),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _isProbablyHttpUrl(order.providerPhoto)
                              ? Image.network(order.providerPhoto!.trim(), fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(Icons.person, size: 16, color: cs.onSurfaceVariant))
                              : Icon(Icons.person, size: 16, color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            order.providerName ?? 'Provider',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else ...[
                        if (isSearching)
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: order.statusColor),
                          ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isSearching ? 'Searching...' : 'Awaiting provider',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                      Text(
                        order.formattedAmount,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios, size: 14, color: cs.onSurfaceVariant),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressBar(ThemeData theme, ColorScheme cs, int progress) {
    final progressColor = cs.primary;
    return Row(
      children: List.generate(5, (i) {
        final isDone = i <= progress;
        final isActive = i == progress;
        return Expanded(
          child: Row(
            children: [
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 2,
                    color: isDone
                        ? progressColor
                        : cs.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
              Container(
                width: isActive ? 10 : 6,
                height: isActive ? 10 : 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? progressColor : cs.outlineVariant.withValues(alpha: 0.4),
                  border: isActive ? Border.all(color: progressColor, width: 2) : null,
                ),
              ),
              if (i < 4)
                Expanded(
                  child: Container(
                    height: 2,
                    color: i < progress
                        ? progressColor
                        : cs.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
