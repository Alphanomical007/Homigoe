import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

import '../domain/models/main_category.dart';
import '../domain/models/service.dart';
import '../domain/models/sub_category.dart';

class FirestoreCategoryRepository {
  FirestoreCategoryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<MainCategory>> watchMainCategories() {
    final categoriesStream = _firestore
        .collection('categories')
        // .orderBy('order') // Removed to avoid index issues; client-side sort is sufficient
        .snapshots();

    final headingsStream = _firestore.collectionGroup('subcategories').snapshots();

    // Fetch ALL services - we'll filter for isActive in-app since many don't have this field
    final servicesStream = _firestore
        .collection('services')
        .snapshots();

    return Rx.combineLatest3<
          QuerySnapshot<Map<String, dynamic>>,
          QuerySnapshot<Map<String, dynamic>>,
          QuerySnapshot<Map<String, dynamic>>,
          List<MainCategory>
        >(categoriesStream, headingsStream, servicesStream, (
          categorySnapshot,
          headingSnapshot,
          serviceSnapshot,
        ) {
          debugPrint('📂 CategoryRepository: Fetched ${categorySnapshot.docs.length} categories, ${headingSnapshot.docs.length} headings, ${serviceSnapshot.docs.length} services');
          
          final headingDocs = headingSnapshot.docs
              .map((doc) => _HeadingDoc.fromSnapshot(doc))
              .whereType<_HeadingDoc>()
              .toList(growable: false);

          final serviceDocs = serviceSnapshot.docs
              .where((doc) {
                // Filter for active services before parsing
                final data = doc.data();
                final isActive = data['isActive'];
                return isActive == null || isActive == true;
              })
              .map((doc) => _ServiceDoc.fromSnapshot(doc))
              .whereType<_ServiceDoc>()
              .toList(growable: false);

          final gradients = _GradientPalette();
          final icons = _IconPalette();

          var categoryIndex = 0;
          final categories = categorySnapshot.docs
              .map((doc) {
                final data = doc.data();
                final categoryId = doc.id;
                final name = (data['name'] as String?)?.trim();
                if (name == null || name.isEmpty) {
                  return null;
                }

                final order = _toInt(data['order']);
                final description =
                    (data['description'] as String?)?.trim() ?? name;
                final imageUrl = (data['imageUrl'] as String?)?.trim();
                final isActive = data['isActive'] is bool
                    ? data['isActive'] as bool
                    : true;
                final highlights = _stringList(data['highlights']);

                final categoryHeadings =
                    headingDocs
                        .where((heading) => heading.categoryId == categoryId)
                        .toList(growable: false)
                      ..sort((a, b) => a.order.compareTo(b.order));

                final servicesForCategory =
                    serviceDocs
                        .where((service) => service.categoryId == categoryId)
                        .toList(growable: false)
                      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

                final servicesByHeading = <String, List<_ServiceDoc>>{};
                final servicesWithoutHeading = <_ServiceDoc>[];
                for (final service in servicesForCategory) {
                  final headingId = service.headingId;
                  if (headingId == null) {
                    servicesWithoutHeading.add(service);
                    continue;
                  }
                  servicesByHeading
                      .putIfAbsent(headingId, () => <_ServiceDoc>[])
                      .add(service);
                }

                final subCategories = <SubCategory>[];

                for (final heading in categoryHeadings) {
                  final services =
                      servicesByHeading[heading.id]
                          ?.map((item) => item.toDomain())
                          .toList(growable: false) ??
                      const <Service>[];

                  if (services.isEmpty) {
                    continue;
                  }

                  subCategories.add(
                    SubCategory(
                      id: heading.id,
                      parentCategoryId: categoryId,
                      name: heading.name,
                      description: heading.description ?? heading.name,
                      imageUrl:
                          heading.imageUrl ??
                          imageUrl ??
                          _fallbackImageFor(name),
                      displayOrder: heading.order,
                      isActive: heading.isActive,
                      highlights: heading.highlights,
                      services: services,
                    ),
                  );
                }

                if (servicesWithoutHeading.isNotEmpty) {
                  subCategories.add(
                    SubCategory(
                      id: '$categoryId::general',
                      parentCategoryId: categoryId,
                      name: name,
                      description: description,
                      imageUrl: imageUrl ?? _fallbackImageFor(name),
                      displayOrder: -1,
                      isActive: true,
                      highlights: highlights,
                      services: servicesWithoutHeading
                          .map((service) => service.toDomain())
                          .toList(growable: false),
                    ),
                  );
                }

                subCategories.sort(
                  (a, b) => a.displayOrder.compareTo(b.displayOrder),
                );

                final resolvedImage =
                    imageUrl ??
                    subCategories
                        .firstWhere(
                          (sub) => sub.imageUrl.isNotEmpty,
                          orElse: () => subCategories.isNotEmpty
                              ? subCategories.first
                : SubCategory(
                  id: '$categoryId::fallback',
                                  parentCategoryId: categoryId,
                                  name: name,
                                  description: description,
                                  imageUrl: _fallbackImageFor(name),
                                  displayOrder: -1,
                                  isActive: true,
                                  highlights: highlights,
                                  services: const <Service>[],
                                ),
                        )
                        .imageUrl;

                final category = MainCategory(
                  id: categoryId,
                  name: name,
                  description: description,
                  imageUrl: resolvedImage,
                  icon: icons.iconFor(categoryIndex),
                  gradient: gradients.gradientFor(categoryIndex),
                  displayOrder: order,
                  isActive: isActive,
                  highlights: highlights,
                  subCategories: subCategories,
                );

                categoryIndex += 1;
                return category;
              })
              .whereType<MainCategory>()
              .toList(growable: false)
            ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

          return categories;
        })
        .onErrorReturnWith((error, stackTrace) {
          debugPrint('⚠️ Failed to stream categories from Firestore: $error');
          debugPrint('$stackTrace');
          return const <MainCategory>[];
        });
  }
}

class _HeadingDoc {
  _HeadingDoc({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.order,
    required this.isActive,
    required this.imageUrl,
    required this.description,
    required this.highlights,
  });

  final String id;
  final String categoryId;
  final String name;
  final int order;
  final bool isActive;
  final String? imageUrl;
  final String? description;
  final List<String> highlights;

  static _HeadingDoc? fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final parentCategoryId = snapshot.reference.parent.parent?.id;
    if (parentCategoryId == null) {
      return null;
    }
    final data = snapshot.data();
    final name = (data['name'] as String?)?.trim();
    if (name == null || name.isEmpty) {
      return null;
    }
    return _HeadingDoc(
      id: snapshot.id,
      categoryId: parentCategoryId,
      name: name,
      order: _toInt(data['order']),
      isActive: data['isActive'] is bool ? data['isActive'] as bool : true,
      imageUrl: (data['imageUrl'] as String?)?.trim(),
      description: (data['description'] as String?)?.trim(),
      highlights: _stringList(data['highlights']),
    );
  }
}

class _ServiceDoc {
  _ServiceDoc({
    required this.id,
    required this.categoryId,
    required this.headingId,
    required this.sortOrder,
    required this.service,
  });

  final String id;
  final String categoryId;
  final String? headingId;
  final int sortOrder;
  final Service service;

  static _ServiceDoc? fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    final rawCategoryId = (data['categoryId'] as String?)?.trim();
    if (rawCategoryId == null || rawCategoryId.isEmpty) {
      return null;
    }

    final headingId = (data['headingId'] as String?)?.trim();
    final name =
        (data['serviceName'] as String?)?.trim() ??
        (data['name'] as String?)?.trim();
    if (name == null || name.isEmpty) {
      return null;
    }

    final description =
        (data['detailedDescription'] as String?)?.trim() ??
        (data['description'] as String?)?.trim() ??
        '';
    final basePriceCents = _toInt(data['basePriceCents'], allowNegative: false);
    final durationMinutes = _toInt(
      data['estimatedDurationMinutes'],
      fallback: 60,
      allowNegative: false,
    );
    final rating = _toDouble(data['averageRating']);
    final reviewCount = _toInt(data['totalBookings'], allowNegative: false);
    final isPopular = data['isPopular'] is bool
        ? data['isPopular'] as bool
        : _stringList(data['tags']).contains('popular');
    final isRemote = data['isRemote'] is bool
        ? data['isRemote'] as bool
        : (_stringList(data['tags']).contains('remote') || _stringList(data['tags']).contains('online'));
    final badges = _stringList(data['badges']);
    final includes = _stringList(data['includes']);
    final imageUrl = _resolveImage(data);

    final service = Service(
      id: snapshot.id,
  subCategoryId: headingId ?? '$rawCategoryId::general',
      name: name,
      description: description,
      imageUrl: imageUrl,
      basePrice: basePriceCents / 100,
      durationMinutes: durationMinutes,
      rating: rating,
      reviewCount: reviewCount,
      isPopular: isPopular,
      isNew: false,
      isRemote: isRemote,
      includes: includes,
      badges: badges,
      variants: const [],
      sortOrder: _toInt(data['order']),
    );

    return _ServiceDoc(
      id: snapshot.id,
      categoryId: rawCategoryId,
      headingId: headingId?.isEmpty ?? true ? null : headingId,
      sortOrder: service.sortOrder,
      service: service,
    );
  }

  Service toDomain() => service;
}

class _GradientPalette {
  final List<Gradient> _gradients = const [
    LinearGradient(
      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFFf7971e), Color(0xFFffd200)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFF00c6ff), Color(0xFF0072ff)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFF43cea2), Color(0xFF185a9d)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFFff512f), Color(0xFFdd2476)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFF141E30), Color(0xFF243B55)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ];

  Gradient gradientFor(int index) {
    if (_gradients.isEmpty) {
      return const LinearGradient(colors: [Colors.blueGrey, Colors.black26]);
    }
    return _gradients[index % _gradients.length];
  }
}

class _IconPalette {
  final List<IconData> _icons = const [
    Icons.cleaning_services,
    Icons.handyman,
    Icons.spa,
    Icons.home_repair_service,
    Icons.plumbing,
    Icons.apartment,
    Icons.electrical_services,
    Icons.construction,
    Icons.brush,
    Icons.build,
  ];

  IconData iconFor(int index) {
    if (_icons.isEmpty) {
      return Icons.apps;
    }
    return _icons[index % _icons.length];
  }
}

int _toInt(Object? value, {int fallback = 0, bool allowNegative = true}) {
  if (value is int) {
    return allowNegative ? value : max(0, value);
  }
  if (value is num) {
    final intValue = value.round();
    return allowNegative ? intValue : max(0, intValue);
  }
  return allowNegative ? fallback : max(0, fallback);
}

double _toDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return 0;
}

List<String> _stringList(Object? value) {
  if (value is Iterable) {
    return value
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
  return const <String>[];
}

String _resolveImage(Map<String, dynamic> data) {
  final candidates = <String?>[
    data['primaryImageUrl'] as String?,
    data['imageUrl'] as String?,
    data['icon'] as String?,
  ];
  for (final candidate in candidates) {
    final value = candidate?.trim();
    if (value != null && value.startsWith('http')) {
      return value;
    }
  }
  final imagesField = data['images'];
  if (imagesField is Iterable) {
    for (final item in imagesField) {
      if (item is String && item.trim().startsWith('http')) {
        return item.trim();
      }
    }
  }
  return _fallbackImageFor((data['category'] as String?) ?? 'Service');
}

String _fallbackImageFor(String seed) {
  final hash = seed.hashCode.abs();
  final index = hash % _fallbackImages.length;
  return _fallbackImages[index];
}

const List<String> _fallbackImages = <String>[
  'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=900&q=80',
  'https://images.unsplash.com/photo-1481349518771-20055b2a7b24?auto=format&fit=crop&w=900&q=80',
  'https://images.unsplash.com/photo-1450101215322-bf5cd27642fc?auto=format&fit=crop&w=900&q=80',
  'https://images.unsplash.com/photo-1520880867055-1e30d1cb001c?auto=format&fit=crop&w=900&q=80',
  'https://images.unsplash.com/photo-1523475472560-d2df97ec485c?auto=format&fit=crop&w=900&q=80',
  'https://images.unsplash.com/photo-1520880867055-1e30d1cb001c?auto=format&fit=crop&w=900&q=80',
  'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&w=900&q=80',
];
