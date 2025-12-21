import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/bookings/data/booking_repository.dart';
import '../../features/cart/application/cart_provider.dart';
import '../../features/notifications/services/job_alert_service.dart';
import 'global_active_booking_pill.dart';
import 'global_activity_pill.dart';
import 'global_cart_pill.dart';

/// A single "lane" that hosts global floating UI (activity + cart).
///
/// - Never shows two pills side-by-side.
/// - If both exist, allows horizontal swipe *within the lane*.
/// - Activity is always the first page.
class GlobalOverlayLane extends ConsumerStatefulWidget {
  const GlobalOverlayLane({super.key});

  @override
  ConsumerState<GlobalOverlayLane> createState() => _GlobalOverlayLaneState();
}

class _GlobalOverlayLaneState extends ConsumerState<GlobalOverlayLane> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeBooking = ref.watch(activeOngoingBookingProvider);
    final hasActiveBooking = activeBooking != null;
    final hasActiveAlerts = ref.watch(activeJobAlertsProvider).maybeWhen(
          data: (alerts) => alerts.isNotEmpty,
          orElse: () => false,
        );
    final hasCart = ref.watch(cartHasItemsProvider);

    if (!hasActiveBooking && !hasActiveAlerts && !hasCart) {
      return const SizedBox.shrink();
    }

    final pages = <Widget>[];
    if (hasActiveBooking) {
      pages.add(const GlobalActiveBookingPill());
    } else if (hasActiveAlerts) {
      pages.add(const GlobalActivityPill());
    }
    if (hasCart) pages.add(const GlobalCartPill());

    final totalPages = pages.length;

    // Do not forcibly jump pages during rebuilds.
    // Priority pages (active booking/activity) are placed at index 0, so they
    // appear first by default, but the user can still swipe to Cart.

    // Keep index in range if page count shrinks.
    if (_pageIndex >= totalPages && totalPages > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final newIndex = totalPages - 1;
        _controller.jumpToPage(newIndex);
        setState(() => _pageIndex = newIndex);
      });
    }

    return SizedBox(
      height: 76,
      child: Stack(
        children: [
          PageView(
            controller: _controller,
            physics: totalPages > 1
                ? const BouncingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            onPageChanged: (value) {
              if (value != _pageIndex) {
                setState(() => _pageIndex = value);
              }
            },
            children: pages,
          ),
          if (totalPages > 1)
            Positioned(
              right: 8,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      Theme.of(context).colorScheme.surface.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  '${_pageIndex + 1}/$totalPages',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
