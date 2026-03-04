import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../home/presentation/pages/home_page.dart';
import '../../../bookings/presentation/pages/my_bookings_page.dart';


import '../../../../shared/widgets/glass_bottom_bar.dart';
import '../../../../shared/widgets/global_overlay_lane.dart';

import '../../../location/services/location_service.dart';
import '../../../../shared/providers/location_provider.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../auth/domain/app_user.dart';
import '../../../reviews/presentation/widgets/review_prompt_manager.dart';
import 'package:customer_app/shared/theme/theme.dart';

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
      label: 'History',
      icon: Icons.history_toggle_off,
      selectedIcon: Icons.history,
    ),


  ];

  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  int _currentIndex = 0;
  ProviderSubscription<AuthState>? _authSubscription;

  bool _showFloatingUi = true;

  List<Widget> get _pages => <Widget>[
        HomePage(key: PageStorageKey<String>('home')),
        MyBookingsPage(key: PageStorageKey<String>('history')),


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


    final bool useRail = MediaQuery.of(context).size.width > 600;
    final bool keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    final double bottomInset = MediaQuery.of(context).padding.bottom;
    final bool showBottomNav = !useRail && !keyboardVisible;

    final bool showLanePill = _showFloatingUi && !keyboardVisible;

    final double cartBottomOffset = useRail
        ? bottomInset + 16
        : bottomInset + 16 + 70 + 12; // above GlassBottomBar (70) + bottom padding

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
          backgroundColor: colorScheme.surfaceContainerLowest,
          body: Stack(
            children: [
              SafeArea(
                top: false,
                child: NotificationListener<UserScrollNotification>(
                  onNotification: (notification) {
                    // Hide on scroll-down, show on scroll-up.
                    final shouldShow =
                        notification.direction != ScrollDirection.reverse;
                    if (shouldShow != _showFloatingUi) {
                      setState(() => _showFloatingUi = shouldShow);
                    }
                    return false;
                  },
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: <Widget>[
                            if (useRail) _buildRail(colorScheme),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () {
                                  FocusScope.of(context).unfocus();
                                },
                                child: PageStorage(
                                  bucket: _pageStorageBucket,
                                  child: IndexedStack(
                                    index: _currentIndex,
                                    children: _pages,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Shared pill lane: show either Activity OR Cart (activity wins).
              if (showLanePill)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: cartBottomOffset,
                  child: _FloatingVisibility(
                    visible: _showFloatingUi,
                    child: const GlobalOverlayLane(),
                  ),
                ),

              // Floating glass bottom navigation (no fixed strip).
              if (showBottomNav)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _FloatingVisibility(
                    visible: _showFloatingUi,
                    child: _buildBottomBar(colorScheme),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: null,
        ),
      ),
    );
  }

  Widget _buildBottomBar(ColorScheme colorScheme) {
    return GlassBottomBar(
      selectedIndex: _currentIndex,
      onDestinationSelected: _handleNavigationChange,
      backgroundColor: colorScheme.surface.withValues(alpha: 0.8), // Glassy background
      destinations: _destinations
          .map(
            (destination) => GlassNavigationDestination(
              icon: destination.icon,
              selectedIcon: destination.selectedIcon,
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

class _FloatingVisibility extends StatelessWidget {
  const _FloatingVisibility({
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        offset: visible ? Offset.zero : const Offset(0, 0.18),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          opacity: visible ? 1 : 0,
          child: child,
        ),
      ),
    );
  }
}

