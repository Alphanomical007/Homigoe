import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import 'navigation/glass_bottom_bar.dart';

/// Interactive navigation indicator with smooth animations
class InteractiveNavIndicator extends StatefulWidget {
  final int selectedIndex;
  final int itemCount;
  final Duration animationDuration;
  final Color activeColor;
  final Color inactiveColor;

  const InteractiveNavIndicator({
    super.key,
    required this.selectedIndex,
    required this.itemCount,
    this.animationDuration = const Duration(milliseconds: 300),
    this.activeColor = AppColors.primary,
    this.inactiveColor = const Color(0xFFE0E0E0),
  });

  @override
  State<InteractiveNavIndicator> createState() => _InteractiveNavIndicatorState();
}

class _InteractiveNavIndicatorState extends State<InteractiveNavIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(InteractiveNavIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotSize = 8.0;
    final spacing = 12.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.itemCount, (index) {
        return AnimatedContainer(
          duration: widget.animationDuration,
          margin: EdgeInsets.symmetric(horizontal: spacing / 2),
          width: index == widget.selectedIndex ? 24 : dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            color: index == widget.selectedIndex
                ? widget.activeColor
                : widget.inactiveColor,
            borderRadius: BorderRadius.circular(dotSize / 2),
          ),
        );
      }),
    );
  }
}

/// Enhanced home shell with smooth page transitions and interactive elements
class InteractiveHomeShell extends ConsumerStatefulWidget {
  final List<Widget> pages;
  final List<String> titles;
  final List<IconData> icons;
  final Color? primaryColor;
  final Duration pageTransitionDuration;

  const InteractiveHomeShell({
    super.key,
    required this.pages,
    required this.titles,
    required this.icons,
    this.primaryColor,
    this.pageTransitionDuration = const Duration(milliseconds: 400),
  })  : assert(pages.length == titles.length),
        assert(titles.length == icons.length);

  @override
  ConsumerState<InteractiveHomeShell> createState() => _InteractiveHomeShellState();
}

class _InteractiveHomeShellState extends ConsumerState<InteractiveHomeShell>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _fadeController;
  int _currentIndex = 0;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fadeController = AnimationController(
      duration: widget.pageTransitionDuration,
      vsync: this,
    );

    _fadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
        );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onNavTapped(int index) {
    if (index != _currentIndex) {
      _fadeController.forward(from: 0.0);
      _pageController.animateToPage(
        index,
        duration: widget.pageTransitionDuration,
        curve: Curves.easeInOut,
      );
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.primaryColor ?? AppColors.primary;

    return Scaffold(

      extendBody: true, // Crucial for glass effect
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) {
            setState(() => _currentIndex = index);
          },
          children: widget.pages,
        ),
      ),
      bottomNavigationBar: GlassBottomBar(
        selectedIndex: _currentIndex,
        items: List.generate(widget.pages.length, (index) {
          return GlassBottomBarItem(
            icon: widget.icons[index],
            label: widget.titles[index],
          );
        }),
        onTap: _onNavTapped,
        selectedItemColor: primaryColor,
      ),
    );
  }
}

/// Bottom navigation bar extension widget
extension BottomNavBuilder on List<Widget> {
  /// Creates bottom navigation items with smooth animations
  List<BottomNavigationBarItem> toNavigationItems(
    List<IconData> icons,
    List<String> labels, {
    required Color activeColor,
    Color inactiveColor = const Color(0xFF999999),
  }) {
    assert(length == icons.length && icons.length == labels.length);

    return List.generate(
      length,
      (index) => BottomNavigationBarItem(
        icon: Icon(icons[index]),
        activeIcon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: activeColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icons[index]),
        ),
        label: labels[index],
      ),
    );
  }
}
