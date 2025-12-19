import 'package:flutter/material.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;

import '../../../jobs/presentation/pages/my_jobs_screen.dart';
import '../../../earnings/presentation/pages/earnings_page.dart';
import '../../../jobs/presentation/pages/provider_history_page.dart';
import '../../../profile/presentation/pages/provider_profile_tab.dart';
import '../controllers/provider_shell_controller.dart';

/// Provider bottom navigation shell to surface all core areas with a Material 3 NavigationBar.
class ProviderAppShell extends StatefulWidget {
  const ProviderAppShell({super.key});

  @override
  State<ProviderAppShell> createState() => _ProviderAppShellState();
}

class _ProviderAppShellState extends State<ProviderAppShell> {
  late final List<Widget> _pages;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize current index from controller if available, otherwise 0.
    _currentIndex = ProviderShellController.tabIndex.value;
    
    // Listen to external controller changes
    ProviderShellController.tabIndex.addListener(_handleExternalTabChange);

    _pages = const [
      MyJobsScreen(),
      EarningsPage(),
      ProviderHistoryPage(),
      ProviderProfileTab(),
    ];
  }

  void _handleExternalTabChange() {
    final int index = ProviderShellController.tabIndex.value;
    if (index != _currentIndex && index >= 0 && index < _pages.length) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  void dispose() {
    ProviderShellController.tabIndex.removeListener(_handleExternalTabChange);
    super.dispose();
  }
  
  void _onDestinationSelected(int index) async {
    if (_currentIndex == index) return;
    
    await HomigoeHaptics.selectionChanged();
    
    setState(() {
      _currentIndex = index;
    });
    
    // Sync back to controller
     ProviderShellController.tabIndex.value = index;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontSize: 12, 
                fontWeight: FontWeight.w600,
              );
            }
            return const TextStyle(
              fontSize: 12, 
              fontWeight: FontWeight.w500,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onDestinationSelected,
          backgroundColor: colorScheme.surface,
          indicatorColor: colorScheme.primaryContainer,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.2),
          surfaceTintColor: Colors.transparent, 
          // height: 65, // Optional: adjust if needed, M3 default is usually fine (80)
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.work_outline_rounded),
              selectedIcon: Icon(Icons.work_rounded),
              label: 'Jobs',
            ),
            NavigationDestination(
              icon: Icon(Icons.currency_rupee_outlined),
              selectedIcon: Icon(Icons.currency_rupee_rounded),
              label: 'Earnings',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_rounded),
              selectedIcon: Icon(Icons.history_toggle_off_rounded),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
