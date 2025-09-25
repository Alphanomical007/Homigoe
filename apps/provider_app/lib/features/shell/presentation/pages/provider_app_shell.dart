import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../shared/theme/homigo_shadows.dart';
import '../../../../shared/theme/theme.dart' show HomigoHaptics;
import '../../../home/presentation/pages/provider_dashboard_screen.dart';
import '../../../jobs/presentation/pages/my_jobs_screen.dart';
import '../../../profile/presentation/pages/provider_profile_tab.dart';
import '../controllers/provider_shell_controller.dart';

/// Provider bottom navigation shell to surface all core areas
class ProviderAppShell extends StatefulWidget {
  const ProviderAppShell({super.key});

  @override
  State<ProviderAppShell> createState() => _ProviderAppShellState();
}

class _ProviderAppShellState extends State<ProviderAppShell> {
  int _currentIndex = 0;

  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = const [
      ProviderDashboardScreen(),
      MyJobsScreen(),
      ProviderProfileTab(),
    ];

    // Listen for external tab change requests
    ProviderShellController.tabIndex.addListener(() {
      final idx = ProviderShellController.tabIndex.value;
      if (idx != _currentIndex && idx >= 0 && idx < _tabs.length) {
        setState(() => _currentIndex = idx);
      }
    });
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
      indicatorColor: theme.colorScheme.primary.withValues(alpha: 0.1),
      selectedIndex: _currentIndex,
      onDestinationSelected: (i) async {
        if (_currentIndex != i) {
          await HomigoHaptics.selectionChanged();
        }
        setState(() => _currentIndex = i);
      },
      animationDuration: const Duration(milliseconds: 260),
      destinations: [
        NavigationDestination(
          icon: const Icon(CupertinoIcons.square_grid_2x2),
          selectedIcon: const Icon(CupertinoIcons.square_grid_2x2_fill),
          label: 'Dashboard',
          tooltip: 'Dashboard',
        ),
        NavigationDestination(
          icon: const Icon(CupertinoIcons.briefcase),
          selectedIcon: const Icon(CupertinoIcons.briefcase_fill),
          label: 'Jobs',
          tooltip: 'Jobs',
        ),
        NavigationDestination(
          icon: const Icon(CupertinoIcons.person_crop_circle),
          selectedIcon: const Icon(CupertinoIcons.person_crop_circle_fill),
          label: 'Profile',
          tooltip: 'Profile',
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
          key: ValueKey(_currentIndex),
          index: _currentIndex,
          children: _tabs,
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
