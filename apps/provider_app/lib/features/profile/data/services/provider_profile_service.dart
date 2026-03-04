import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';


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

  static const Set<String> _canonicalServiceIds = <String>{
    'cleaning',
    'appliance',
    'electrician',
    'plumber',
    'carpentry',
    'painting',
    'beauty',
    'laundry',
    'moving',
    'auto-care',
    'food-delivery',
    'grocery',
    'medicine',
    'travel',
    'mobility',
    'entertainment',
  };

  static const Map<String, String> _serviceAliases = <String, String>{
    'appliance-repair': 'appliance',
    'appliance_repair': 'appliance',
    'ac_repair': 'appliance',
    'electrical': 'electrician',
    'plumbing': 'plumber',
    'home_cleaning': 'cleaning',
    'salon_at_home': 'beauty',
    'beauty_salon': 'beauty',
    'dry_cleaning': 'laundry',
    'packers_movers': 'moving',
    'car_wash': 'auto-care',
    'food': 'food-delivery',
    'takeaway': 'food-delivery',
    'insta_grocery': 'grocery',
    'pharmacy': 'medicine',
    'hotel_booking': 'travel',
    'taxi': 'mobility',
    'movie_tickets': 'entertainment',
  };

  static String _prefsKey(String providerId) => 'provider_profile_$providerId';

  String _normalizeServiceId(String rawValue) {
    final String normalized =
        rawValue.trim().toLowerCase().replaceAll(' ', '_');
    if (_canonicalServiceIds.contains(normalized)) {
      return normalized;
    }
    return _serviceAliases[normalized] ?? normalized;
  }

  List<String> _normalizeServiceIds(List<String> values) {
    return values
        .map(_normalizeServiceId)
        .where((String id) => _canonicalServiceIds.contains(id))
        .toSet()
        .toList();
  }

  String? _normalizeOptionalCategory(String? value) {
    final String? trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    final String normalized = _normalizeServiceId(trimmed);
    if (_canonicalServiceIds.contains(normalized)) {
      return normalized;
    }
    return trimmed;
  }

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

    return null;
  }

  /// Resolve provider profile using the associated auth user identifier.
  Future<ProviderProfile?> getProfileByUserId(String userId) async {
    if (userId.isEmpty) {
      return null;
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
    } on TimeoutException catch (e) {
      debugPrint(
        '⚠️  Firebase operation timed out resolving profile for user $userId: $e',
      );
    } catch (e, stack) {
      debugPrint('Error fetching profile for user $userId: $e');
      debugPrintStack(stackTrace: stack);
    }

    // If we can't resolve the specific user's profile, do not fall back to some other
    // provider's doc (that can make pages appear empty or show the wrong user's data).
    return null;
  }

  /// Stream profile updates, emitting cached data immediately followed by Firestore changes.
  Stream<ProviderProfile?> watchProfile({
    String providerId = _defaultProviderId,
  }) async* {


    final cached = await _loadFromCache(providerId);
    if (cached != null) {
      yield cached;
    } else if (_cachedProfile == null) {
      // Don't yield demo data
    }

    try {
      // Listen to Firestore with proper error handling
      // Watch 'users' collection where provider data is stored
      await for (final snapshot
          in _firestore.collection('users').doc(providerId).snapshots()) {
        if (!snapshot.exists || snapshot.data() == null) {
          yield _cachedProfile;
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
      yield _cachedProfile;
    } catch (e, stack) {
      debugPrint('⚠️  Error streaming profile for $providerId: $e');
      debugPrintStack(stackTrace: stack);
      // Yield cached or demo profile and stop stream to prevent infinite loop
      yield _cachedProfile;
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
    double? latitude,
    double? longitude,
    String? geohash,
    String? email,
    String? profileImageUrl,
    String? bio,
    double? hourlyRate,
    List<ProviderServiceOffering>? serviceCatalog,
    String? businessName,
    String? businessRegistrationNumber,
    String? gstNumber,
    String? panNumber,
    String? bankAccountNumber,
    String? ifscCode,
    String? bankAccountHolderName,
    List<String>? certifications,
    int? experienceYears,
    String? language,
    bool? notificationsEnabled,
    bool? isOnline,
    String? workingRadius,
    Map<String, bool>? availability,
    DateTime? dateOfBirth,
    String? gender,
    String? alternatePhone,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? preferredPaymentMethod,
    bool? onboardingCompleted,
  }) async {


    final now = DateTime.now();

    // Normalize common "empty string" inputs so we don't overwrite existing values.
    final String? normalizedBankAccountNumber =
      (bankAccountNumber != null && bankAccountNumber.trim().isNotEmpty)
        ? bankAccountNumber.trim()
        : null;
    final String? normalizedIfscCode =
      (ifscCode != null && ifscCode.trim().isNotEmpty)
        ? ifscCode.trim().toUpperCase()
        : null;
    final String? normalizedBankAccountHolderName =
      (bankAccountHolderName != null &&
          bankAccountHolderName.trim().isNotEmpty)
        ? bankAccountHolderName.trim()
        : null;
    final existing = await getCurrentProfile(providerId: providerId);
    final List<String>? normalizedServices =
        services != null ? _normalizeServiceIds(services) : null;
    final List<ProviderServiceOffering>? normalizedCatalog = serviceCatalog
        ?.map((ProviderServiceOffering offering) {
          final String? normalizedCategory =
              _normalizeOptionalCategory(offering.category);
          return offering.copyWith(category: normalizedCategory);
        })
        .toList();

    final baseline =
        existing ??
        ProviderProfile(
          id: providerId,
          name: name ?? '',
          profileImageUrl: profileImageUrl,
          email: email ?? '',
          phone: phone ?? '',
          services: normalizedServices ?? const <String>[],
          serviceCatalog: normalizedCatalog ?? const <ProviderServiceOffering>[],
          bio: bio,
          hourlyRate: hourlyRate,
          rating: 0,
          totalJobs: 0,
          isOnline: false,
          address: address,
          latitude: latitude,
          longitude: longitude,
          geohash: geohash,
          createdAt: now,
          updatedAt: now,
        );

    final updated = baseline.copyWith(
      name: name ?? baseline.name,
      phone: phone ?? baseline.phone,
      services: normalizedServices ?? baseline.services,
      address: address ?? baseline.address,
      latitude: latitude ?? baseline.latitude,
      longitude: longitude ?? baseline.longitude,
      geohash: geohash ?? baseline.geohash,
      email: email ?? baseline.email,
      profileImageUrl: profileImageUrl ?? baseline.profileImageUrl,
      bio: bio ?? baseline.bio,
      hourlyRate: hourlyRate ?? baseline.hourlyRate,
      serviceCatalog: normalizedCatalog ?? baseline.serviceCatalog,
      businessName: businessName ?? baseline.businessName,
      businessRegistrationNumber: businessRegistrationNumber ?? baseline.businessRegistrationNumber,
      gstNumber: gstNumber ?? baseline.gstNumber,
      panNumber: panNumber ?? baseline.panNumber,
      bankAccountNumber: normalizedBankAccountNumber ?? baseline.bankAccountNumber,
      ifscCode: normalizedIfscCode ?? baseline.ifscCode,
      bankAccountHolderName:
          normalizedBankAccountHolderName ?? baseline.bankAccountHolderName,
      certifications: certifications ?? baseline.certifications,
      experienceYears: experienceYears ?? baseline.experienceYears,
      language: language ?? baseline.language,
      notificationsEnabled: notificationsEnabled ?? baseline.notificationsEnabled,
      workingRadius: workingRadius ?? baseline.workingRadius,
      availability: availability ?? baseline.availability,
      dateOfBirth: dateOfBirth ?? baseline.dateOfBirth,
      gender: gender ?? baseline.gender,
      alternatePhone: alternatePhone ?? baseline.alternatePhone,
      emergencyContactName: emergencyContactName ?? baseline.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? baseline.emergencyContactPhone,
      preferredPaymentMethod: preferredPaymentMethod ?? baseline.preferredPaymentMethod,
      isOnline: isOnline ?? baseline.isOnline,
      updatedAt: now,
    );

    try {
      final data = updated.toFirestoreMap(includeTimestamps: false)
        ..addAll({
          'id': providerId,
          'role': 'provider',
          'updatedAt': FieldValue.serverTimestamp(),
          if (existing == null) 'createdAt': FieldValue.serverTimestamp(),
          if (onboardingCompleted != null)
            'onboardingCompleted': onboardingCompleted,
          if (normalizedServices != null) ...<String, dynamic>{
            'services': normalizedServices,
            'categories': normalizedServices,
            'serviceCategory':
                normalizedServices.isNotEmpty ? normalizedServices.first : null,
            'providerDetails.serviceCategories': normalizedServices,
          },
          if (bio != null) 'bio': bio,
          if (businessName != null) 'businessName': businessName,
          if (gstNumber != null) 'gstNumber': gstNumber,
          if (notificationsEnabled != null) 'notificationsEnabled': notificationsEnabled,
          if (isOnline != null) 'isOnline': isOnline,
          if (hourlyRate != null) 'hourlyRate': hourlyRate,
          if (normalizedBankAccountNumber != null)
            'bankAccountNumber': normalizedBankAccountNumber,
          if (normalizedIfscCode != null) 'ifscCode': normalizedIfscCode,
          if (normalizedBankAccountHolderName != null)
            'bankAccountHolderName': normalizedBankAccountHolderName,
          if (normalizedCatalog != null)
            'serviceCatalog': normalizedCatalog
                .map((ProviderServiceOffering e) {
                  final ProviderServiceOffering hydrated =
                      e.createdAt != null ? e : e.copyWith(createdAt: now);
                  final Map<String, dynamic> map =
                      hydrated.toFirestoreMap(includeTimestamp: false);
                  if (hydrated.category != null && hydrated.category!.isNotEmpty) {
                    map['categoryId'] = hydrated.category;
                  }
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


    final DateTime now = DateTime.now();
  final String? normalizedCategory =
    _normalizeOptionalCategory(offering.category);
  final ProviderServiceOffering withMeta = offering.copyWith(
    createdAt: now,
    category: normalizedCategory,
  );
  final List<String> categoryToAdd = normalizedCategory == null
    ? const <String>[]
    : <String>[normalizedCategory];

    try {
      final DocumentReference<Map<String, dynamic>> docRef =
          _firestore.collection('users').doc(providerId);

      await docRef.set(
        <String, dynamic>{
          'updatedAt': FieldValue.serverTimestamp(),
          if (categoryToAdd.isNotEmpty) ...<String, dynamic>{
            'services': FieldValue.arrayUnion(categoryToAdd),
            'categories': FieldValue.arrayUnion(categoryToAdd),
            'serviceCategory': categoryToAdd.first,
            'providerDetails.serviceCategories': FieldValue.arrayUnion(categoryToAdd),
          },
          'serviceCatalog': FieldValue.arrayUnion(<Map<String, dynamic>>[
            {
              ...withMeta.toFirestoreMap(includeTimestamp: false),
              if (withMeta.category != null) 'categoryId': withMeta.category,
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
        services: <String>{...current.services, ...categoryToAdd}.toList(),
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

  /// Update weekly availability map
  Future<bool> updateAvailability(
    Map<String, bool> availability, {
    String providerId = _defaultProviderId,
  }) async {
    try {
      await _firestore
          .collection('users')
          .doc(providerId)
          .set({
            'availability': availability,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .timeout(_operationTimeout);

      final profile = await getCurrentProfile(providerId: providerId);
      if (profile != null) {
        final updated = profile.copyWith(
          availability: availability,
          updatedAt: DateTime.now(),
        );
        _cachedProfile = updated;
        _cachedProviderId = providerId;
        await _cacheProfile(providerId, updated);
      }
      return true;
    } on TimeoutException catch (e) {
      debugPrint('⚠️  Firebase operation timed out updating availability: $e');
      return false;
    } catch (e, stack) {
      debugPrint('Failed to update availability: $e');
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
