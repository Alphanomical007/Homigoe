import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/domain/models/saved_address.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

/// A card widget displaying a saved address with actions.
///
/// Shows the address label, full address details, and provides
/// buttons for editing, deleting, and setting as default.
class AddressCard extends ConsumerWidget {
  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
  });

  final SavedAddress address;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      address.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (address.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Default',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onEdit,
                      tooltip: 'Edit address',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmDeleteAddress(context, ref),
                      tooltip: 'Delete address',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              address.line1,
              style: theme.textTheme.bodyMedium,
            ),
            if (address.line2 != null && address.line2!.isNotEmpty) ...[
              Text(
                address.line2!,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            Text(
              '${address.city}, ${address.state} ${address.postalCode}',
              style: theme.textTheme.bodyMedium,
            ),
            Text(
              address.country,
              style: theme.textTheme.bodyMedium,
            ),
            if (!address.isDefault) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _setAsDefault(ref),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Set as Default'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(36),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAddress(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Address'),
        content: Text('Are you sure you want to delete "${address.label}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final notifier = ref.read(profileControllerProvider.notifier);
      await notifier.removeAddress(address.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${address.label} deleted'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _setAsDefault(WidgetRef ref) async {
    final notifier = ref.read(profileControllerProvider.notifier);
    await notifier.markAddressAsDefault(address.id);
  }
}
