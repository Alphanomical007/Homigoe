import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Service model representing services offered in the Homigo platform
/// 
/// This model handles service data including:
/// - Basic service information (name, description)
/// - Pricing structure with flexible models
/// - Icon representation for UI
/// - Firestore integration for data persistence
class ServiceModel {
  /// Unique identifier for the service
  final String id;
  
  /// Display name of the service
  final String serviceName;
  
  /// Detailed description of the service
  final String description;
  
  /// Base price for the service (in cents to avoid floating point issues)
  final int basePrice;
  
  /// Pricing model type: 'fixed', 'hourly', 'per_item', or 'quote_based'
  final String priceModel;
  
  /// Additional pricing details or description
  final String priceDetails;
  
  /// Icon name for UI display (Material Icons or custom asset)
  final String icon;
  
  /// Category of the service (e.g., 'Cleaning', 'Plumbing', 'Electrical')
  final String category;
  
  /// Whether this service is currently active and bookable
  final bool isActive;
  
  /// Average rating for this service (0.0 to 5.0)
  final double averageRating;
  
  /// Total number of bookings for this service
  final int totalBookings;
  
  /// Estimated duration in minutes for the service
  final int estimatedDurationMinutes;
  
  /// List of required skills/qualifications for providers
  final List<String> requiredSkills;
  
  /// Timestamp when the service was created
  final DateTime createdAt;
  
  /// Timestamp when the service was last updated
  final DateTime updatedAt;

  /// Optional geo location of the service for distance filtering
  final GeoPoint? location;

  /// Geohash for spatial querying
  final String? geohash;

  /// Precomputed search tokens for prefix and keyword search
  final List<String> searchTokens;

  /// Rating buckets (e.g. ["4.0+", "4.5+"]) for server-side filtering
  final List<String> ratingBands;

  /// Distance from the active search origin in kilometres (derived at runtime)
  final double? distanceKm;

  const ServiceModel({
    required this.id,
    required this.serviceName,
    required this.description,
    required this.basePrice,
    required this.priceModel,
    this.priceDetails = '',
    required this.icon,
    required this.category,
    this.isActive = true,
    this.averageRating = 0.0,
    this.totalBookings = 0,
    this.estimatedDurationMinutes = 60,
    this.requiredSkills = const [],
    required this.createdAt,
    required this.updatedAt,
    this.location,
    this.geohash,
    this.searchTokens = const [],
    this.ratingBands = const [],
    this.distanceKm,
  });

  /// Creates a ServiceModel from a Firestore document snapshot
  factory ServiceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw Exception('Service document data is null');
    }

    return ServiceModel.fromJson(data, id: snapshot.id);
  }

  /// Creates a ServiceModel from JSON data
  factory ServiceModel.fromJson(Map<String, dynamic> json, {String? id}) {
    return ServiceModel(
      id: id ?? json['id'] ?? '',
      serviceName: json['serviceName'] ?? '',
      description: json['description'] ?? '',
      basePrice: (json['basePrice'] ?? 0) is int 
          ? json['basePrice'] 
          : (json['basePrice'] as num).toInt(),
      priceModel: json['priceModel'] ?? 'fixed',
      priceDetails: json['priceDetails'] ?? '',
      icon: json['icon'] ?? 'build',
      category: json['category'] ?? 'General',
      isActive: json['isActive'] ?? true,
      averageRating: (json['averageRating'] ?? 0.0) is double 
          ? json['averageRating'] 
          : (json['averageRating'] as num).toDouble(),
      totalBookings: (json['totalBookings'] ?? 0) is int 
          ? json['totalBookings'] 
          : (json['totalBookings'] as num).toInt(),
      estimatedDurationMinutes: (json['estimatedDurationMinutes'] ?? 60) is int 
          ? json['estimatedDurationMinutes'] 
          : (json['estimatedDurationMinutes'] as num).toInt(),
      requiredSkills: List<String>.from(json['requiredSkills'] ?? []),
      createdAt: json['createdAt'] != null 
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? (json['updatedAt'] as Timestamp).toDate()
      : DateTime.now(),
    location: json['location'] is GeoPoint ? json['location'] as GeoPoint : null,
    geohash: json['geohash'] as String?,
    searchTokens: List<String>.from(json['searchTokens'] ?? const <String>[]),
    ratingBands: List<String>.from(json['ratingBands'] ?? const <String>[]),
    );
  }

  /// Converts the ServiceModel to JSON for Firestore storage
  Map<String, dynamic> toJson() {
    return {
      'serviceName': serviceName,
      'description': description,
      'basePrice': basePrice,
      'priceModel': priceModel,
      'priceDetails': priceDetails,
      'icon': icon,
      'category': category,
      'isActive': isActive,
      'averageRating': averageRating,
      'totalBookings': totalBookings,
      'estimatedDurationMinutes': estimatedDurationMinutes,
      'requiredSkills': requiredSkills,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      if (location != null) 'location': location,
      if (geohash != null) 'geohash': geohash,
      if (searchTokens.isNotEmpty) 'searchTokens': searchTokens,
      if (ratingBands.isNotEmpty) 'ratingBands': ratingBands,
    };
  }

  /// Converts the ServiceModel to Firestore document format
  Map<String, Object?> toFirestore() {
    return toJson();
  }

  /// Creates a copy of the service with updated fields
  ServiceModel copyWith({
    String? id,
    String? serviceName,
    String? description,
    int? basePrice,
    String? priceModel,
    String? priceDetails,
    String? icon,
    String? category,
    bool? isActive,
    double? averageRating,
    int? totalBookings,
    int? estimatedDurationMinutes,
    List<String>? requiredSkills,
    DateTime? createdAt,
    DateTime? updatedAt,
    GeoPoint? location,
    String? geohash,
    List<String>? searchTokens,
    List<String>? ratingBands,
    double? distanceKm,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      priceModel: priceModel ?? this.priceModel,
      priceDetails: priceDetails ?? this.priceDetails,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      averageRating: averageRating ?? this.averageRating,
      totalBookings: totalBookings ?? this.totalBookings,
      estimatedDurationMinutes: estimatedDurationMinutes ?? this.estimatedDurationMinutes,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      location: location ?? this.location,
      geohash: geohash ?? this.geohash,
      searchTokens: searchTokens ?? this.searchTokens,
      ratingBands: ratingBands ?? this.ratingBands,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }

  /// Gets the base price in dollars (from cents)
  double get basePriceInDollars => basePrice / 100.0;

  /// Gets a formatted price string
  String get formattedBasePrice {
    final price = basePriceInDollars;
    switch (priceModel) {
      case 'hourly':
        return '\$${price.toStringAsFixed(2)}/hr';
      case 'per_item':
        return '\$${price.toStringAsFixed(2)}/item';
      case 'quote_based':
        return 'Get Quote';
      case 'fixed':
      default:
        return '\$${price.toStringAsFixed(2)}';
    }
  }

  /// Gets a human-readable rating string
  String get ratingText {
    if (totalBookings == 0) return 'New Service';
    return '${averageRating.toStringAsFixed(1)} ⭐ ($totalBookings reviews)';
  }

  /// Gets estimated duration as a formatted string
  String get formattedDuration {
    if (estimatedDurationMinutes < 60) {
      return '${estimatedDurationMinutes}min';
    }
    final hours = estimatedDurationMinutes ~/ 60;
    final minutes = estimatedDurationMinutes % 60;
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes}min';
  }

  /// Returns a copy with an updated derived distance value.
  ServiceModel withDistance(double? km) => copyWith(distanceKm: km);

  /// Calculates distance in kilometres from the provided position if the
  /// service has a location associated with it.
  double? distanceTo(double latitude, double longitude) {
    final loc = location;
    if (loc == null) return null;
    const earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(latitude - loc.latitude);
    final dLon = _degreesToRadians(longitude - loc.longitude);
    final lat1 = _degreesToRadians(loc.latitude);
    final lat2 = _degreesToRadians(latitude);

    final a =
        (math.sin(dLat / 2) * math.sin(dLat / 2)) +
            (math.sin(dLon / 2) * math.sin(dLon / 2) * math.cos(lat1) * math.cos(lat2));
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _degreesToRadians(double degrees) => degrees * (math.pi / 180);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ServiceModel &&
        other.id == id &&
        other.serviceName == serviceName &&
        other.description == description &&
        other.basePrice == basePrice &&
        other.priceModel == priceModel &&
        other.icon == icon &&
        other.category == category &&
        other.isActive == isActive &&
        other.averageRating == averageRating &&
        other.totalBookings == totalBookings &&
        other.estimatedDurationMinutes == estimatedDurationMinutes &&
        other.requiredSkills.toString() == requiredSkills.toString() &&
        other.createdAt == createdAt &&
    other.updatedAt == updatedAt &&
    other.geohash == geohash &&
    other.location == location &&
    other.searchTokens.toString() == searchTokens.toString() &&
    other.ratingBands.toString() == ratingBands.toString();
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      serviceName,
      description,
      basePrice,
      priceModel,
      icon,
      category,
      isActive,
      averageRating,
      totalBookings,
      estimatedDurationMinutes,
      requiredSkills,
      createdAt,
      updatedAt,
      location,
      geohash,
      searchTokens,
      ratingBands,
    );
  }

  @override
  String toString() {
    return 'ServiceModel(id: $id, serviceName: $serviceName, category: $category, basePrice: $basePrice, priceModel: $priceModel)';
  }
}

/// Enum for different pricing models
enum PricingModel {
  fixed('fixed', 'Fixed Price'),
  hourly('hourly', 'Hourly Rate'),
  perItem('per_item', 'Per Item'),
  quoteBased('quote_based', 'Quote Based');

  const PricingModel(this.value, this.displayName);
  
  final String value;
  final String displayName;

  static PricingModel fromString(String value) {
    return PricingModel.values.firstWhere(
      (model) => model.value == value,
      orElse: () => PricingModel.fixed,
    );
  }
}