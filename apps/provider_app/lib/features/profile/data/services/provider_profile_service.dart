import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/provider_profile.dart';

/// Demo service for managing provider profiles (without Firebase dependencies)
class ProviderProfileService {
  static final ProviderProfileService _instance = ProviderProfileService._internal();
  factory ProviderProfileService() => _instance;
  ProviderProfileService._internal() {
    // Seed the stream with initial value from storage
    _seedFromStorage();
  }

  // For demo purposes - in-memory storage
  ProviderProfile? _cachedProfile;
  final _controller = StreamController<ProviderProfile?>.broadcast();
  static const _prefsKey = 'provider_profile';

  Future<void> _seedFromStorage() async {
    final profile = await _loadFromPrefs();
    if (profile != null) {
      _cachedProfile = profile;
      _controller.add(profile);
    } else {
      // Seed with demo profile
      _cachedProfile = demoProviderProfile;
      _controller.add(_cachedProfile);
    }
  }

  Future<ProviderProfile?> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_prefsKey);
      if (jsonStr == null) return null;
      final map = json.decode(jsonStr) as Map<String, dynamic>;
      return ProviderProfile.fromJson(map);
    } catch (e) {
      debugPrint('Error loading profile from prefs: $e');
      return null;
    }
  }

  Future<void> _saveToPrefs(ProviderProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, json.encode(profile.toJson()));
    } catch (e) {
      debugPrint('Error saving profile to prefs: $e');
    }
  }

  Future<void> _clearFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
    } catch (e) {
      debugPrint('Error clearing profile from prefs: $e');
    }
  }

  /// Get current provider profile
  Future<ProviderProfile?> getCurrentProfile() async {
    try {
      // Return cached profile if present
      if (_cachedProfile != null) {
        return _cachedProfile;
      }
      // Try loading from local storage
      final stored = await _loadFromPrefs();
      if (stored != null) {
        _cachedProfile = stored;
        return stored;
      }
      // Fallback to demo profile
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
      // Persist and notify
      await _saveToPrefs(updatedProfile);
      _controller.add(updatedProfile);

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
      await _saveToPrefs(updatedProfile);
      _controller.add(updatedProfile);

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
        await _saveToPrefs(updatedProfile);
        _controller.add(updatedProfile);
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
    _clearFromPrefs();
    _controller.add(null);
  }

  /// Get profile stream for real-time updates
  /// Each new subscriber first receives the latest cached/stored value, then subsequent updates.
  Stream<ProviderProfile?> getProfileStream() async* {
    yield _cachedProfile ?? await getCurrentProfile();
    yield* _controller.stream;
  }
}