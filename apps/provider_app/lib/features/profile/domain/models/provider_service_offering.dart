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

  const ProviderServiceOffering({
    required this.id,
    required this.name,
    this.category,
    this.description,
    this.basePrice,
    this.durationMinutes,
    this.createdAt,
  });

  ProviderServiceOffering copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    double? basePrice,
    int? durationMinutes,
    DateTime? createdAt,
  }) {
    return ProviderServiceOffering(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      createdAt: createdAt ?? this.createdAt,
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
    };
  }

  factory ProviderServiceOffering.fromFirestoreMap(Map<String, dynamic> map) {
    return ProviderServiceOffering(
      id: (map['id'] as String?) ?? map['name'] as String? ?? '',
      name: (map['name'] as String?) ?? 'Untitled Service',
      category: map['category'] as String?,
      description: map['description'] as String?,
      basePrice: (map['basePrice'] as num?)?.toDouble(),
      durationMinutes: (map['durationMinutes'] as num?)?.toInt(),
      createdAt: _parseDate(map['createdAt']),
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
