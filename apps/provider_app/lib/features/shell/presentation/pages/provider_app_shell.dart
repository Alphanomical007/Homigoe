import 'package:flutter/cupertino.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;

import '../../../dashboard/presentation/pages/provider_dashboard_page.dart';
import '../../../jobs/presentation/pages/my_jobs_screen.dart';
import '../../../jobs/presentation/pages/job_requests_page.dart';
import '../../../profile/presentation/pages/provider_profile_tab.dart';
import '../controllers/provider_shell_controller.dart';

/// Provider bottom navigation shell to surface all core areas with a Cupertino tab scaffold.
class ProviderAppShell extends StatefulWidget {
  const ProviderAppShell({super.key});

  @override
  State<ProviderAppShell> createState() => _ProviderAppShellState();
}

class _ProviderAppShellState extends State<ProviderAppShell> {
  late final CupertinoTabController _controller;
  late final List<WidgetBuilder> _tabs;

  @override
  void initState() {
    super.initState();
    _controller = CupertinoTabController(initialIndex: ProviderShellController.tabIndex.value);
    _controller.addListener(_handleInternalTabChange);

    _tabs = [
      (_) => const ProviderDashboardPage(),
      (_) => const MyJobsScreen(),
      (_) => const JobRequestsPage(),
      (_) => const ProviderProfileTab(),
    ];

    ProviderShellController.tabIndex.addListener(_handleExternalTabChange);
  }

  void _handleInternalTabChange() {
    final int index = _controller.index;
    if (ProviderShellController.tabIndex.value != index) {
      ProviderShellController.tabIndex.value = index;
    }
  }

  void _handleExternalTabChange() {
    final int index = ProviderShellController.tabIndex.value;
    if (index != _controller.index && index >= 0 && index < _tabs.length) {
      _controller.index = index;
    }
  }

  @override
  void dispose() {
    ProviderShellController.tabIndex.removeListener(_handleExternalTabChange);
    _controller.removeListener(_handleInternalTabChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CupertinoThemeData theme = CupertinoTheme.of(context);

    return CupertinoPageScaffold(
      child: Column(
        children: [

          Expanded(
            child: CupertinoTabScaffold(
              controller: _controller,
              tabBar: CupertinoTabBar(
                backgroundColor: theme.barBackgroundColor.withValues(alpha: 0.92),
                activeColor: theme.primaryColor,
                inactiveColor: CupertinoColors.systemGrey,
                onTap: (int index) async {
                  if (_controller.index != index) {
                    await HomigoeHaptics.selectionChanged();
                  }
                  ProviderShellController.tabIndex.value = index;
                  _controller.index = index;
                },
                items: const <BottomNavigationBarItem>[
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.square_grid_2x2),
                    activeIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.briefcase),
                    activeIcon: Icon(CupertinoIcons.briefcase_fill),
                    label: 'Jobs',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.tray_arrow_down),
                    activeIcon: Icon(CupertinoIcons.tray_arrow_down_fill),
                    label: 'Requests',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.person_crop_circle),
                    activeIcon: Icon(CupertinoIcons.person_crop_circle_fill),
                    label: 'Profile',
                  ),
                ],
              ),
              tabBuilder: (BuildContext context, int index) {
                return SafeArea(
                  top: false,
                  bottom: false,
                  child: CupertinoTabView(
                    builder: _tabs[index],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
