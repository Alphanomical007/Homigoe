import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/data/services/provider_profile_service.dart';

/// Provider for managing the provider's online/offline status
final providerStatusProvider = StateNotifierProvider<ProviderStatusNotifier, bool>((ref) {
  return ProviderStatusNotifier();
});

/// Notifier that manages the provider's online/offline status
class ProviderStatusNotifier extends StateNotifier<bool> {
  ProviderStatusNotifier() : super(true); // Default to online

  final ProviderProfileService _profileService = ProviderProfileService();

  /// Update the online status
  Future<bool> updateStatus(bool isOnline) async {
    // Optimistically update the state
    state = isOnline;

    // Try to persist the change
    final success = await _profileService.updateOnlineStatus(isOnline);
    
    if (!success) {
      // Revert if the update failed
      state = !isOnline;
    }
    
    return success;
  }

  /// Initialize the status from the profile
  void initializeFromProfile(bool isOnline) {
    state = isOnline;
  }
}
