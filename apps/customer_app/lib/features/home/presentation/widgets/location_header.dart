import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/location_provider.dart';
import '../../../location/presentation/pages/location_loading_screen.dart';

/// A widget that displays the user's current location at the top of the HomePage.
/// 
/// Shows "Delivering to:" label followed by the bolded address from the
/// location StateProvider. Allows users to update their location by tapping.
class LocationHeader extends ConsumerWidget {
  const LocationHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final address = ref.watch(currentAddressProvider);

    // Format address for display
    final displayAddress = address.isEmpty || address == 'Location not available'
        ? 'Tap to set location'
        : _formatAddressForDisplay(address);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _updateLocation(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.location_on,
            color: colorScheme.primary,
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Delivering to',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayAddress,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
        ],
      ),
    );
  }

  /// Format address to show city/area for compact display
  String _formatAddressForDisplay(String fullAddress) {
    final parts = fullAddress.split(', ');
    
    // Try to get city or main area (usually 2nd or 3rd part)
    if (parts.length >= 3) {
      // Show neighborhood/area and city
      return '${parts[1]}, ${parts[2]}';
    } else if (parts.length == 2) {
      return parts.join(', ');
    } else if (parts.isNotEmpty) {
      return parts[0];
    }
    
    return fullAddress;
  }

  /// Navigate to location update screen
  void _updateLocation(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LocationLoadingScreen(),
      ),
    );
  }
}
