import 'package:flutter/material.dart';

/// Represents a single crumb in the breadcrumb trail.
class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap;

  const BreadcrumbItem({
    required this.label,
    this.onTap,
  });
}

/// Lightweight breadcrumb component used across the category pages.
class BreadcrumbNavigation extends StatelessWidget {
  final List<BreadcrumbItem> items;

  const BreadcrumbNavigation({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          _BreadcrumbChip(
            item: items[i],
            isLast: i == items.length - 1,
            colorScheme: colorScheme,
            textTheme: theme.textTheme,
          ),
          if (i != items.length - 1)
            Icon(
              Icons.chevron_right,
              size: 16,
              color: colorScheme.onSurface.withValues(alpha: 0.4),
            ),
        ],
      ],
    );
  }
}

class _BreadcrumbChip extends StatelessWidget {
  final BreadcrumbItem item;
  final bool isLast;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _BreadcrumbChip({
    required this.item,
    required this.isLast,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = isLast
        ? textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)
        : textTheme.bodySmall?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w500,
          );

    final child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Text(item.label, style: textStyle),
    );

    if (isLast || item.onTap == null) {
      return child;
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: item.onTap,
        child: child,
      ),
    );
  }
}
