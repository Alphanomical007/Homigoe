import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Manages current navigation page index with Riverpod
final currentNavIndexProvider = StateProvider<int>((ref) => 0);

/// Navigation item definition for provider app
class NavItem {
  final String label;
  final IconData icon;
  final String semanticsLabel;
  final int index;

  const NavItem({
    required this.label,
    required this.icon,
    required this.semanticsLabel,
    required this.index,
  });
}

/// Enhanced provider navigation shell with smooth page transitions
/// Displays 5 main sections: Home, Services, Schedule, Earnings, Profile
class ProviderNavigationShell extends ConsumerWidget {
  /// List of 5 pages to display based on navigation selection
  final List<Widget> pages;

  /// Callback when nav item is selected
  final ValueChanged<int>? onNavItemSelected;

  // Navigation items for provider app
  static const List<NavItem> navItems = [
    NavItem(
      label: 'Home',
      icon: Icons.home_rounded,
      semanticsLabel: 'Home dashboard',
      index: 0,
    ),
    NavItem(
      label: 'Services',
      icon: Icons.business_rounded,
      semanticsLabel: 'Manage services',
      index: 1,
    ),
    NavItem(
      label: 'Schedule',
      icon: Icons.calendar_today_rounded,
      semanticsLabel: 'View schedule',
      index: 2,
    ),
    NavItem(
      label: 'Earnings',
      icon: Icons.currency_rupee_rounded,
      semanticsLabel: 'View earnings',
      index: 3,
    ),
    NavItem(
      label: 'Profile',
      icon: Icons.person_rounded,
      semanticsLabel: 'Profile settings',
      index: 4,
    ),
  ];

  const ProviderNavigationShell({
    required this.pages,
    this.onNavItemSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentNavIndexProvider);


    return Scaffold(
      body: Semantics(
        label: 'Provider app main content - ${navItems[currentIndex].semanticsLabel}',
        child: _buildPageTransition(currentIndex),
      ),
      bottomNavigationBar: Semantics(
        label: 'Navigation bar - Page ${currentIndex + 1} of ${navItems.length}',
        button: false,
        child: Container(
          decoration: BoxDecoration(
            boxShadow: DesignTokens.shadowSm,
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: currentIndex,
            backgroundColor: DesignTokens.surface,
            elevation: 0,
            items: navItems
                .map((item) => BottomNavigationBarItem(
                      icon: Semantics(
                        label: item.semanticsLabel,
                        enabled: true,
                        child: Icon(item.icon),
                      ),
                      label: item.label,
                    ))
                .toList(),
            onTap: (index) {
              ref.read(currentNavIndexProvider.notifier).state = index;
              onNavItemSelected?.call(index);
            },
          ),
        ),
      ),
    );
  }

  /// Build page transition with fade + scale animation (400ms)
  Widget _buildPageTransition(int currentIndex) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            ),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(currentIndex),
        child: pages[currentIndex],
      ),
    );
  }
}

/// Optional custom navigation tab widget with advanced animations
class EnhancedNavTab extends StatelessWidget {
  final NavItem item;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;

  const EnhancedNavTab({
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.activeColor,
    required this.inactiveColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      label: item.semanticsLabel,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.spacing16,
              vertical: DesignTokens.spacing8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: isActive ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Text(
                    item.label,
                    style: isActive
                        ? DesignTokens.labelSmall.copyWith(
                            color: activeColor,
                            fontWeight: FontWeight.bold,
                          )
                        : DesignTokens.bodySmall.copyWith(
                            color: inactiveColor,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
