import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../activity/presentation/pages/activity_page.dart';
import '../../../bookings/presentation/pages/my_bookings_page.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../search/presentation/pages/search_screen.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../../help/presentation/pages/help_center_screen.dart';

import '../../../location/services/location_service.dart';
import '../../../../shared/providers/location_provider.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../auth/domain/app_user.dart';
import '../widgets/customer_navigation_bar.dart';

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
      label: 'Discover',
      icon: Icons.search_outlined,
      selectedIcon: Icons.search_rounded,
    ),
    _Destination(
      label: 'Bookings',
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_note,
    ),
    _Destination(
      label: 'Activity',
      icon: Icons.upcoming_outlined,
      selectedIcon: Icons.upcoming_rounded,
    ),
    _Destination(
      label: 'Cart',
      icon: Icons.shopping_cart_outlined,
      selectedIcon: Icons.shopping_cart,
    ),
  ];

  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  int _currentIndex = 0;
  ProviderSubscription<AuthState>? _authSubscription;

  List<Widget> get _pages => const <Widget>[
        HomePage(key: PageStorageKey<String>('home')),
        SearchScreen(key: PageStorageKey<String>('search')),
        MyBookingsPage(key: PageStorageKey<String>('bookings')),
        ActivityPage(key: PageStorageKey<String>('activity')),
        CartPage(key: PageStorageKey<String>('cart')),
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

    return Scaffold(
      extendBody: true,
      drawer: useRail ? null : _buildDrawer(context),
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
          ],
        ),
      ),
      bottomNavigationBar: useRail ? null : _buildBottomBar(colorScheme),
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

  Drawer _buildDrawer(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            UserAccountsDrawerHeader(
              accountName: Text(
                'Amelia Harper',
                style: textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
              accountEmail: const Text('amelia.harper@homigoe.app'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: theme.colorScheme.primary,
                child: Text(
                  'A',
                  style: textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    theme.colorScheme.primary,
                    theme.colorScheme.primaryContainer,
                  ],
                ),
              ),
            ),
            _DrawerTile(
              icon: Icons.home_outlined,
              label: 'Home',
              onTap: () => _navigateFromDrawer(context, 0),
            ),
            _DrawerTile(
              icon: Icons.search_outlined,
              label: 'Discover services',
              onTap: () => _navigateFromDrawer(context, 1),
            ),
            _DrawerTile(
              icon: Icons.event_note_outlined,
              label: 'My bookings',
              onTap: () => _navigateFromDrawer(context, 2),
            ),
            _DrawerTile(
              icon: Icons.schedule_outlined,
              label: 'Your activity',
              onTap: () => _navigateFromDrawer(context, 3),
            ),
            _DrawerTile(
              icon: Icons.person_outline,
              label: 'Profile & settings',
              onTap: () => _openProfileFromDrawer(context),
            ),
            const Divider(),
            _DrawerTile(
              icon: Icons.support_agent_outlined,
              label: 'Help centre',
              onTap: () => _openHelpCenter(context),
            ),
            _DrawerTile(
              icon: Icons.policy_outlined,
              label: 'Policies & privacy',
              onTap: () => _showInfo(context, 'Policies & privacy details are available in-app during booking.'),
            ),
            _DrawerTile(
              icon: Icons.feedback_outlined,
              label: 'Send feedback',
              onTap: () => _showInfo(context, 'Feedback is handled via support@homigoe.com.'),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateFromDrawer(BuildContext context, int index) {
    Navigator.of(context).pop();
    if (!context.mounted) return;
    _handleNavigationChange(index);
  }

  Future<void> _openProfileFromDrawer(BuildContext context) async {
    Navigator.of(context).pop();
    if (!context.mounted) return;
    await HomigoeHaptics.selectionChanged();
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const ProfilePage(),
      ),
    );
  }

  Future<void> _openHelpCenter(BuildContext context) async {
    await Navigator.of(context).maybePop();
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HelpCenterScreen()),
    );
  }

  Future<void> _showInfo(BuildContext context, String message) async {
    await Navigator.of(context).maybePop();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: onTap,
    );
  }
}

