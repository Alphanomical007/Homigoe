import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:customer_app/features/bookings/models/booking.dart';
import 'package:customer_app/features/bookings/data/booking_repository.dart';

import '../../../home/presentation/pages/home_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../tracking/presentation/pages/active_orders_page.dart';
import '../../../tracking/presentation/pages/live_tracking_page.dart';
import '../../../chat/presentation/pages/chat_list_page.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;

import '../../../location/services/location_service.dart';
import '../../../../shared/providers/location_provider.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../auth/domain/app_user.dart';
import '../widgets/customer_navigation_bar.dart';
import '../../../reviews/presentation/widgets/review_prompt_manager.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _AppShellState extends ConsumerState<AppShell> {
  static const List<_Destination> _destinations = <_Destination>[
    _Destination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _Destination(
      label: 'Orders',
      icon: Icons.electric_bolt_outlined, // Dynamic/Live feel
      selectedIcon: Icons.electric_bolt_rounded,
    ),
    _Destination(
      label: 'Chat',
      icon: Icons.chat_bubble_outline_rounded,
      selectedIcon: Icons.chat_bubble_rounded,
    ),
    _Destination(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  int _currentIndex = 0;
  ProviderSubscription<AuthState>? _authSubscription;

  List<Widget> get _pages => const <Widget>[
        HomePage(key: PageStorageKey<String>('home')),
        ActiveOrdersPage(key: PageStorageKey<String>('orders')),
        ChatListPage(key: PageStorageKey<String>('chat')),
        ProfilePage(key: PageStorageKey<String>('profile')),
      ];

  @override
  void initState() {
    super.initState();
    _authSubscription = ref.listenManual<AuthState>(
      authControllerProvider,
      (previous, next) {
        next.whenOrNull(
          unauthenticated: () {
            if (!mounted) {
              return;
            }
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(
                builder: (_) => const LoginPage(),
              ),
              (route) => false,
            );
          },
        );
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureLocation();
    });
  }

  @override
  void dispose() {
    _authSubscription?.close();
    super.dispose();
  }

  Future<void> _ensureLocation() async {
    final String address = ref.read(currentAddressProvider);
    if (address.isNotEmpty && address != 'Location not available') {
      return;
    }
    final LocationService service = ref.read(locationServiceProvider);
    await service.ensureAddress();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool useRail = MediaQuery.of(context).size.width >= 960;

    // Listen to bookings to show global sticky banner for active orders
    final bookingsState = ref.watch(userBookingsProvider);
    Booking? activeBooking;
    
    bookingsState.whenData((bookings) {
      final active = bookings.where((b) {
          final booking = b;
          return booking.status == BookingStatus.pending || 
          booking.status == BookingStatus.confirmed || 
          booking.status == BookingStatus.inProgress;
      }).toList();
      if (active.isNotEmpty) {
        activeBooking = active.first; // Show the first one for now
      }
    });

    return ReviewPromptManager(
      child: PopScope(
        canPop: _currentIndex == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (_currentIndex != 0) {
            _handleNavigationChange(0);
          }
        },
        child: Scaffold(
        extendBody: true,
        backgroundColor: Colors.grey[50], // Light background for contrast
        // Drawer removed in favor of Profile tab
        body: SafeArea(
          top: false,
          child: Column(
            children: [
  
              Expanded(
                child: Row(
                  children: <Widget>[
                    if (useRail) _buildRail(colorScheme),
                    Expanded(
                      child: PageStorage(
                        bucket: _pageStorageBucket,
                        child: IndexedStack(
                          index: _currentIndex,
                          children: _pages,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Global Active Order Sticky Banner (Zomato Style)
              // Only show if we are NOT on the 'Orders' tab (index 1) to avoid duplication
              if (activeBooking != null && _currentIndex != 1)
                _ActiveOrderStickyBanner(
                  booking: activeBooking!,
                  onTap: () {
                     Navigator.of(context).push(
                       MaterialPageRoute(builder: (_) => LiveTrackingPage(booking: activeBooking!)),
                     );
                  },
                ),
            ],
          ),
        ),
        bottomNavigationBar: useRail ? null : _buildBottomBar(colorScheme),
        ),
      ),
    );
  }

  Widget _buildBottomBar(ColorScheme colorScheme) {
    return CustomerNavigationBar(
      selectedIndex: _currentIndex,
      onDestinationSelected: _handleNavigationChange,
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.primaryContainer,
      destinations: _destinations
          .map(
            (destination) => NavigationDestination(
              icon: Icon(
                destination.icon,
                color: colorScheme.onSurfaceVariant,
              ),
              selectedIcon: Icon(
                destination.selectedIcon,
                color: colorScheme.primary,
              ),
              label: destination.label,
            ),
          )
          .toList(),
    );
  }

  Widget _buildRail(ColorScheme colorScheme) {
    return NavigationRail(
      selectedIndex: _currentIndex,
      onDestinationSelected: _handleNavigationChange,
      labelType: NavigationRailLabelType.selected,
      backgroundColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
      destinations: _destinations
          .map(
            (destination) => NavigationRailDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: Text(destination.label),
            ),
          )
          .toList(),
    );
  }

  void _handleNavigationChange(int index) {
    if (index == _currentIndex) {
      return;
    }
    HomigoeHaptics.selectionChanged();
    setState(() => _currentIndex = index);
  }
}






class _ActiveOrderStickyBanner extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;

  const _ActiveOrderStickyBanner({
    required this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Color(0x4D4CAF50)),
        ),
        child: Row(
          children: [
             Container(
               padding: const EdgeInsets.all(8),
               decoration: BoxDecoration(
                 color: Colors.green[50],
                 borderRadius: BorderRadius.circular(8),
               ),
               child: Icon(booking.serviceIconData, color: Colors.green[700]),
             ),
             const SizedBox(width: 12),
             Expanded(
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(
                     booking.serviceName,
                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                   ),
                   const SizedBox(height: 2),
                   Text(
                     booking.statusText.toUpperCase(),
                     style: TextStyle(color: Colors.green[700], fontSize: 10, fontWeight: FontWeight.bold),
                   ),
                 ],
               ),
             ),
             const SizedBox(width: 8),
             TextButton(
               onPressed: onTap,
               child: const Text('VIEW', style: TextStyle(fontWeight: FontWeight.bold)),
             ),
          ],
        ),
      ),
    );
  }
}

