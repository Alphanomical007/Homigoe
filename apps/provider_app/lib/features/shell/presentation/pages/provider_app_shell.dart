import 'package:flutter/material.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../../../shared/theme/design_tokens.dart';

import '../../../dashboard/presentation/pages/provider_dashboard_page.dart';
import '../../../earnings/presentation/pages/provider_earnings_page.dart';
import '../../../shifts/presentation/pages/provider_shifts_page.dart';
import '../../../notifications/presentation/pages/provider_notifications_page.dart';
import '../../../settings/presentation/pages/provider_more_page.dart';
import '../controllers/provider_shell_controller.dart';

import '../../../../shared/widgets/glass_bottom_bar.dart';
import '../../../../shared/widgets/provider_activity_pill.dart';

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
      ProviderDashboardPage(),
      ProviderEarningsPage(),
      ProviderShiftsPage(),
      ProviderNotificationsPage(),
      ProviderMorePage(),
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
      backgroundColor: DesignTokens.background,
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          const ProviderActivityPill(),
        ],
      ),
      bottomNavigationBar: GlassBottomBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onDestinationSelected,
        backgroundColor: colorScheme.surface.withValues(alpha: 0.8),
        destinations: const [
          GlassNavigationDestination(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: 'Home',
          ),
           GlassNavigationDestination(
            icon: Icons.account_balance_wallet_outlined,
            selectedIcon: Icons.account_balance_wallet_rounded,
            label: 'Earnings',
          ),
          GlassNavigationDestination(
            icon: Icons.calendar_month_outlined,
            selectedIcon: Icons.calendar_month_rounded,
            label: 'Shifts',
          ),
          GlassNavigationDestination(
            icon: Icons.notifications_outlined,
            selectedIcon: Icons.notifications_rounded,
            label: 'Alerts',
          ),
          GlassNavigationDestination(
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view_rounded,
            label: 'More',
          ),
        ],
      ),
    );
  }
}
