import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  late final List<Widget> _tabRoots;
  late final List<GlobalKey<NavigatorState>> _navigatorKeys;
  int _currentIndex = 0;

  double _overlayBottomInset(BuildContext context, {required bool useRail}) {
    // GlassBottomBar: default visual height is ~70 with a bottom margin of 16.
    // Body uses extendBody=true, so we must manually lift overlays above the bar.
    final bottomSafe = MediaQuery.of(context).padding.bottom;
    if (useRail) {
      return bottomSafe + DesignTokens.spacing16;
    }
    return bottomSafe + 70.0 + 16.0 + DesignTokens.spacing12;
  }

  @override
  void initState() {
    super.initState();
    // Initialize current index from controller if available, otherwise 0.
    _currentIndex = ProviderShellController.tabIndex.value;
    
    // Listen to external controller changes
    ProviderShellController.tabIndex.addListener(_handleExternalTabChange);

    _tabRoots = const [
      ProviderDashboardPage(),
      ProviderEarningsPage(),
      ProviderShiftsPage(),
      ProviderNotificationsPage(),
      ProviderMorePage(),
    ];

    _navigatorKeys = List<GlobalKey<NavigatorState>>.generate(
      _tabRoots.length,
      (_) => GlobalKey<NavigatorState>(),
      growable: false,
    );
  }

  void _handleExternalTabChange() {
    final int index = ProviderShellController.tabIndex.value;
    if (index != _currentIndex && index >= 0 && index < _tabRoots.length) {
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
    if (_currentIndex == index) {
      // Swiggy-like behavior: reselecting the active tab returns to its root.
      final NavigatorState? nav = _navigatorKeys[index].currentState;
      nav?.popUntil((route) => route.isFirst);
      return;
    }
    
    await HomigoeHaptics.selectionChanged();
    
    setState(() {
      _currentIndex = index;
    });
    
    // Sync back to controller
     ProviderShellController.tabIndex.value = index;
  }

  Widget _buildOffstageNavigator(int index) {
    return Offstage(
      offstage: _currentIndex != index,
      child: TickerMode(
        enabled: _currentIndex == index,
        child: Navigator(
          key: _navigatorKeys[index],
          onGenerateRoute: (settings) {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => _tabRoots[index],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRail(ColorScheme colorScheme) {
    return NavigationRail(
      selectedIndex: _currentIndex,
      onDestinationSelected: _onDestinationSelected,
      labelType: NavigationRailLabelType.selected,
      backgroundColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: Text('Home'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          selectedIcon: Icon(Icons.account_balance_wallet_rounded),
          label: Text('Earnings'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.calendar_month_outlined),
          selectedIcon: Icon(Icons.calendar_month_rounded),
          label: Text('Shifts'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.notifications_outlined),
          selectedIcon: Icon(Icons.notifications_rounded),
          label: Text('Alerts'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.grid_view_outlined),
          selectedIcon: Icon(Icons.grid_view_rounded),
          label: Text('More'),
        ),
      ],
    );
  }

  Future<bool> _handleSystemBack() async {
    final NavigatorState? currentNavigator =
        _navigatorKeys[_currentIndex].currentState;
    if (currentNavigator != null && currentNavigator.canPop()) {
      currentNavigator.pop();
      return false;
    }

    if (_currentIndex != 0) {
      setState(() {
        _currentIndex = 0;
      });
      ProviderShellController.tabIndex.value = 0;
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool useRail = MediaQuery.of(context).size.width >= 1000;
    final bool keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final bool allowExit = await _handleSystemBack();
        if (!allowExit) return;

        // On Android, explicitly close the app when at root.
        // On web/desktop, this will typically no-op.
        try {
          SystemNavigator.pop();
        } catch (_) {
          // Ignore
        }
      },
      child: Scaffold(
        backgroundColor: DesignTokens.background,
        extendBody: true,
        body: Row(
          children: [
            if (useRail) _buildRail(colorScheme),
            Expanded(
              child: Stack(
                children: [
                  for (int i = 0; i < _tabRoots.length; i++) _buildOffstageNavigator(i),
                  if (!keyboardVisible)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: _overlayBottomInset(context, useRail: useRail),
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: DesignTokens.spacing16),
                        child: ProviderActivityPill(),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: useRail
            ? null
            : GlassBottomBar(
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
      ),
    );
  }
}
