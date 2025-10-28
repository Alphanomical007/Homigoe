import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../main_emulator.dart' show kDemoMode;
import '../../domain/models/provider_profile.dart';

/// Firestore-backed profile service with SharedPreferences caching for instant UI loads.
class ProviderProfileService {
  static final ProviderProfileService _instance =
      ProviderProfileService._internal();
  factory ProviderProfileService() => _instance;
  ProviderProfileService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Timeout for Firebase operations to prevent infinite loops
  static const Duration _operationTimeout = Duration(seconds: 5);

  ProviderProfile? _cachedProfile;
  String? _cachedProviderId;

  static const String _defaultProviderId = 'current_provider_id';

  static String _prefsKey(String providerId) => 'provider_profile_$providerId';

  /// Returns the latest known provider profile, preferring cache before hitting Firestore.
  Future<ProviderProfile?> getCurrentProfile({
    String providerId = _defaultProviderId,
  }) async {
    // DEMO MODE: Return demo profile immediately to prevent Firebase connection issues
    if (kDemoMode) {
      debugPrint(
        '🔧 ProviderProfileService: Demo mode detected, returning demo profile',
      );
      if (_cachedProfile == null) {
        _cachedProfile = ProviderProfile.demo();
        _cachedProviderId = providerId;
      }
      return _cachedProfile;
    }

    if (_cachedProviderId == providerId && _cachedProfile != null) {
      return _cachedProfile;
    }

    final cached = await _loadFromCache(providerId);
    if (cached != null) {
      _cachedProfile = cached;
      _cachedProviderId = providerId;
    }

    try {
      // Add timeout to prevent infinite hang if Firebase isn't ready
      final doc = await _firestore
          .collection('providers')
          .doc(providerId)
          .get()
          .timeout(_operationTimeout);

      if (doc.exists && doc.data() != null) {
        final profile = ProviderProfile.fromFirestore(doc);
        await _cacheProfile(providerId, profile);
        _cachedProfile = profile;
        _cachedProviderId = providerId;
        return profile;
      }
    } on TimeoutException catch (e) {
      debugPrint('⚠️  Firebase operation timed out: $e');
      debugPrint(
        '   Returning cached or demo profile to prevent infinite loop',
      );
    } catch (e, stack) {
      debugPrint('Error fetching profile for $providerId: $e');
      debugPrintStack(stackTrace: stack);
    }

    if (_cachedProfile != null) {
      return _cachedProfile;
    }

    final demoProfile = ProviderProfile.demo();
    _cachedProfile = demoProfile;
    _cachedProviderId = providerId;
    return demoProfile;
  }

  /// Stream profile updates, emitting cached data immediately followed by Firestore changes.
  Stream<ProviderProfile?> watchProfile({
    String providerId = _defaultProviderId,
  }) async* {
    // DEMO MODE: Return demo profile stream to prevent Firebase connection issues
    if (kDemoMode) {
      debugPrint(
        '🔧 ProviderProfileService: Demo mode - streaming demo profile',
      );
      final demo = ProviderProfile.demo();
      _cachedProfile = demo;
      _cachedProviderId = providerId;
      yield demo;
      return; // Don't try to connect to Firebase in demo mode
    }

    final cached = await _loadFromCache(providerId);
    if (cached != null) {
      yield cached;
    } else if (_cachedProfile == null) {
      final demo = ProviderProfile.demo();
      _cachedProfile = demo;
      _cachedProviderId = providerId;
      yield demo;
    }

    try {
      // Listen to Firestore with proper error handling
      await for (final snapshot
          in _firestore.collection('providers').doc(providerId).snapshots()) {
        if (!snapshot.exists || snapshot.data() == null) {
          yield _cachedProfile ?? ProviderProfile.demo();
          continue;
        }

        final profile = ProviderProfile.fromFirestore(snapshot);
        _cachedProfile = profile;
        _cachedProviderId = providerId;
        unawaited(_cacheProfile(providerId, profile));
        yield profile;
      }
    } on TimeoutException catch (e) {
      debugPrint('⚠️  Firebase stream operation timed out: $e');
      debugPrint('   Yielding cached or demo profile to prevent infinite loop');
      yield _cachedProfile ?? ProviderProfile.demo();
    } catch (e, stack) {
      debugPrint('⚠️  Error streaming profile for $providerId: $e');
      debugPrintStack(stackTrace: stack);
      // Yield cached or demo profile and stop stream to prevent infinite loop
      yield _cachedProfile ?? ProviderProfile.demo();
    }
  }

  /// Legacy accessor retained for existing callers.
  Stream<ProviderProfile?> getProfileStream({
    String providerId = _defaultProviderId,
  }) {
    return watchProfile(providerId: providerId);
  }

  /// Create or update the provider profile in Firestore and refresh the cache.
  Future<ProviderProfile?> updateProfile({
    String providerId = _defaultProviderId,
    String? name,
    String? phone,
    List<String>? services,
    String? address,
    String? email,
    String? profileImageUrl,
  }) async {
    // DEMO MODE: Update cached demo profile only, don't hit Firebase
    if (kDemoMode) {
      debugPrint(
        '🔧 ProviderProfileService: Demo mode - updating demo profile in cache only',
      );
      final now = DateTime.now();
      final existing = _cachedProfile ?? ProviderProfile.demo();

      final updated = existing.copyWith(
        name: name ?? existing.name,
        phone: phone ?? existing.phone,
        services: services ?? existing.services,
        address: address ?? existing.address,
        email: email ?? existing.email,
        profileImageUrl: profileImageUrl ?? existing.profileImageUrl,
        updatedAt: now,
      );

      _cachedProfile = updated;
      _cachedProviderId = providerId;
      await _cacheProfile(providerId, updated);
      return updated;
    }

    final now = DateTime.now();
    final existing = await getCurrentProfile(providerId: providerId);

    final baseline =
        existing ??
        ProviderProfile(
          id: providerId,
          name: name ?? '',
          profileImageUrl: profileImageUrl,
          email: email ?? '',
          phone: phone ?? '',
          services: services ?? const <String>[],
          rating: 0,
          totalJobs: 0,
          isOnline: false,
          address: address,
          createdAt: now,
          updatedAt: now,
        );

    final updated = baseline.copyWith(
      name: name ?? baseline.name,
      phone: phone ?? baseline.phone,
      services: services ?? baseline.services,
      address: address ?? baseline.address,
      email: email ?? baseline.email,
      profileImageUrl: profileImageUrl ?? baseline.profileImageUrl,
      updatedAt: now,
    );

    try {
      final data = updated.toFirestoreMap(includeTimestamps: false)
        ..addAll({
          'id': providerId,
          'updatedAt': FieldValue.serverTimestamp(),
          if (existing == null) 'createdAt': FieldValue.serverTimestamp(),
        });

      await _firestore
          .collection('providers')
          .doc(providerId)
          .set(data, SetOptions(merge: true))
          .timeout(_operationTimeout);

      _cachedProfile = updated;
      _cachedProviderId = providerId;
      await _cacheProfile(providerId, updated);
      return updated;
    } on TimeoutException catch (e) {
      debugPrint('⚠️  Firebase write operation timed out: $e');
      debugPrint(
        '   Profile update cached locally but may not sync to Firebase',
      );
      // Still cache locally so UI shows the update
      _cachedProfile = updated;
      _cachedProviderId = providerId;
      await _cacheProfile(providerId, updated);
      return updated;
    } catch (e, stack) {
      debugPrint('Error upserting profile for $providerId: $e');
      debugPrintStack(stackTrace: stack);
      return null;
    }
  }

  /// Toggle online/offline status with optimistic cache updates.
  Future<bool> updateOnlineStatus(
    bool isOnline, {
    String providerId = _defaultProviderId,
  }) async {
    // DEMO MODE: Update cached demo profile only
    if (kDemoMode) {
      debugPrint(
        '🔧 ProviderProfileService: Demo mode - updating online status in cache only',
      );
      if (_cachedProfile != null) {
        _cachedProfile = _cachedProfile!.copyWith(
          isOnline: isOnline,
          updatedAt: DateTime.now(),
        );
        await _cacheProfile(providerId, _cachedProfile!);
      }
      return true;
    }

    try {
      await _firestore
          .collection('providers')
          .doc(providerId)
          .set({
            'isOnline': isOnline,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .timeout(_operationTimeout);

      final profile = await getCurrentProfile(providerId: providerId);
      if (profile != null) {
        final updated = profile.copyWith(
          isOnline: isOnline,
          updatedAt: DateTime.now(),
        );
        _cachedProfile = updated;
        _cachedProviderId = providerId;
        await _cacheProfile(providerId, updated);
      }
      return true;
    } on TimeoutException catch (e) {
      debugPrint('⚠️  Firebase operation timed out updating online status: $e');
      return false;
    } catch (e, stack) {
      debugPrint('Failed to update online status: $e');
      debugPrintStack(stackTrace: stack);
      return false;
    }
  }

  /// Update only the profile image URL.
  Future<bool> updateProfileImage(
    String imageUrl, {
    String providerId = _defaultProviderId,
  }) async {
    final result = await updateProfile(
      providerId: providerId,
      profileImageUrl: imageUrl,
    );
    return result != null;
  }

  /// Clear cached data for the provider.
  Future<void> clearCache({String providerId = _defaultProviderId}) async {
    if (_cachedProviderId == providerId) {
      _cachedProfile = null;
      _cachedProviderId = null;
    }
    await _removeFromCache(providerId);
  }

  Future<ProviderProfile?> _loadFromCache(String providerId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_prefsKey(providerId));
      if (jsonStr == null) return null;
      final map = json.decode(jsonStr) as Map<String, dynamic>;
      return ProviderProfile.fromCacheJson(map);
    } catch (e, stack) {
      debugPrint('Error reading cached profile for $providerId: $e');
      debugPrintStack(stackTrace: stack);
      return null;
    }
  }

  Future<void> _cacheProfile(String providerId, ProviderProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey(providerId),
        json.encode(profile.toCacheJson()),
      );
    } catch (e, stack) {
      debugPrint('Error caching profile for $providerId: $e');
      debugPrintStack(stackTrace: stack);
    }
  }

  Future<void> _removeFromCache(String providerId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey(providerId));
    } catch (e, stack) {
      debugPrint('Error clearing cached profile for $providerId: $e');
      debugPrintStack(stackTrace: stack);
    }
  }
}
