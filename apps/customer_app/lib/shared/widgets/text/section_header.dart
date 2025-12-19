import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final VoidCallback? onAction;
  final String? actionLabel;
  final IconData? actionIcon;
  final Color? color;

  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.onAction,
    this.actionLabel,
    this.actionIcon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = color ?? theme.colorScheme.primary;

    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: primaryColor),
          const SizedBox(width: 8),
        ],
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
            letterSpacing: -0.3,
          ),
        ),
        const Spacer(),
        if (onAction != null)
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            )
          else if (actionIcon != null)
            IconButton(
              icon: Icon(actionIcon, size: 20),
              onPressed: onAction,
              color: primaryColor,
              tooltip: 'Edit', // Could make generic
            ),
      ],
    );
  }
}
