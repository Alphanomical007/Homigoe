import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../main.dart' show kDemoMode;
import '../../domain/models/provider_profile.dart';
import '../../domain/models/provider_service_offering.dart';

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

  Future<ProviderProfile> _storeAndReturn(
    String cacheKey,
    ProviderProfile profile, {
    String? userCacheKey,
  }) async {
    _cachedProfile = profile;
    _cachedProviderId = cacheKey;
    await _cacheProfile(cacheKey, profile);
    if (userCacheKey != null &&
        userCacheKey.isNotEmpty &&
        userCacheKey != cacheKey) {
      await _cacheProfile(userCacheKey, profile);
    }
    return profile;
  }

  /// Returns the latest known provider profile, preferring cache before hitting Firestore.
  Future<ProviderProfile?> getCurrentProfile({
    String providerId = _defaultProviderId,
    String? userId,
  }) async {
    // DEMO MODE: Return demo profile immediately to prevent Firebase connection issues
    if (kDemoMode) {
      debugPrint(
        '🔧 ProviderProfileService: Demo mode detected, returning demo profile',
      );
      if (_cachedProfile == null) {
        final demo = ProviderProfile.demo();
        _cachedProfile = demo;
        _cachedProviderId = providerId;
      }
      return _cachedProfile;
    }

    String lookupId = providerId;
    if (lookupId == _defaultProviderId) {
      if (userId != null && userId.isNotEmpty) {
        lookupId = userId;
      } else if (_cachedProviderId != null) {
        lookupId = _cachedProviderId!;
      }
    }

    if (_cachedProfile != null) {
      final String cachedId = _cachedProfile!.id;
      if (_cachedProviderId == lookupId ||
          (userId != null && _cachedProviderId == userId) ||
          cachedId == lookupId ||
          (userId != null && cachedId == userId)) {
        return _cachedProfile;
      }
    }

    final cached = await _loadFromCache(lookupId);
    if (cached != null) {
      return _storeAndReturn(
        lookupId,
        cached,
        userCacheKey: userId,
      );
    }

    try {
      // Add timeout to prevent infinite hang if Firebase isn't ready
      // Fetch from 'users' collection where providers are stored with role='provider'
      debugPrint('🔍 ProviderProfileService: Fetching provider profile from users collection (id: $lookupId)');
      final doc = await _firestore
          .collection('users')
          .doc(lookupId)
          .get()
          .timeout(_operationTimeout);

      if (doc.exists && doc.data() != null) {
        debugPrint('✅ ProviderProfileService: Found provider profile in users collection');
        final profile = ProviderProfile.fromFirestore(doc);
        debugPrint('📦 Provider: ${profile.name} (${profile.email}) - Services: ${profile.services.length}');
        return _storeAndReturn(
          doc.id,
          profile,
          userCacheKey: userId,
        );
      } else {
        debugPrint('⚠️ ProviderProfileService: No profile found for id $lookupId');
      }
    } on TimeoutException catch (e) {
      debugPrint('⚠️  Firebase operation timed out: $e');
      debugPrint(
        '   Returning cached or demo profile to prevent infinite loop',
      );
    } catch (e, stack) {
      debugPrint('Error fetching profile for $lookupId: $e');
      debugPrintStack(stackTrace: stack);
    }

    final String fallbackKey = userId ?? lookupId;
    final ProviderProfile? resolved = await getProfileByUserId(fallbackKey);
    if (resolved != null) {
      return resolved;
    }

    if (_cachedProfile != null) {
      return _cachedProfile;
    }

    final demoProfile = ProviderProfile.demo();
    _cachedProfile = demoProfile;
    _cachedProviderId = fallbackKey;
    return demoProfile;
  }

  /// Resolve provider profile using the associated auth user identifier.
  Future<ProviderProfile?> getProfileByUserId(String userId) async {
    if (userId.isEmpty) {
      return null;
    }

    if (kDemoMode) {
      return getCurrentProfile(providerId: userId);
    }

    if (_cachedProfile != null) {
      final String cachedId = _cachedProfile!.id;
      if (cachedId == userId || _cachedProviderId == userId) {
        return _cachedProfile;
      }
    }

    final cached = await _loadFromCache(userId);
    if (cached != null) {
      return _storeAndReturn(
        cached.id,
        cached,
        userCacheKey: userId,
      );
    }

    try {
      // First try direct lookup by userId in users collection
      final docById = await _firestore
          .collection('users')
          .doc(userId)
          .get()
          .timeout(_operationTimeout);

      if (docById.exists && docById.data() != null) {
        final profile = ProviderProfile.fromFirestore(docById);
        return _storeAndReturn(
          docById.id,
          profile,
          userCacheKey: userId,
        );
      }

      // Fallback: query by role=provider if direct lookup fails
      final query = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'provider')
          .limit(1)
          .get()
          .timeout(_operationTimeout);

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        final profile = ProviderProfile.fromFirestore(doc);
        return _storeAndReturn(
          doc.id,
          profile,
          userCacheKey: userId,
        );
      }

    } on TimeoutException catch (e) {
      debugPrint(
        '⚠️  Firebase operation timed out resolving profile for user $userId: $e',
      );
    } catch (e, stack) {
      debugPrint('Error fetching profile for user $userId: $e');
      debugPrintStack(stackTrace: stack);
    }

    return _cachedProfile;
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
      // Watch 'users' collection where provider data is stored
      await for (final snapshot
          in _firestore.collection('users').doc(providerId).snapshots()) {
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
    String? bio,
    double? hourlyRate,
    List<ProviderServiceOffering>? serviceCatalog,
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
          serviceCatalog: serviceCatalog ?? const <ProviderServiceOffering>[],
          bio: bio,
          hourlyRate: hourlyRate,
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
      bio: bio ?? baseline.bio,
      hourlyRate: hourlyRate ?? baseline.hourlyRate,
      serviceCatalog: serviceCatalog ?? baseline.serviceCatalog,
      updatedAt: now,
    );

    try {
      final data = updated.toFirestoreMap(includeTimestamps: false)
        ..addAll({
          'id': providerId,
          'updatedAt': FieldValue.serverTimestamp(),
          if (existing == null) 'createdAt': FieldValue.serverTimestamp(),
          if (services != null) 'services': services,
          if (bio != null) 'bio': bio,
          if (hourlyRate != null) 'hourlyRate': hourlyRate,
          if (serviceCatalog != null)
            'serviceCatalog': serviceCatalog
                .map((ProviderServiceOffering e) {
                  final ProviderServiceOffering hydrated =
                      e.createdAt != null ? e : e.copyWith(createdAt: now);
                  final Map<String, dynamic> map =
                      hydrated.toFirestoreMap(includeTimestamp: false);
                  if (hydrated.createdAt != null) {
                    map['createdAt'] = hydrated.createdAt!.toIso8601String();
                  }
                  return map;
                })
                .toList(),
        });

      await _firestore
          .collection('users')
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

  Future<ProviderProfile?> addServiceOffering({
    String providerId = _defaultProviderId,
    required ProviderServiceOffering offering,
  }) async {
    if (kDemoMode) {
      final ProviderProfile demo = _cachedProfile ?? ProviderProfile.demo();
      final ProviderProfile updated = demo.copyWith(
        services: <String>{...demo.services, offering.name}.toList(),
        serviceCatalog: <ProviderServiceOffering>[...demo.serviceCatalog, offering],
        updatedAt: DateTime.now(),
      );
      _cachedProfile = updated;
      _cachedProviderId = providerId;
      await _cacheProfile(providerId, updated);
      return updated;
    }

    final DateTime now = DateTime.now();
    final ProviderServiceOffering withMeta = offering.copyWith(createdAt: now);

    try {
      final DocumentReference<Map<String, dynamic>> docRef =
          _firestore.collection('users').doc(providerId);

      await docRef.set(
        <String, dynamic>{
          'updatedAt': FieldValue.serverTimestamp(),
          'services': FieldValue.arrayUnion(<String>[withMeta.name]),
          'serviceCatalog': FieldValue.arrayUnion(<Map<String, dynamic>>[
            {
              ...withMeta.toFirestoreMap(includeTimestamp: false),
              'createdAt': FieldValue.serverTimestamp(),
            },
          ]),
        },
        SetOptions(merge: true),
      );

      final ProviderProfile? current = await getCurrentProfile(providerId: providerId);
      if (current == null) {
        return null;
      }

      final List<ProviderServiceOffering> catalog =
          <ProviderServiceOffering>[...current.serviceCatalog];
      catalog.removeWhere((ProviderServiceOffering e) => e.id == withMeta.id);
      catalog.add(withMeta);

      final ProviderProfile updated = current.copyWith(
        services: <String>{...current.services, withMeta.name}.toList(),
        serviceCatalog: catalog,
        updatedAt: now,
      );

      _cachedProfile = updated;
      _cachedProviderId = providerId;
      await _cacheProfile(providerId, updated);
      return updated;
    } on TimeoutException catch (e) {
      debugPrint('⚠️  Firebase operation timed out while adding service: $e');
    } on FirebaseException catch (e, stack) {
      debugPrint('Firebase error while adding provider service: ${e.code}');
      debugPrintStack(stackTrace: stack);
    } catch (e, stack) {
      debugPrint('Unexpected error while adding provider service: $e');
      debugPrintStack(stackTrace: stack);
    }

    return null;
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
          .collection('users')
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
