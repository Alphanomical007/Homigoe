import '../../domain/models/provider_profile.dart';
import 'package:flutter/foundation.dart';

/// Demo service for managing provider profiles (without Firebase dependencies)
class ProviderProfileService {
  static final ProviderProfileService _instance = ProviderProfileService._internal();
  factory ProviderProfileService() => _instance;
  ProviderProfileService._internal();

  // For demo purposes - in-memory storage
  ProviderProfile? _cachedProfile;

  /// Get current provider profile
  Future<ProviderProfile?> getCurrentProfile() async {
    try {
      // For demo mode, return cached profile or default demo profile
      if (_cachedProfile != null) {
        return _cachedProfile;
      }

      // Return demo profile for testing
      _cachedProfile = demoProviderProfile;
      return _cachedProfile;
      
    } catch (e) {
      debugPrint('Error getting profile: $e');
      return demoProviderProfile; // Fallback to demo
    }
  }

  /// Update provider profile
  Future<ProviderProfile?> updateProfile({
    String? name,
    String? phone,
    List<String>? services,
    String? address,
  }) async {
    try {
      final currentProfile = await getCurrentProfile();
      if (currentProfile == null) return null;

      final updatedProfile = currentProfile.copyWith(
        name: name ?? currentProfile.name,
        phone: phone ?? currentProfile.phone,
        services: services ?? currentProfile.services,
        address: address ?? currentProfile.address,
        updatedAt: DateTime.now(),
      );

      // Update cached profile
      _cachedProfile = updatedProfile;

      return updatedProfile;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return null;
    }
  }

  /// Update online/offline status
  Future<bool> updateOnlineStatus(bool isOnline) async {
    try {
      final currentProfile = await getCurrentProfile();
      if (currentProfile == null) return false;

      final updatedProfile = currentProfile.copyWith(
        isOnline: isOnline,
        updatedAt: DateTime.now(),
      );

      // Update cached profile
      _cachedProfile = updatedProfile;

      return true;
    } catch (e) {
      debugPrint('Error updating online status: $e');
      return false;
    }
  }

  /// Update profile image (demo version)
  Future<String?> updateProfileImage() async {
    try {
      // For demo mode, simulate image selection and return a new placeholder URL
      await Future.delayed(const Duration(seconds: 1)); // Simulate upload time
      
      const demoImageUrl = 'https://i.pravatar.cc/150?img=2';
      
      // Update profile with new image URL
      final currentProfile = await getCurrentProfile();
      if (currentProfile != null) {
        final updatedProfile = currentProfile.copyWith(
          profileImageUrl: demoImageUrl,
          updatedAt: DateTime.now(),
        );
        _cachedProfile = updatedProfile;
      }
      
      return demoImageUrl;
      
    } catch (e) {
      debugPrint('Error uploading profile image: $e');
      return null;
    }
  }

  /// Clear cached profile (for testing)
  void clearCache() {
    _cachedProfile = null;
  }

  /// Get profile stream for real-time updates
  Stream<ProviderProfile?> getProfileStream() {
    // For demo mode, return a simple stream
    return Stream.fromFuture(getCurrentProfile());
  }
}