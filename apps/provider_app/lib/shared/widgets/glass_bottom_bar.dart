
import 'dart:ui';
import 'package:flutter/material.dart';

class GlassBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<GlassNavigationDestination> destinations;
  final double height;
  final double blur;
  final double borderRadius;
  final Color backgroundColor;

  const GlassBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    this.height = 70.0,
    this.blur = 8.0,
    this.borderRadius = 32.0,
    this.backgroundColor = const Color(0x33FFFFFF), // Translucent white by default
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final double bottomPadding = MediaQuery.of(context).padding.bottom;
    
    // Glassmorphism effect
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            constraints: BoxConstraints(minHeight: height + bottomPadding),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.10)
                    : Colors.white.withValues(alpha: 0.40),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: Container(
                  color: backgroundColor,
                  padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + bottomPadding),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: destinations.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      final bool isSelected = index == selectedIndex;

                      return Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => onDestinationSelected(index),
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                              decoration: isSelected
                                  ? BoxDecoration(
                                      color: theme.colorScheme.primary.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(20),
                                    )
                                  : null,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isSelected ? item.selectedIcon : item.icon,
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurface.withValues(alpha: 0.65),
                                    size: 24,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: isSelected
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.onSurface.withValues(alpha: 0.65),
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassNavigationDestination {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const GlassNavigationDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}
