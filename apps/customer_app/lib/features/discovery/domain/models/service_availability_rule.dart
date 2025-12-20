import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceAvailabilityRule {
  final String id;
  final String serviceType;
  final String? serviceId;
  final LocationRule location;
  final bool isActive;
  final DateTime? updatedAt;

  ServiceAvailabilityRule({
    required this.id,
    required this.serviceType,
    this.serviceId,
    required this.location,
    required this.isActive,
    this.updatedAt,
  });

  factory ServiceAvailabilityRule.fromJson(Map<String, dynamic> json) {
    return ServiceAvailabilityRule(
      id: json['id'] as String,
      serviceType: json['serviceType'] as String,
      serviceId: json['serviceId'] as String?,
      location: LocationRule.fromJson(json['location'] as Map<String, dynamic>),
      isActive: json['isActive'] as bool? ?? true,
      updatedAt: _parseTimestamp(json['updatedAt']),
    );
  }

  factory ServiceAvailabilityRule.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ServiceAvailabilityRule.fromJson({
      'id': doc.id,
      ...data,
    });
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}

class LocationRule {
  final String name;
  final double lat;
  final double lng;
  final double radiusKm;

  LocationRule({
    required this.name,
    required this.lat,
    required this.lng,
    required this.radiusKm,
  });

  factory LocationRule.fromJson(Map<String, dynamic> json) {
    return LocationRule(
      name: json['name'] as String? ?? 'Unknown',
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      radiusKm: (json['radiusKm'] as num).toDouble(),
    );
  }
}
