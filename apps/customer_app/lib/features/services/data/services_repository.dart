import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

import '../../../data/models/service_model.dart';
import '../../../shared/utils/geohash_util.dart';
import 'service_search_query.dart';
import '../../categories/data/mock_category_repository.dart';

/// Repository for managing service data
class ServicesRepository {
  ServicesRepository({
    FirebaseFirestore? firestore,
    MockCategoryRepository? fallbackRepository,
  }) : _firestore = firestore ?? _tryGetFirestoreInstance(),
       _fallbackServices = fallbackRepository != null
           ? _buildFallbackServices(fallbackRepository)
           : const <ServiceModel>[];

  final FirebaseFirestore? _firestore;
  final List<ServiceModel> _fallbackServices;

  /// Get all active services
  Stream<List<ServiceModel>> getActiveServices() {
    final firestore = _firestore;
    if (firestore == null) {
      debugPrint('⚠️ ServicesRepository: Firestore is null, returning fallback services');
      return Stream<List<ServiceModel>>.value(
        List<ServiceModel>.from(_fallbackServices),
      );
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
      final filtered = _fallbackServices
          .where(
            (service) =>
                service.category.toLowerCase() == category.toLowerCase() &&
                service.isActive,
          )
          .toList(growable: false);
      return Stream<List<ServiceModel>>.value(filtered);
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
      try {
        return _fallbackServices.firstWhere(
          (service) => service.id == serviceId,
        );
      } catch (_) {
        return null;
      }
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
      yield _searchFallbackServices(query);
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
        if (services.isEmpty && _fallbackServices.isNotEmpty) {
          yield _searchFallbackServices(query);
        } else {
          yield services;
        }
      }
    } catch (error, stackTrace) {
      debugPrint('⚠️ Falling back to demo search data: $error');
      debugPrint('$stackTrace');
      if (_fallbackServices.isNotEmpty) {
        yield _searchFallbackServices(query);
      } else {
        rethrow;
      }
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
    if (query.hasRatingFilter) {
      firestoreQuery = firestoreQuery.where(
        'ratingBands',
        arrayContains: query.ratingBand,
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
          if (center != null && radiusKm > 0 && distance != null) {
            return distance <= radiusKm + 0.1;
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

  /// Initialize services with expanded list.
  Future<void> initializeServices() async {
    final firestore = _firestore;
    if (firestore == null) {
      debugPrint('Firestore unavailable – skipping remote initialization');
      return;
    }
    final batch = firestore.batch();
    final servicesCollection = firestore.collection('services');

    final existingServices = await servicesCollection.limit(1).get();
    if (existingServices.docs.isNotEmpty) {
      debugPrint('Services already initialized');
      return;
    }

    final services = _getExpandedServiceData();
    for (final serviceData in services) {
      final docRef = servicesCollection.doc();
      batch.set(docRef, serviceData);
    }

    await batch.commit();
    debugPrint('✅ Initialized ${services.length} services');
  }

  /// Generate expanded service data with geospatial metadata.
  List<Map<String, dynamic>> _getExpandedServiceData() {
    final random = Random();
    final now = DateTime.now();
    const baseLat = 12.9716; // Bengaluru
    const baseLng = 77.5946;

    final services = [
      {
        'serviceName': 'AC Service & Repair',
        'description':
            'Professional AC installation, maintenance, and repair services for all types of air conditioning units',
        'basePrice': 250000,
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹2500',
        'icon': 'ac_unit',
        'category': 'Appliance Repair',
        'estimatedDurationMinutes': 120,
        'requiredSkills': ['AC Repair', 'Electrical Work', 'Refrigeration'],
      },
      {
        'serviceName': 'Express Home Cleaning',
        'description':
            'Quick and thorough cleaning services for your home including deep cleaning and surface cleaning',
        'basePrice': 150000,
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹1500',
        'icon': 'cleaning_services',
        'category': 'Cleaning',
        'estimatedDurationMinutes': 180,
        'requiredSkills': ['Deep Cleaning', 'Surface Cleaning', 'Sanitization'],
      },
      {
        'serviceName': 'Electrician for Minor Repairs',
        'description':
            'Professional electrician services for minor electrical repairs, wiring, and installations',
        'basePrice': 80000,
        'priceModel': 'hourly',
        'priceDetails': '₹800/hour + materials',
        'icon': 'electrical_services',
        'category': 'Electrical',
        'estimatedDurationMinutes': 90,
        'requiredSkills': [
          'Electrical Wiring',
          'Circuit Repair',
          'Safety Protocols',
        ],
      },
      {
        'serviceName': 'Plumber for Leaks & Blocks',
        'description':
            'Expert plumbing services for leak repairs, pipe unblocking, and water system maintenance',
        'basePrice': 100000,
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹1000',
        'icon': 'plumbing',
        'category': 'Plumbing',
        'estimatedDurationMinutes': 120,
        'requiredSkills': ['Pipe Repair', 'Drain Cleaning', 'Water Systems'],
      },
      {
        'serviceName': 'Instant Errand Runner',
        'description':
            'Quick errand services including grocery shopping, document collection, and delivery tasks',
        'basePrice': 30000,
        'priceModel': 'per_item',
        'priceDetails': '₹300 per task + travel',
        'icon': 'delivery_dining',
        'category': 'Delivery',
        'estimatedDurationMinutes': 60,
        'requiredSkills': [
          'Time Management',
          'Local Knowledge',
          'Communication',
        ],
      },
      {
        'serviceName': 'House Cleaning',
        'description':
            'Complete house cleaning service including all rooms, bathrooms, and kitchen',
        'basePrice': 200000,
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹2000',
        'icon': 'home_filled',
        'category': 'Cleaning',
        'estimatedDurationMinutes': 240,
        'requiredSkills': ['Deep Cleaning', 'Surface Cleaning', 'Organizing'],
      },
      {
        'serviceName': 'Plumbing Repair',
        'description':
            'Professional plumbing services for pipes, fixtures, and water systems',
        'basePrice': 120000,
        'priceModel': 'hourly',
        'priceDetails': '₹1200/hour + parts',
        'icon': 'plumbing',
        'category': 'Plumbing',
        'estimatedDurationMinutes': 90,
        'requiredSkills': [
          'Pipe Installation',
          'Fixture Repair',
          'Water Systems',
        ],
      },
      {
        'serviceName': 'Electrical Work',
        'description':
            'Complete electrical services including wiring, installations, and repairs',
        'basePrice': 150000,
        'priceModel': 'quote_based',
        'priceDetails': 'Quote based on scope',
        'icon': 'electrical_services',
        'category': 'Electrical',
        'estimatedDurationMinutes': 180,
        'requiredSkills': [
          'Electrical Installation',
          'Wiring',
          'Safety Protocols',
        ],
      },
      {
        'serviceName': 'Painting Services',
        'description':
            'Interior and exterior painting services with quality materials and professional finish',
        'basePrice': 50000,
        'priceModel': 'per_item',
        'priceDetails': '₹500 per sq ft',
        'icon': 'format_paint',
        'category': 'Maintenance',
        'estimatedDurationMinutes': 360,
        'requiredSkills': [
          'Interior Painting',
          'Exterior Painting',
          'Surface Preparation',
        ],
      },
      {
        'serviceName': 'Appliance Repair',
        'description':
            'Repair services for home appliances including washing machines, refrigerators, and more',
        'basePrice': 180000,
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹1800',
        'icon': 'home_repair_service',
        'category': 'Appliance Repair',
        'estimatedDurationMinutes': 120,
        'requiredSkills': [
          'Appliance Diagnostics',
          'Electrical Repair',
          'Mechanical Repair',
        ],
      },
      {
        'serviceName': 'Furniture Assembly',
        'description':
            'Professional furniture assembly and installation services for all types of furniture',
        'basePrice': 80000,
        'priceModel': 'per_item',
        'priceDetails': '₹800 per item',
        'icon': 'chair',
        'category': 'Assembly',
        'estimatedDurationMinutes': 90,
        'requiredSkills': ['Furniture Assembly', 'Tool Usage', 'Installation'],
      },
      {
        'serviceName': 'Gardening Services',
        'description':
            'Complete gardening and landscaping services including planting, pruning, and maintenance',
        'basePrice': 120000,
        'priceModel': 'hourly',
        'priceDetails': '₹1200/hour',
        'icon': 'grass',
        'category': 'Outdoor',
        'estimatedDurationMinutes': 180,
        'requiredSkills': ['Landscaping', 'Plant Care', 'Garden Design'],
      },
      {
        'serviceName': 'Pest Control',
        'description':
            'Professional pest control and termite treatment services for homes and offices',
        'basePrice': 300000,
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹3000',
        'icon': 'pest_control',
        'category': 'Maintenance',
        'estimatedDurationMinutes': 150,
        'requiredSkills': [
          'Pest Control',
          'Chemical Handling',
          'Safety Protocols',
        ],
      },
      {
        'serviceName': 'Carpentry Work',
        'description':
            'Custom carpentry services including repairs, installations, and woodwork',
        'basePrice': 100000,
        'priceModel': 'hourly',
        'priceDetails': '₹1000/hour + materials',
        'icon': 'carpenter',
        'category': 'Maintenance',
        'estimatedDurationMinutes': 180,
        'requiredSkills': ['Woodworking', 'Tool Usage', 'Measurement'],
      },
      {
        'serviceName': 'Deep Cleaning',
        'description':
            'Intensive deep cleaning service for homes including hard-to-reach areas',
        'basePrice': 350000,
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹3500',
        'icon': 'cleaning_services',
        'category': 'Cleaning',
        'estimatedDurationMinutes': 300,
        'requiredSkills': ['Deep Cleaning', 'Sanitization', 'Equipment Usage'],
      },
      {
        'serviceName': 'Tutoring Services',
        'description':
            'Professional tutoring for students in various subjects and academic levels',
        'basePrice': 80000,
        'priceModel': 'hourly',
        'priceDetails': '₹800/hour',
        'icon': 'school',
        'category': 'Education',
        'estimatedDurationMinutes': 60,
        'requiredSkills': ['Subject Expertise', 'Teaching', 'Communication'],
      },
      {
        'serviceName': 'Laundry Services',
        'description':
            'Professional laundry and dry cleaning services with pickup and delivery',
        'basePrice': 5000,
        'priceModel': 'per_item',
        'priceDetails': '₹50 per kg',
        'icon': 'local_laundry_service',
        'category': 'Cleaning',
        'estimatedDurationMinutes': 1440,
        'requiredSkills': ['Fabric Care', 'Stain Removal', 'Quality Control'],
      },
      {
        'serviceName': 'Moving & Packing',
        'description':
            'Complete moving and packing services for home and office relocations',
        'basePrice': 500000,
        'priceModel': 'quote_based',
        'priceDetails': 'Quote based on distance & volume',
        'icon': 'moving',
        'category': 'Moving',
        'estimatedDurationMinutes': 480,
        'requiredSkills': ['Packing', 'Heavy Lifting', 'Organization'],
      },
      {
        'serviceName': 'Beauty Services',
        'description':
            'At-home beauty services including haircuts, styling, and grooming',
        'basePrice': 150000,
        'priceModel': 'per_item',
        'priceDetails': 'Starting from ₹1500',
        'icon': 'content_cut',
        'category': 'Beauty',
        'estimatedDurationMinutes': 90,
        'requiredSkills': [
          'Hair Styling',
          'Beauty Techniques',
          'Customer Service',
        ],
      },
      {
        'serviceName': 'Computer Repair',
        'description':
            'Computer and laptop repair services including hardware and software issues',
        'basePrice': 100000,
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹1000',
        'icon': 'computer',
        'category': 'Technology',
        'estimatedDurationMinutes': 120,
        'requiredSkills': [
          'Hardware Repair',
          'Software Troubleshooting',
          'Diagnostics',
        ],
      },
    ];

    return services
        .map((service) {
          final rating = 4.2 + (random.nextDouble() * 0.7);
          final totalBookings = 50 + random.nextInt(400);
          final latitude = baseLat + (random.nextDouble() - 0.5) * 0.18;
          final longitude = baseLng + (random.nextDouble() - 0.5) * 0.18;
          final geoPoint = GeoPoint(latitude, longitude);
          final geohash = GeoHashUtils.encode(latitude, longitude);
          final ratingValue = double.parse(rating.toStringAsFixed(1));
          final tokens = _generateSearchTokens(service);
          final ratingBands = _ratingBandsFor(ratingValue);
          final serviceNameLower = (service['serviceName'] as String)
              .toLowerCase();

          return {
            ...service,
            'isActive': true,
            'averageRating': ratingValue,
            'totalBookings': totalBookings,
            'createdAt': Timestamp.fromDate(now),
            'updatedAt': Timestamp.fromDate(now),
            'location': geoPoint,
            'geohash': geohash,
            'serviceNameLower': serviceNameLower,
            'searchTokens': tokens,
            'ratingBands': ratingBands,
          };
        })
        .toList(growable: false);
  }

  List<String> _generateSearchTokens(Map<String, dynamic> service) {
    final Set<String> tokens = <String>{};

    void collect(String? input) {
      if (input == null) return;
      final sanitized = input.toLowerCase().trim();
      if (sanitized.isEmpty) return;
      tokens.add(sanitized);
      final parts = sanitized
          .split(RegExp(r'[^a-z0-9]+'))
          .where((part) => part.isNotEmpty);
      for (final part in parts) {
        tokens.add(part);
        final maxPrefix = min(part.length, 6);
        for (var i = 1; i <= maxPrefix; i++) {
          tokens.add(part.substring(0, i));
        }
      }
    }

    collect(service['serviceName'] as String?);
    collect(service['category'] as String?);
    collect(service['description'] as String?);
    final skills = service['requiredSkills'] as List<dynamic>? ?? [];
    for (final skill in skills) {
      collect(skill as String?);
    }
    return tokens.take(200).toList(growable: false);
  }

  static FirebaseFirestore? _tryGetFirestoreInstance() {
    try {
      return FirebaseFirestore.instance;
    } catch (error, stackTrace) {
      debugPrint('⚠️ Firestore not available: $error');
      debugPrint('$stackTrace');
      return null;
    }
  }

  static List<ServiceModel> _buildFallbackServices(
    MockCategoryRepository repository,
  ) {
    final now = DateTime.now();
    final buffer = <ServiceModel>[];

    for (final mainCategory in repository.getMainCategories()) {
      for (final subCategory in mainCategory.subCategories) {
        for (final service in subCategory.services) {
          final variantNames = service.variants.map((variant) => variant.name);
          final tokens = _buildFallbackTokens([
            service.name,
            service.description,
            mainCategory.name,
            subCategory.name,
            ...service.includes,
            ...service.badges,
            ...variantNames,
          ]);
          final ratingBands = _ratingBandsFor(service.rating);
          final basePriceLabel = service.hasVariants
              ? 'From ₹${service.basePrice.toStringAsFixed(0)}'
              : '₹${service.basePrice.toStringAsFixed(0)}';

          buffer.add(
            ServiceModel(
              id: service.id,
              serviceName: service.name,
              description: service.description,
              basePrice: (service.basePrice * 100).round(),
              priceModel: 'fixed',
              priceDetails: basePriceLabel,
              icon: 'miscellaneous_services',
              category: mainCategory.name,
              isActive: true,
              averageRating: service.rating,
              totalBookings: service.reviewCount,
              estimatedDurationMinutes: service.durationMinutes,
              requiredSkills: service.includes,
              createdAt: now,
              updatedAt: now,
              searchTokens: tokens,
              ratingBands: ratingBands,
            ),
          );
        }
      }
    }

    return buffer;
  }

  static List<String> _buildFallbackTokens(Iterable<String?> values) {
    final tokens = <String>{};
    for (final raw in values) {
      if (raw == null) continue;
      final sanitized = raw.toLowerCase().trim();
      if (sanitized.isEmpty) continue;
      tokens.add(sanitized);
      final parts = sanitized
          .split(RegExp(r'[^a-z0-9]+'))
          .where((part) => part.isNotEmpty);
      for (final part in parts) {
        tokens.add(part);
        final maxPrefix = min(part.length, 6);
        for (var i = 1; i <= maxPrefix; i++) {
          tokens.add(part.substring(0, i));
        }
      }
    }
    return tokens.take(200).toList(growable: false);
  }

  List<ServiceModel> _searchFallbackServices(ServiceSearchQuery query) {
    if (_fallbackServices.isEmpty) {
      return const <ServiceModel>[];
    }

    var results = List<ServiceModel>.from(_fallbackServices);

    if (query.hasText) {
      final tokens = query.tokenizedText;
      final combinedQuery = query.text.trim().toLowerCase();
      results = results
          .where((service) {
            final combined =
                '${service.serviceName.toLowerCase()} '
                '${service.description.toLowerCase()} '
                '${service.category.toLowerCase()}';

            final matchesTokens = tokens.isEmpty
                ? true
                : tokens.every((token) {
                    if (service.searchTokens.contains(token)) return true;
                    return combined.contains(token);
                  });

            final matchesQuery =
                combinedQuery.isEmpty || combined.contains(combinedQuery);
            return matchesTokens && matchesQuery;
          })
          .toList(growable: false);
    }

    if (query.minPrice != null) {
      results = results
          .where((service) => service.basePriceInDollars >= query.minPrice!)
          .toList(growable: false);
    }

    if (query.maxPrice != null) {
      results = results
          .where((service) => service.basePriceInDollars <= query.maxPrice!)
          .toList(growable: false);
    }

    if (query.hasRatingFilter) {
      final threshold =
          double.tryParse(query.ratingBand!.replaceAll('+', '')) ?? 0;
      results = results
          .where((service) => service.averageRating >= threshold)
          .toList(growable: false);
    }

    return _sortServices(results, query);
  }

  static List<String> _ratingBandsFor(double rating) {
    const thresholds = [3.0, 3.5, 4.0, 4.5, 4.8];
    return thresholds
        .where((value) => rating >= value)
        .map((value) => '${value.toStringAsFixed(1)}+')
        .toList(growable: false);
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
