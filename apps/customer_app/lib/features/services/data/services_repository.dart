import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

import '../../../data/models/service_model.dart';
import '../../../shared/utils/geohash_util.dart';
import 'service_search_query.dart';

class _ProviderCandidate {
  const _ProviderCandidate({
    required this.id,
    required this.name,
    this.photoUrl,
    required this.rating,
    required this.isVerified,
    required this.isOnline,
    this.distanceKm,
  });

  final String id;
  final String name;
  final String? photoUrl;
  final double rating;
  final bool isVerified;
  final bool isOnline;
  final double? distanceKm;
}

/// Repository for managing service data
class ServicesRepository {
  ServicesRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore? _firestore;
  List<QueryDocumentSnapshot<Map<String, dynamic>>>? _providersCache;
  DateTime? _providersCacheAt;
  List<QueryDocumentSnapshot<Map<String, dynamic>>>? _usersProviderCache;
  DateTime? _usersProviderCacheAt;
  static const Duration _providersCacheTtl = Duration(minutes: 2);

  /// Initialize services
  Future<void> initializeServices() async {
    // No initialization needed for Firestore-based repository
  }

  /// Get all active services

  /// Get all active services
  Stream<List<ServiceModel>> getActiveServices() {
    final firestore = _firestore;
    if (firestore == null) {
      debugPrint('⚠️ ServicesRepository: Firestore is null, returning empty list');
      return const Stream<List<ServiceModel>>.empty();
    }
    debugPrint('🔍 ServicesRepository: Querying all services from Firestore (will filter for active)');
    return firestore
        .collection('services')
        .snapshots()
        .map(
          (snapshot) {
            debugPrint('✅ ServicesRepository: Received ${snapshot.docs.length} services from Firestore');
            final services = snapshot.docs
                .map((doc) {
                  try {
                    return ServiceModel.fromFirestore(doc, null);
                  } catch (e, stack) {
                    debugPrint('❌ ServicesRepository: Error parsing service ${doc.id}: $e');
                    debugPrint('Stack: $stack');
                    return null;
                  }
                })
                .whereType<ServiceModel>()
                .where((service) => service.isActive) // Filter for active services in-app
                .toList(growable: false);
            debugPrint('📦 ServicesRepository: Returning ${services.length} active services after filtering');
            return services;
          },
        ).handleError((error, stackTrace) {
          debugPrint('❌ ServicesRepository: Stream error: $error');
          debugPrint('Stack: $stackTrace');
        });
  }

  /// Get services by category
  Stream<List<ServiceModel>> getServicesByCategory(String category) {
    final firestore = _firestore;
    if (firestore == null) {
      return const Stream<List<ServiceModel>>.empty();
    }
    return firestore
        .collection('services')
        .where('category', isEqualTo: category)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ServiceModel.fromFirestore(doc, null))
              .where((service) => service.isActive) // Filter for active services in-app
              .toList(growable: false),
        );
  }

  /// Get service by ID
  Future<ServiceModel?> getServiceById(String serviceId) async {
    final firestore = _firestore;
    if (firestore == null) {
      return null;
    }
    final doc = await firestore.collection('services').doc(serviceId).get();
    if (doc.exists) {
      return ServiceModel.fromFirestore(doc, null);
    }
    return null;
  }

  /// Live search and filtering with Firestore-backed queries.
  Stream<List<ServiceModel>> searchServices(ServiceSearchQuery query) async* {
    final firestore = _firestore;

    if (firestore == null) {
      return;
    }

    try {
      final baseQuery = _buildBaseQuery(query);
      final sourceStream = query.hasLocationFilter
          ? _executeLocationAwareQuery(baseQuery, query)
          : baseQuery
                .orderBy('serviceNameLower')
                .limit(50)
                .snapshots()
                .map((snapshot) => _mapSnapshot(snapshot, query))
                .map((services) => _sortServices(services, query));

      await for (final services in sourceStream) {
        final enriched = await _enrichServicesWithProviderMetadata(
          services,
          query,
        );
        yield enriched;
      }
    } catch (error, stackTrace) {
      debugPrint('⚠️ Search error: $error');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  Query<Map<String, dynamic>> _buildBaseQuery(ServiceSearchQuery query) {
    final firestore = _firestore;
    if (firestore == null) {
      throw StateError('Firestore is not available for this build.');
    }
    Query<Map<String, dynamic>> firestoreQuery = firestore
        .collection('services');
    // Note: Not filtering by isActive in Firestore query because many services
    // don't have this field set. We filter in-app instead via _mapSnapshot.

    final tokens = <String>{...query.searchTokens};
    if (query.hasText) {
      tokens.add(query.text.trim().toLowerCase());
    }
    if (query.hasArea) {
      tokens.add(query.area.trim().toLowerCase());
    }
    if (tokens.isNotEmpty) {
      firestoreQuery = firestoreQuery.where(
        'searchTokens',
        arrayContainsAny: tokens.take(10).toList(growable: false),
      );
    }
    if (query.minPrice != null) {
      firestoreQuery = firestoreQuery.where(
        'basePrice',
        isGreaterThanOrEqualTo: (query.minPrice! * 100).round(),
      );
    }
    if (query.maxPrice != null) {
      firestoreQuery = firestoreQuery.where(
        'basePrice',
        isLessThanOrEqualTo: (query.maxPrice! * 100).round(),
      );
    }
    return firestoreQuery;
  }

  Stream<List<ServiceModel>> _executeLocationAwareQuery(
    Query<Map<String, dynamic>> baseQuery,
    ServiceSearchQuery query,
  ) {
    final center = query.center;
    final radiusKm = query.radiusKm ?? 5;
    if (center == null) {
      return const Stream<List<ServiceModel>>.empty();
    }

    final bounds = GeoHashUtils.queryBounds(
      center.latitude,
      center.longitude,
      radiusKm,
    );
    if (bounds.isEmpty) {
      return const Stream<List<ServiceModel>>.empty();
    }

    final streams = bounds
        .map((range) {
          final rangeQuery = baseQuery
              .orderBy('geohash')
              .startAt([range.start])
              .endAt([range.end])
              .limit(50);
          return rangeQuery.snapshots().map(
            (snapshot) => _mapSnapshot(snapshot, query),
          );
        })
        .toList(growable: false);

    return Rx.combineLatestList<List<ServiceModel>>(
      streams,
    ).map((slices) => _sortServices(_mergeSlices(slices), query));
  }

  List<ServiceModel> _mergeSlices(List<List<ServiceModel>> slices) {
    final Map<String, ServiceModel> merged = <String, ServiceModel>{};
    for (final slice in slices) {
      for (final service in slice) {
        final existing = merged[service.id];
        if (existing == null) {
          merged[service.id] = service;
        } else {
          final existingDistance = existing.distanceKm ?? double.infinity;
          final candidateDistance = service.distanceKm ?? double.infinity;
          if (candidateDistance < existingDistance) {
            merged[service.id] = service;
          }
        }
      }
    }
    return merged.values.toList(growable: false);
  }

  List<ServiceModel> _mapSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    ServiceSearchQuery query,
  ) {
    final center = query.center;
    final radiusKm = query.radiusKm ?? 0;
    return snapshot.docs
        .map((doc) {
          final model = ServiceModel.fromFirestore(doc, null);
          if (center != null && model.location != null) {
            final distance = GeoHashUtils.distanceKm(
              center.latitude,
              center.longitude,
              model.location!.latitude,
              model.location!.longitude,
            );
            return model.withDistance(distance);
          }
          return model;
        })
        .where((service) {
          // Filter out inactive services
          if (!service.isActive) return false;
          
          // Filter by distance if location-based search
          final distance = service.distanceKm;
          if (!service.isRemote && center != null && radiusKm > 0 && distance != null) {
            return distance <= radiusKm + 0.1;
          }

          // Filter by availability (simulated for now using isActive)
          if (query.availableToday && !service.isActive) {
             return false;
          }

          return true;
        })
        .toList(growable: false);
  }

  List<ServiceModel> _sortServices(
    List<ServiceModel> services,
    ServiceSearchQuery query,
  ) {
    final list = List<ServiceModel>.from(services);
    if (query.sortBy == SearchSortBy.nearest) {
      list.sort((a, b) {
        final providerOrder = _comparePreferredProvider(a, b, query);
        if (providerOrder != 0) return providerOrder;
        final distanceA = a.distanceKm ?? double.infinity;
        final distanceB = b.distanceKm ?? double.infinity;
        final comparison = distanceA.compareTo(distanceB);
        if (comparison != 0) return comparison;
        return b.averageRating.compareTo(a.averageRating);
      });
      return list;
    }

    if (query.sortBy == SearchSortBy.rating) {
      list.sort((a, b) {
        final providerOrder = _comparePreferredProvider(a, b, query);
        if (providerOrder != 0) return providerOrder;
        final ratingComparison = b.averageRating.compareTo(a.averageRating);
        if (ratingComparison != 0) return ratingComparison;
        return b.totalBookings.compareTo(a.totalBookings);
      });
      return list;
    }

    if (query.sortBy == SearchSortBy.priceLow) {
      list.sort((a, b) {
        final providerOrder = _comparePreferredProvider(a, b, query);
        if (providerOrder != 0) return providerOrder;
        return a.basePrice.compareTo(b.basePrice);
      });
      return list;
    }

    if (query.sortBy == SearchSortBy.priceHigh) {
      list.sort((a, b) {
        final providerOrder = _comparePreferredProvider(a, b, query);
        if (providerOrder != 0) return providerOrder;
        return b.basePrice.compareTo(a.basePrice);
      });
      return list;
    }

    final tokens = query.searchTokens;
    if (query.hasText || query.hasArea || query.hasLocationFilter) {
      list.sort((a, b) {
        final providerOrder = _comparePreferredProvider(a, b, query);
        if (providerOrder != 0) return providerOrder;
        final scoreA = _hybridScore(a, query, tokens);
        final scoreB = _hybridScore(b, query, tokens);
        final comparison = scoreB.compareTo(scoreA);
        if (comparison != 0) return comparison;
        return a.serviceName.toLowerCase().compareTo(b.serviceName.toLowerCase());
      });
      return list;
    }

    list.sort((a, b) {
      final providerOrder = _comparePreferredProvider(a, b, query);
      if (providerOrder != 0) return providerOrder;
      final ratingComparison = b.averageRating.compareTo(a.averageRating);
      if (ratingComparison != 0) return ratingComparison;
      return a.serviceName.toLowerCase().compareTo(b.serviceName.toLowerCase());
    });
    return list;
  }

  double _matchScore(ServiceModel service, List<String> tokens) {
    if (tokens.isEmpty) return 0;
    final name = service.serviceName.toLowerCase();
    final description = service.description.toLowerCase();
    var score = 0.0;
    for (final token in tokens) {
      if (token.isEmpty) continue;
      if (name.startsWith(token)) {
        score += 3;
      } else if (name.contains(token)) {
        score += 2;
      } else if (description.contains(token)) {
        score += 1;
      }
    }
    return score + service.averageRating / 10;
  }

  double _hybridScore(
    ServiceModel service,
    ServiceSearchQuery query,
    List<String> tokens,
  ) {
    final relevanceScore = _matchScore(service, tokens).clamp(0.0, 10.0) / 10.0;
    final ratingScore = (service.averageRating.clamp(0.0, 5.0)) / 5.0;
    final demandScore = (service.totalBookings <= 0)
        ? 0
        : (service.totalBookings.clamp(0, 200) / 200.0);

    double proximityScore = 0;
    if (query.hasLocationFilter) {
      final distance = service.distanceKm;
      final radius = query.radiusKm ?? 0;
      if (distance != null && radius > 0) {
        proximityScore = (1 - (distance / radius)).clamp(0.0, 1.0);
      }
    }

    const relevanceWeight = 0.35;
    const ratingWeight = 0.30;
    const demandWeight = 0.15;
    const proximityWeight = 0.20;
    const preferredProviderWeight = 0.15;

    final preferredBoost = _isPreferredProviderService(service, query) ? 1.0 : 0.0;

    return (relevanceScore * relevanceWeight) +
        (ratingScore * ratingWeight) +
        (demandScore * demandWeight) +
        (proximityScore * proximityWeight) +
        (preferredBoost * preferredProviderWeight);
  }

  int _comparePreferredProvider(
    ServiceModel a,
    ServiceModel b,
    ServiceSearchQuery query,
  ) {
    if (!query.hasPreferredProvider) return 0;
    final aPreferred = _isPreferredProviderService(a, query);
    final bPreferred = _isPreferredProviderService(b, query);
    if (aPreferred == bPreferred) return 0;
    return aPreferred ? -1 : 1;
  }

  bool _isPreferredProviderService(
    ServiceModel service,
    ServiceSearchQuery query,
  ) {
    final preferred = query.preferredProviderId?.trim();
    final provider = service.providerId?.trim();
    if (preferred == null || preferred.isEmpty) return false;
    if (provider == null || provider.isEmpty) return false;
    return preferred == provider;
  }

  Future<List<ServiceModel>> _enrichServicesWithProviderMetadata(
    List<ServiceModel> services,
    ServiceSearchQuery query,
  ) async {
    if (services.isEmpty) return services;

    final firestore = _firestore;
    if (firestore == null) return services;

    final needsEnrichment = services.any(
      (service) =>
          service.providerId == null ||
          service.providerName == null ||
          service.providerName!.trim().isEmpty,
    );

    if (!needsEnrichment) {
      return services;
    }

    final providerLikeDocs = await _getProviderLikeDocs(firestore);

    final byProviderId = <String, _ProviderCandidate>{};
    final byServiceId = <String, _ProviderCandidate>{};

    for (final doc in providerLikeDocs) {
      final data = doc.data();

      final role = _asString(data['role'])?.toLowerCase();
      if (doc.reference.parent.id == 'users' && role != null && role != 'provider') {
        continue;
      }

      if (!_matchesArea(data, query)) {
        continue;
      }

      final distanceKm = _providerDistanceKm(data, query);
      if (query.hasLocationFilter && distanceKm != null) {
        final radius = query.radiusKm ?? 0;
        if (radius > 0 && distanceKm > (radius + 0.1)) {
          continue;
        }
      }

      final candidate = _ProviderCandidate(
        id: _asString(data['providerId']) ?? doc.id,
        name: _asString(data['displayName']) ??
            _asString(data['fullName']) ??
            _asString(data['name']) ??
            'Provider',
        photoUrl: _asString(data['photoUrl']) ?? _asString(data['profilePicture']),
        rating: _asDouble(data['rating']) ?? _asDouble(data['averageRating']) ?? 0.0,
        isVerified: _asBool(data['isVerified']) ?? false,
        isOnline: _asBool(data['isOnline']) ?? _asBool(data['isAvailable']) ?? false,
        distanceKm: distanceKm,
      );

      if (!candidate.isOnline) {
        continue;
      }

      byProviderId[candidate.id] = candidate;

      final offeredServiceIds = _extractServiceIds(data);
      for (final serviceId in offeredServiceIds) {
        final current = byServiceId[serviceId];
        if (current == null || _isBetterProviderCandidate(candidate, current)) {
          byServiceId[serviceId] = candidate;
        }
      }
    }

    return services.map((service) {
      final directProvider =
          (service.providerId != null) ? byProviderId[service.providerId!] : null;
      final inferredProvider = byServiceId[service.id];
      final provider = directProvider ?? inferredProvider;
      if (provider == null) return service;

      return service.copyWith(
        providerId: service.providerId ?? provider.id,
        providerName: service.providerName ?? provider.name,
        providerPhotoUrl: service.providerPhotoUrl ?? provider.photoUrl,
        providerVerified: service.providerVerified || provider.isVerified,
        providerOnline: service.providerOnline || provider.isOnline,
        providerRating: service.providerRating ?? provider.rating,
      );
    }).toList(growable: false);
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _getProviderLikeDocs(
    FirebaseFirestore firestore,
  ) async {
    final providers = await _getOnlineProviderDocs(firestore);
    final users = await _getProviderRoleUserDocs(firestore);

    if (users.isEmpty) return providers;

    final merged = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    merged.addAll(providers);
    merged.addAll(users);
    return merged;
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _getOnlineProviderDocs(
    FirebaseFirestore firestore,
  ) async {
    final now = DateTime.now();
    final cachedDocs = _providersCache;
    final cachedAt = _providersCacheAt;
    if (cachedDocs != null && cachedAt != null) {
      final cacheAge = now.difference(cachedAt);
      if (cacheAge <= _providersCacheTtl) {
        return cachedDocs;
      }
    }

    final snapshot = await firestore
        .collection('providers')
        .where('isOnline', isEqualTo: true)
        .limit(300)
        .get();

    _providersCache = snapshot.docs;
    _providersCacheAt = now;
    return snapshot.docs;
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _getProviderRoleUserDocs(
    FirebaseFirestore firestore,
  ) async {
    final now = DateTime.now();
    final cachedDocs = _usersProviderCache;
    final cachedAt = _usersProviderCacheAt;
    if (cachedDocs != null && cachedAt != null) {
      final cacheAge = now.difference(cachedAt);
      if (cacheAge <= _providersCacheTtl) {
        return cachedDocs;
      }
    }

    final snapshot = await firestore
        .collection('users')
        .where('role', isEqualTo: 'provider')
        .limit(300)
        .get();

    _usersProviderCache = snapshot.docs;
    _usersProviderCacheAt = now;
    return snapshot.docs;
  }

  bool _isBetterProviderCandidate(
    _ProviderCandidate candidate,
    _ProviderCandidate current,
  ) {
    final candidateDistance = candidate.distanceKm ?? double.infinity;
    final currentDistance = current.distanceKm ?? double.infinity;
    if (candidateDistance != currentDistance) {
      return candidateDistance < currentDistance;
    }
    if (candidate.rating != current.rating) {
      return candidate.rating > current.rating;
    }
    return candidate.isVerified && !current.isVerified;
  }

  bool _matchesArea(
    Map<String, dynamic> data,
    ServiceSearchQuery query,
  ) {
    if (!query.hasArea) return true;

    final areaText = _providerAreaText(data);
    if (areaText.isEmpty) return false;

    final tokens = query.tokenizedArea;
    if (tokens.isEmpty) return true;

    return tokens.every(areaText.contains);
  }

  String _providerAreaText(Map<String, dynamic> data) {
    final values = <String>[];

    void add(dynamic value) {
      final text = _asString(value);
      if (text != null && text.isNotEmpty) {
        values.add(text.toLowerCase());
      }
    }

    add(data['city']);
    add(data['area']);
    add(data['locality']);
    add(data['addressLine1']);
    add(data['addressLine2']);
    add(data['formattedAddress']);
    add(data['address']);

    final address = data['address'];
    if (address is Map) {
      add(address['city']);
      add(address['area']);
      add(address['locality']);
      add(address['line1']);
      add(address['line2']);
      add(address['formatted']);
      add(address['landmark']);
    }

    return values.join(' ');
  }

  double? _providerDistanceKm(
    Map<String, dynamic> data,
    ServiceSearchQuery query,
  ) {
    if (!query.hasLocationFilter || query.center == null) return null;

    final location = _extractProviderLatLng(data);
    if (location == null) return null;

    return GeoHashUtils.distanceKm(
      query.center!.latitude,
      query.center!.longitude,
      location.$1,
      location.$2,
    );
  }

  (double, double)? _extractProviderLatLng(Map<String, dynamic> data) {
    final location = data['location'];
    if (location is GeoPoint) {
      return (location.latitude, location.longitude);
    }

    if (location is Map) {
      final lat = _asDouble(location['latitude']) ?? _asDouble(location['lat']);
      final lng = _asDouble(location['longitude']) ?? _asDouble(location['lng']);
      if (lat != null && lng != null) {
        return (lat, lng);
      }
    }

    final address = data['address'];
    if (address is Map) {
      final gps = address['gps'];
      if (gps is GeoPoint) {
        return (gps.latitude, gps.longitude);
      }
      final lat = _asDouble(address['latitude']) ?? _asDouble(address['lat']);
      final lng = _asDouble(address['longitude']) ?? _asDouble(address['lng']);
      if (lat != null && lng != null) {
        return (lat, lng);
      }
    }

    final lat = _asDouble(data['latitude']) ?? _asDouble(data['lat']);
    final lng = _asDouble(data['longitude']) ?? _asDouble(data['lng']);
    if (lat != null && lng != null) {
      return (lat, lng);
    }

    return null;
  }

  List<String> _extractServiceIds(Map<String, dynamic> data) {
    final ids = <String>{};

    void add(dynamic value) {
      final text = _asString(value);
      if (text != null && text.trim().isNotEmpty) {
        ids.add(text.trim());
      }
    }

    final servicesOffered = data['servicesOffered'];
    if (servicesOffered is List) {
      for (final item in servicesOffered) {
        add(item);
      }
    }

    final services = data['services'];
    if (services is List) {
      for (final item in services) {
        add(item);
      }
    }

    final serviceCategories = data['serviceCategories'];
    if (serviceCategories is List) {
      for (final item in serviceCategories) {
        add(item);
      }
    }

    final serviceOfferings = data['serviceOfferings'];
    if (serviceOfferings is List) {
      for (final item in serviceOfferings) {
        if (item is Map) {
          add(item['serviceId']);
          add(item['id']);
        } else {
          add(item);
        }
      }
    }

    final serviceCatalog = data['serviceCatalog'];
    if (serviceCatalog is List) {
      for (final item in serviceCatalog) {
        if (item is Map) {
          add(item['serviceId']);
          add(item['id']);
        }
      }
    }

    return ids.toList(growable: false);
  }

  String? _asString(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    return value.toString();
  }

  double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  bool? _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) {
      final lower = value.toLowerCase();
      if (lower == 'true' || lower == 'yes' || lower == '1') return true;
      if (lower == 'false' || lower == 'no' || lower == '0') return false;
    }
    if (value is num) {
      if (value == 1) return true;
      if (value == 0) return false;
    }
    return null;
  }




}

/// Provider for services repository
final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository();
});

/// Provider for active services stream
final activeServicesProvider = StreamProvider<List<ServiceModel>>((ref) {
  final repository = ref.read(servicesRepositoryProvider);
  return repository.getActiveServices();
});

/// Provider for services by category
final servicesByCategoryProvider =
    StreamProvider.family<List<ServiceModel>, String>((ref, category) {
      final repository = ref.read(servicesRepositoryProvider);
      return repository.getServicesByCategory(category);
    });
