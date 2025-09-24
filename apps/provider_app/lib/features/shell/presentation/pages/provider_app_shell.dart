import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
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
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        height: 70,
        indicatorColor: AppColors.primary.withValues(alpha: 0.1),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: 'Dashboard',
            tooltip: 'Dashboard',
          ),
          NavigationDestination(
            icon: const Icon(Icons.work_outline),
            selectedIcon: const Icon(Icons.work),
            label: 'Jobs',
            tooltip: 'Jobs',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: 'Profile',
            tooltip: 'Profile',
          ),
        ],
      ),
    );
  }
}
