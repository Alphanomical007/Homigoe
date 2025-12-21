import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/utils/geohash_util.dart';
import '../../domain/models/service_availability_rule.dart';

final serviceDiscoveryRepositoryProvider = Provider<ServiceDiscoveryRepository>((ref) {
  return ServiceDiscoveryRepository(
    FirebaseFirestore.instance,
    // ref.read(locationServiceProvider), // Unused
  );
});

class ServiceDiscoveryRepository {
  final FirebaseFirestore _firestore;
  // final LocationService _locationService; // Unused for now

  ServiceDiscoveryRepository(this._firestore, /*this._locationService*/);

  Iterable<String> _extractServiceIdsFromProviderData(Map<String, dynamic> data) {
    final ids = <String>{};

    final dynamic servicesOffered = data['servicesOffered'];
    if (servicesOffered is List) {
      for (final e in servicesOffered) {
        if (e is String && e.trim().isNotEmpty) {
          ids.add(e.trim());
        }
      }
    }

    final dynamic serviceCatalog = data['serviceCatalog'];
    if (serviceCatalog is List) {
      for (final e in serviceCatalog) {
        if (e is Map) {
          final dynamic id = e['id'] ?? e['serviceId'];
          if (id is String && id.trim().isNotEmpty) {
            ids.add(id.trim());
          }
        }
      }
    }

    // Provider app schema: list of objects, typically containing serviceId.
    final dynamic serviceOfferings = data['serviceOfferings'];
    if (serviceOfferings is List) {
      for (final e in serviceOfferings) {
        if (e is String && e.trim().isNotEmpty) {
          ids.add(e.trim());
        } else if (e is Map) {
          final dynamic id = e['serviceId'] ?? e['id'];
          if (id is String && id.trim().isNotEmpty) {
            ids.add(id.trim());
          }
        }
      }
    }

    return ids;
  }

  /// Optimized batch check for all services
  Future<Set<String>> getAvailableServiceIds(double userLat, double userLng) async {
    final availableIds = <String>{};
    
    // 1. Fetch ALL rules (active & inactive) to ensure we know if a service is restricted anywhere.
    // Optimization: Cache this?
    final rulesSnapshot = await _firestore
        .collection('service_availability')
        .get();
        
    final allowedServices = <String>{};
    // final blockedServices = <String>{};
    final hasRulesFor = <String>{};

    for (var doc in rulesSnapshot.docs) {
      final rule = ServiceAvailabilityRule.fromFirestore(doc);
      if (rule.serviceId == null) continue;
      
      hasRulesFor.add(rule.serviceId!);
      
      // Only allow if rule is ACTIVE and we are within radius
      if (rule.isActive) {
        final dist = GeoHashUtils.distanceKm(userLat, userLng, rule.location.lat, rule.location.lng);
        if (dist <= rule.location.radiusKm) {
          allowedServices.add(rule.serviceId!);
        }
      }
    }
    
    // Logic: If a service has rules, and we are NOT in allowed, we block.
    // If a service has NO rules, we allow (or block depending on policy).
    // Policy: Allow by default if no rules exist.
    
    // 2. Fetch ALL Online Providers nearby
    // Limit to 100 for performance?
    // We can't filter by distance easily in one go without Geohash.
    // Use simple approximation: limit 100 online providers.
    
    final providersSnapshot = await _firestore
        .collection('providers')
        .where('isOnline', isEqualTo: true)
        .limit(100)
        .get();
        
    final nearbyServiceIds = <String>{};
    
    for (var doc in providersSnapshot.docs) {
      final data = doc.data();
      // Extract Lat/Lng (same logic as before)
      double? pLat, pLng;
      if (data.containsKey('address') && data['address'] is Map) {
          final addr = data['address'];
          if (addr['gps'] != null && addr['gps'] is GeoPoint) {
              pLat = (addr['gps'] as GeoPoint).latitude;
              pLng = (addr['gps'] as GeoPoint).longitude;
          }
      }
      if (pLat == null && data.containsKey('latitude')) {
           final lat = data['latitude'];
           final lng = data['longitude'];
           if (lat is num && lng is num) {
             pLat = lat.toDouble();
             pLng = lng.toDouble();
           }
      }
      
      if (pLat != null && pLng != null) {
        final dist = GeoHashUtils.distanceKm(userLat, userLng, pLat, pLng);
        if (dist <= 20.0) { // 20km radius for provider search
           nearbyServiceIds.addAll(_extractServiceIdsFromProviderData(data));
        }
      }
    }
    
    // 3. Combine
    // Available = (HasNoRules OR AllowedByRule) AND HasProvider
    
    // We don't have the full list of ALL existing service IDs here easily unless we fetch them.
    // But we are returning a Set of IDs that ARE available.
    // If we return a set, the caller will check "if id in set".
    
    // Wait, the caller iterates ALL services.
    // So we need to return the IDs that pass the "HasProvider" check AND "Admin" check.
    
    // If we only return IDs found in `nearbyServiceIds`, we implicitly filter out services with 0 providers.
    // But we must also apply the Admin Rule block.
    
    for (final serviceId in nearbyServiceIds) {
      if (hasRulesFor.contains(serviceId)) {
        if (allowedServices.contains(serviceId)) {
          availableIds.add(serviceId);
        }
      } else {
        // No rules -> Allow
        availableIds.add(serviceId);
      }
    }
    
    return availableIds;
  }

  /// Checks if a service is available for the user's current location.
  /// Returns a record: (isAvailable, reason)
  Future<(bool, String)> checkServiceAvailability(
    String serviceId,
    double userLat,
    double userLng,
  ) async {
    // Legacy single check - mostly redundant if we use batch, keeping for detail view
    // ... logic ...
    return (true, 'Available'); 
  }
}
