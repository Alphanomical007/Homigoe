// ignore_for_file: public_member_api_docs

import 'package:cloud_firestore/cloud_firestore.dart';

class ProviderServiceOffering {
  final String id;
  final String name;
  final String? category;
  final String? description;
  final double? basePrice;
  final int? durationMinutes;
  final DateTime? createdAt;
  final bool isPackage;
  final List<String> includedItems;

  const ProviderServiceOffering({
    required this.id,
    required this.name,
    this.category,
    this.description,
    this.basePrice,
    this.durationMinutes,
    this.createdAt,
    this.isPackage = false,
    this.includedItems = const [],
  });

  ProviderServiceOffering copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    double? basePrice,
    int? durationMinutes,
    DateTime? createdAt,
    bool? isPackage,
    List<String>? includedItems,
  }) {
    return ProviderServiceOffering(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      createdAt: createdAt ?? this.createdAt,
      isPackage: isPackage ?? this.isPackage,
      includedItems: includedItems ?? this.includedItems,
    );
  }

  Map<String, dynamic> toFirestoreMap({bool includeTimestamp = true}) {
    return <String, dynamic>{
      'id': id,
      'name': name,
      if (category != null && category!.isNotEmpty) 'category': category,
      if (description != null && description!.isNotEmpty)
        'description': description,
      if (basePrice != null) 'basePrice': basePrice,
      if (durationMinutes != null) 'durationMinutes': durationMinutes,
      if (includeTimestamp && createdAt != null)
        'createdAt': createdAt!.toIso8601String(),
      'isPackage': isPackage,
      if (includedItems.isNotEmpty) 'includedItems': includedItems,
    };
  }

  Map<String, dynamic> toCacheJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'basePrice': basePrice,
      'durationMinutes': durationMinutes,
      'createdAt': createdAt?.toIso8601String(),
      'isPackage': isPackage,
      'includedItems': includedItems,
    };
  }

  factory ProviderServiceOffering.fromFirestoreMap(Map<String, dynamic> map) {
    final num? basePriceValue = map['basePrice'] as num?;
    final num? basePriceCents = map['basePriceCents'] as num?;
    final double? resolvedBasePrice =
        basePriceValue?.toDouble() ?? (basePriceCents != null ? basePriceCents.toDouble() / 100 : null);

    return ProviderServiceOffering(
      id: (map['id'] as String?) ?? map['name'] as String? ?? '',
      name: (map['name'] as String?) ?? 'Untitled Service',
      category: (map['category'] as String?) ?? (map['categoryName'] as String?),
      description: (map['description'] as String?) ?? (map['detailedDescription'] as String?),
      basePrice: resolvedBasePrice,
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? (map['estimatedDurationMinutes'] as num?)?.toInt(),
      createdAt: _parseDate(map['createdAt']),
      isPackage: (map['isPackage'] as bool?) ?? false,
      includedItems: (map['includedItems'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  factory ProviderServiceOffering.fromCacheJson(Map<String, dynamic> map) {
    return ProviderServiceOffering(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Untitled Service',
      category: map['category'] as String?,
      description: map['description'] as String?,
      basePrice: (map['basePrice'] as num?)?.toDouble(),
      durationMinutes: (map['durationMinutes'] as num?)?.toInt(),
      createdAt: _parseDate(map['createdAt']),
      isPackage: (map['isPackage'] as bool?) ?? false,
      includedItems: (map['includedItems'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }
}
