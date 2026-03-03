import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Service model representing services offered in the Homigoe platform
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
  
  /// ISO currency code for price formatting (e.g., INR, USD)
  final String currency;
  
  /// Additional pricing details or description
  final String priceDetails;
  
  /// Icon name for UI display (Material Icons or custom asset)
  final String icon;
  
  /// Category of the service (e.g., 'Cleaning', 'Plumbing', 'Electrical')
  final String category;
  
  /// Whether this service is currently active and bookable
  final bool isActive;

  /// Whether this service can be performed remotely
  final bool isRemote;
  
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

  /// Optional canonical provider identity for provider-first UX flows.
  final String? providerId;

  /// Optional provider display information.
  final String? providerName;
  final String? providerPhotoUrl;
  final bool providerVerified;
  final bool providerOnline;
  final double? providerRating;

  const ServiceModel({
    required this.id,
    required this.serviceName,
    required this.description,
    required this.basePrice,
    required this.priceModel,
    this.currency = 'INR',
    this.priceDetails = '',
    required this.icon,
    required this.category,
    this.isActive = true,
    this.isRemote = false,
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
    this.providerId,
    this.providerName,
    this.providerPhotoUrl,
    this.providerVerified = false,
    this.providerOnline = false,
    this.providerRating,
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
    final pricingRaw = json['pricing'];
    final Map<String, dynamic>? pricing = pricingRaw is Map
      ? Map<String, dynamic>.from(pricingRaw)
      : null;

    final durationRaw = json['duration'];
    final Map<String, dynamic>? duration = durationRaw is Map
      ? Map<String, dynamic>.from(durationRaw)
      : null;

    final String resolvedId = id ?? _readString(json['id']) ?? '';
    final String serviceName =
      _readString(json['serviceName']) ?? _readString(json['name']) ?? '';
    final String description =
      _readString(json['description']) ??
      _readString(json['detailedDescription']) ??
      '';

    final int basePrice = _readPrice(json['basePrice']) ??
      _readPrice(pricing?['basePrice']) ??
      0;

    final String priceModel = (_readString(json['priceModel']) ??
        _readString(pricing?['model']) ??
        'fixed')
      .toLowerCase();

    final String currency = (_readString(json['currency']) ??
        _readString(pricing?['currency']) ??
        'INR')
      .toUpperCase();

    final String priceDetails = _readString(json['priceDetails']) ??
      _readString(pricing?['priceDetails']) ??
      _buildPriceDetails(pricing, currency, basePrice);

    final String category = _readString(json['category']) ??
      _readString(json['categoryName']) ??
      'General';

    final double averageRating = _readDouble(json['averageRating']) ??
      _readDouble(json['rating']) ??
      0.0;

    final int totalBookings = _readInt(json['totalBookings']) ??
      _readInt(json['bookingCount']) ??
      _readInt(json['reviewCount']) ??
      0;

    final int estimatedDurationMinutes =
      _readInt(json['estimatedDurationMinutes']) ??
      _deriveDurationMinutes(duration) ??
      60;

    final List<String> requiredSkills =
      _readStringList(json['requiredSkills']) ??
      _readStringList(json['requirements']) ??
      const <String>[];

    final List<String> searchTokens =
      _readStringList(json['searchTokens']) ??
      _readStringList(json['tags']) ??
      const <String>[];

    final List<String> ratingBands =
      _readStringList(json['ratingBands']) ??
      _ratingBandsFor(averageRating);

    final String? providerId =
      _readString(json['providerId']) ??
      _readString(json['provider_id']) ??
      _readString(json['assignedProviderId']) ??
      _readString((json['provider'] is Map)
        ? (json['provider'] as Map)['id']
        : null);

    final String? providerName =
      _readString(json['providerName']) ??
      _readString((json['provider'] is Map)
        ? (json['provider'] as Map)['name']
        : null);

    final String? providerPhotoUrl =
      _readString(json['providerPhotoUrl']) ??
      _readString((json['provider'] is Map)
        ? (json['provider'] as Map)['photoUrl']
        : null);

    final bool providerVerified =
      _readBool(json['providerVerified']) ??
      _readBool((json['provider'] is Map)
        ? (json['provider'] as Map)['isVerified']
        : null) ??
      false;

    final bool providerOnline =
      _readBool(json['providerOnline']) ??
      _readBool((json['provider'] is Map)
        ? (json['provider'] as Map)['isOnline']
        : null) ??
      false;

    final double? providerRating =
      _readDouble(json['providerRating']) ??
      _readDouble((json['provider'] is Map)
        ? (json['provider'] as Map)['rating']
        : null);

    return ServiceModel(
      id: resolvedId,
      serviceName: serviceName,
      description: description,
      basePrice: basePrice,
      priceModel: priceModel,
      currency: currency,
      priceDetails: priceDetails,
      icon: _readString(json['icon']) ?? _iconForCategory(category),
      category: category,
      isActive: _readBool(json['isActive']) ?? true,
      isRemote: _readBool(json['isRemote']) ?? _readStringList(json['searchTokens'])?.contains('remote') ?? false,
      averageRating: averageRating,
      totalBookings: totalBookings,
      estimatedDurationMinutes: estimatedDurationMinutes,
      requiredSkills: requiredSkills,
      createdAt: _readDateTime(json['createdAt']) ?? DateTime.now(),
      updatedAt: _readDateTime(json['updatedAt']) ?? DateTime.now(),
      location: json['location'] is GeoPoint ? json['location'] as GeoPoint : null,
      geohash: _readString(json['geohash']) ?? _readString(json['geoHash']),
      searchTokens: searchTokens,
      ratingBands: ratingBands,
      providerId: providerId,
      providerName: providerName,
      providerPhotoUrl: providerPhotoUrl,
      providerVerified: providerVerified,
      providerOnline: providerOnline,
      providerRating: providerRating,
    );
  }

  /// Converts the ServiceModel to JSON for Firestore storage
  Map<String, dynamic> toJson() {
    return {
      'serviceName': serviceName,
      'description': description,
      'basePrice': basePrice,
      'priceModel': priceModel,
      'currency': currency,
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
      if (providerId != null) 'providerId': providerId,
      if (providerName != null) 'providerName': providerName,
      if (providerPhotoUrl != null) 'providerPhotoUrl': providerPhotoUrl,
      'providerVerified': providerVerified,
      'providerOnline': providerOnline,
      if (providerRating != null) 'providerRating': providerRating,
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
    String? currency,
    String? priceDetails,
    String? icon,
    String? category,
    bool? isActive,
    bool? isRemote,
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
    String? providerId,
    String? providerName,
    String? providerPhotoUrl,
    bool? providerVerified,
    bool? providerOnline,
    double? providerRating,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      priceModel: priceModel ?? this.priceModel,
      currency: currency ?? this.currency,
      priceDetails: priceDetails ?? this.priceDetails,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      isRemote: isRemote ?? this.isRemote,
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
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      providerPhotoUrl: providerPhotoUrl ?? this.providerPhotoUrl,
      providerVerified: providerVerified ?? this.providerVerified,
      providerOnline: providerOnline ?? this.providerOnline,
      providerRating: providerRating ?? this.providerRating,
    );
  }

  /// Gets the base price in dollars (from cents)
  double get basePriceInDollars => basePrice / 100.0;

  /// Currency symbol helper derived from ISO code.
  String get currencySymbol {
    return _symbolForCurrency(currency);
  }

  /// Gets a formatted price string
  String get formattedBasePrice {
    final price = basePriceInDollars;
    final priceText = price.truncateToDouble() == price
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(2);
    final symbol = currencySymbol;

    switch (priceModel) {
      case 'hourly':
        return '$symbol$priceText/hr';
      case 'per_item':
        return '$symbol$priceText/item';
      case 'quote_based':
        return 'Get Quote';
      case 'subscription':
      case 'package':
      case 'project':
      case 'flat-rate':
      case 'visit-based':
      case 'fixed':
      default:
        return '$symbol$priceText';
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
        other.currency == currency &&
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
    other.ratingBands.toString() == ratingBands.toString() &&
    other.providerId == providerId &&
    other.providerName == providerName &&
    other.providerPhotoUrl == providerPhotoUrl &&
    other.providerVerified == providerVerified &&
    other.providerOnline == providerOnline &&
    other.providerRating == providerRating;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      serviceName,
      description,
      basePrice,
      priceModel,
      currency,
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
      providerId,
      providerName,
      providerPhotoUrl,
      providerVerified,
      providerOnline,
      providerRating,
    ]);
  }

  @override
  String toString() {
    return 'ServiceModel(id: $id, serviceName: $serviceName, category: $category, basePrice: $basePrice, priceModel: $priceModel)';
  }

  static String? _readString(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    return value.toString();
  }

  static double? _readDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      final sanitized = value.replaceAll(RegExp(r'[^0-9\-\.]+'), '');
      if (sanitized.isEmpty) {
        return null;
      }
      return double.tryParse(sanitized);
    }
    return null;
  }

  static int? _readInt(dynamic value) {
    final parsed = _readDouble(value);
    if (parsed == null) {
      return null;
    }
    return parsed.round();
  }

  static bool? _readBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == 'yes' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == 'no' || normalized == '0') {
        return false;
      }
    }
    if (value is num) {
      if (value == 1) return true;
      if (value == 0) return false;
    }
    return null;
  }

  static int? _readPrice(dynamic value) {
    final parsed = _readDouble(value);
    if (parsed == null) {
      return null;
    }
    final magnitude = parsed.abs();
    if (magnitude >= 100000) {
      return parsed.round();
    }
    return (parsed * 100).round();
  }

  static DateTime? _readDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static List<String>? _readStringList(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is Iterable) {
      final list = value
          .map(_readString)
          .whereType<String>()
          .where((item) => item.isNotEmpty)
          .toList(growable: false);
      return list.isEmpty ? null : list;
    }
    if (value is Map) {
      final list = value.values
          .map(_readString)
          .whereType<String>()
          .where((item) => item.isNotEmpty)
          .toList(growable: false);
      return list.isEmpty ? null : list;
    }
    final single = _readString(value);
    if (single == null || single.isEmpty) {
      return null;
    }
    return <String>[single];
  }

  static String _buildPriceDetails(
    Map<String, dynamic>? pricing,
    String currency,
    int basePrice,
  ) {
    final symbol = _symbolForCurrency(currency);
    if (pricing == null) {
      if (basePrice <= 0) {
        return '';
      }
      return 'From $symbol${_formatMinorUnits(basePrice)}';
    }

    final frequency = _readString(pricing['frequency']);
    if (frequency != null && basePrice > 0) {
      return '$symbol${_formatMinorUnits(basePrice)} / $frequency';
    }

    final breakdown = pricing['priceBreakdown'];
    if (breakdown is Map && breakdown.isNotEmpty) {
      final parts = <String>[];
      breakdown.forEach((key, value) {
        final amount = _readPrice(value);
        if (amount != null && amount > 0) {
          parts.add('$key $symbol${_formatMinorUnits(amount)}');
        }
      });
      if (parts.isNotEmpty) {
        return parts.join(' · ');
      }
    }

    if (basePrice > 0) {
      return 'From $symbol${_formatMinorUnits(basePrice)}';
    }

    final label = _readString(pricing['priceDetails']);
    return label ?? '';
  }

  static String _formatMinorUnits(int amount) {
    final value = amount / 100.0;
    return value.truncateToDouble() == value
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  static String _symbolForCurrency(String currencyCode) {
    switch (currencyCode.toUpperCase()) {
      case 'INR':
        return '₹';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'AUD':
        return 'A\$';
      default:
        return '${currencyCode.toUpperCase()} ';
    }
  }

  static int? _deriveDurationMinutes(Map<String, dynamic>? duration) {
    if (duration == null || duration.isEmpty) {
      return null;
    }
    final min = _readDouble(duration['min']);
    final max = _readDouble(duration['max']);
    if (min == null && max == null) {
      return null;
    }
    final average =
        max == null ? min! : min == null ? max : (min + max) / 2;
    final unit = _readString(duration['unit'])?.toLowerCase();
    if (unit == 'hour' || unit == 'hours') {
      return (average * 60).round();
    }
    return average.round();
  }

  static List<String> _ratingBandsFor(double rating) {
    const thresholds = <double>[3.0, 3.5, 4.0, 4.5, 4.8];
    return thresholds
        .where((value) => rating >= value)
        .map((value) => '${value.toStringAsFixed(1)}+')
        .toList(growable: false);
  }

  static String _iconForCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('clean')) {
      return 'cleaning_services';
    }
    if (normalized.contains('plumb')) {
      return 'plumbing';
    }
    if (normalized.contains('electric')) {
      return 'electrical_services';
    }
    if (normalized.contains('beauty') || normalized.contains('groom')) {
      return 'content_cut';
    }
    if (normalized.contains('smart') || normalized.contains('home')) {
      return 'home';
    }
    if (normalized.contains('water')) {
      return 'water_damage';
    }
    if (normalized.contains('tech') || normalized.contains('computer')) {
      return 'computer';
    }
    if (normalized.contains('moving') || normalized.contains('delivery')) {
      return 'local_shipping';
    }
    if (normalized.contains('education') || normalized.contains('tutor')) {
      return 'school';
    }
    return 'miscellaneous_services';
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