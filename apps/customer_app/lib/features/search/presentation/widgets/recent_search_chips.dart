import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/search_interaction_tracker.dart';

class RecentSearchChips extends ConsumerWidget {
  const RecentSearchChips({super.key, this.onTap});

  final void Function(SearchInteractionEntry entry)? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interactionState = ref.watch(searchInteractionTrackerProvider);
    final theme = Theme.of(context);
    final recent = interactionState.recentEntries.take(8).toList(growable: false);

    if (recent.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent picks',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: recent
              .map(
                (entry) => _RecentChip(
                  label: entry.label,
                  type: entry.type,
                  count: entry.count,
                  onTap: onTap != null ? () => onTap!(entry) : null,
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _RecentChip extends StatelessWidget {
  const _RecentChip({
    required this.label,
    required this.type,
    required this.count,
    this.onTap,
  });

  final String label;
  final SearchInteractionType type;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final icon = switch (type) {
      SearchInteractionType.mainCategory => Icons.category_outlined,
      SearchInteractionType.subCategory => Icons.grid_view_rounded,
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.secondary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: colorScheme.secondary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (count > 1) ...[
                  const SizedBox(width: 6),
                  Text(
                    '×$count',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
