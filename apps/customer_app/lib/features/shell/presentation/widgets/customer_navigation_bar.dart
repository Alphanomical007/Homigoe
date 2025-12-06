import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';

/// Enhanced bottom navigation bar with animated indicators
class CustomerNavigationBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;
  final Color? backgroundColor;
  final Color? indicatorColor;

  const CustomerNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    this.backgroundColor,
    this.indicatorColor,
  });

  @override
  State<CustomerNavigationBar> createState() => _CustomerNavigationBarState();
}

class _CustomerNavigationBarState extends State<CustomerNavigationBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              widget.destinations.length,
              (index) => Expanded(
                child: _buildNavItem(
                  theme,
                  widget.destinations[index],
                  index,
                  index == widget.selectedIndex,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    ThemeData theme,
    NavigationDestination destination,
    int index,
    bool isSelected,
  ) {
    final colorScheme = theme.colorScheme;
    // Extract icons from NavigationDestination widgets
    // This assumes the icon and selectedIcon are Icon widgets
    final Icon? iconWidget = destination.icon as Icon?;
    final Icon? selectedIconWidget = destination.selectedIcon as Icon?;
    
    final IconData iconData = iconWidget?.icon ?? Icons.error;
    final IconData activeIconData = selectedIconWidget?.icon ?? iconData;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          widget.onDestinationSelected(index);
          _controller.forward(from: 0.0);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  // Background container
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: isSelected ? 48 : 40,
                    height: isSelected ? 48 : 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? (widget.indicatorColor ?? colorScheme.primaryContainer).withValues(alpha: 0.5)
                          : Colors.transparent,
                    ),
                  ),

                  // Icon with scale animation
                  ScaleTransition(
                    scale: isSelected
                        ? Tween<double>(begin: 1.0, end: 1.1).animate(
                            CurvedAnimation(
                              parent: _controller,
                              curve: Curves.easeInOut,
                            ),
                          )
                        : AlwaysStoppedAnimation(1.0),
                    child: Icon(
                      isSelected ? activeIconData : iconData,
                      size: 24,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),

              // Label
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: (isSelected
                        ? theme.textTheme.labelSmall
                        : theme.textTheme.labelSmall)!
                    .copyWith(
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                  fontSize: isSelected ? 11 : 10,
                ),
                child: Text(destination.label),
              ),

              if (isSelected)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
