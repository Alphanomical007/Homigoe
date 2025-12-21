import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

import '../../../data/models/service_model.dart';
import '../../../shared/utils/geohash_util.dart';
import 'service_search_query.dart';

/// Repository for managing service data
class ServicesRepository {
  ServicesRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore? _firestore;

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
        yield services;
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

    final tokens = <String>{...query.tokenizedText};
    if (query.hasText) {
      tokens.add(query.text.trim().toLowerCase());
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
    if (query.hasLocationFilter) {
      list.sort((a, b) {
        final distanceA = a.distanceKm ?? double.infinity;
        final distanceB = b.distanceKm ?? double.infinity;
        final comparison = distanceA.compareTo(distanceB);
        if (comparison != 0) return comparison;
        return a.serviceName.toLowerCase().compareTo(
          b.serviceName.toLowerCase(),
        );
      });
      return list;
    }

    if (query.hasText) {
      final tokens = query.tokenizedText;
      list.sort((a, b) {
        final scoreA = _matchScore(a, tokens);
        final scoreB = _matchScore(b, tokens);
        final comparison = scoreB.compareTo(scoreA);
        if (comparison != 0) return comparison;
        return b.averageRating.compareTo(a.averageRating);
      });
      return list;
    }

    list.sort((a, b) {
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
