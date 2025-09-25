import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../shared/theme/homigo_shadows.dart';
import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../../bookings/presentation/pages/bookings_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../more/presentation/pages/more_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../search/presentation/pages/search_page.dart';

/// Main app shell with bottom navigation to expose core features
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = const [
    HomePage(),
    SearchPage(),
    BookingsPage(),
    ProfilePage(),
    MorePage(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shadows = theme.extension<HomigoShadows>()?.strong ??
        const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 28,
            offset: Offset(0, 18),
          ),
        ];

    final navigationBar = NavigationBar(
      backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.94),
      surfaceTintColor: Colors.transparent,
      indicatorColor: theme.colorScheme.primary.withValues(alpha: 0.12),
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) async {
        if (_selectedIndex != index) {
          await HomigoHaptics.selectionChanged();
        }
        _onItemTapped(index);
      },
      animationDuration: const Duration(milliseconds: 260),
      destinations: [
        NavigationDestination(
          icon: const Icon(CupertinoIcons.house),
          selectedIcon: const Icon(CupertinoIcons.house_fill),
          label: 'Home',
        ),
        NavigationDestination(
          icon: const Icon(CupertinoIcons.search),
          selectedIcon: const Icon(CupertinoIcons.search_circle_fill),
          label: 'Search',
        ),
        NavigationDestination(
          icon: const Icon(CupertinoIcons.calendar),
          selectedIcon: const Icon(CupertinoIcons.calendar_today),
          label: 'Bookings',
        ),
        NavigationDestination(
          icon: const Icon(CupertinoIcons.person_crop_circle),
          selectedIcon: const Icon(CupertinoIcons.person_crop_circle_fill),
          label: 'Profile',
        ),
        NavigationDestination(
          icon: const Icon(CupertinoIcons.square_grid_2x2),
          selectedIcon: const Icon(CupertinoIcons.square_grid_2x2_fill),
          label: 'More',
        ),
      ],
    );

    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeOut,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: IndexedStack(
          key: ValueKey(_selectedIndex),
          index: _selectedIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: shadows,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: navigationBar,
          ),
        ),
      ),
    );
  }
}
