import 'package:cloud_firestore/cloud_firestore.dart';

/// Provider profile model
class ProviderProfile {
  final String id;
  final String name;
  final String? profileImageUrl;
  final String email;
  final String phone;
  final List<String> services;
  final double rating;
  final int totalJobs;
  final bool isOnline;
  final String? address;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProviderProfile({
    required this.id,
    required this.name,
    this.profileImageUrl,
    required this.email,
    required this.phone,
    required this.services,
    this.rating = 0.0,
    this.totalJobs = 0,
    this.isOnline = false,
    this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create a copy of this profile with updated fields
  ProviderProfile copyWith({
    String? id,
    String? name,
    String? profileImageUrl,
    String? email,
    String? phone,
    List<String>? services,
    double? rating,
    int? totalJobs,
    bool? isOnline,
    String? address,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProviderProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      services: services ?? this.services,
      rating: rating ?? this.rating,
      totalJobs: totalJobs ?? this.totalJobs,
      isOnline: isOnline ?? this.isOnline,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to cache-friendly JSON
  Map<String, dynamic> toCacheJson() {
    return {
      'id': id,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'email': email,
      'phone': phone,
      'services': services,
      'rating': rating,
      'totalJobs': totalJobs,
      'isOnline': isOnline,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestoreMap({bool includeTimestamps = true}) {
    return {
      'name': name,
      'profileImageUrl': profileImageUrl,
      'email': email,
      'phone': phone,
      'services': services,
      'rating': rating,
      'totalJobs': totalJobs,
      'isOnline': isOnline,
      'address': address,
      if (includeTimestamps)
        'createdAt': Timestamp.fromDate(createdAt),
      if (includeTimestamps)
        'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Create from cache JSON
  factory ProviderProfile.fromCacheJson(Map<String, dynamic> json) {
    return ProviderProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      profileImageUrl: json['profileImageUrl'],
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      services: List<String>.from(json['services'] ?? const <String>[]),
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalJobs: json['totalJobs'] ?? 0,
      isOnline: json['isOnline'] ?? false,
      address: json['address'],
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(json['updatedAt']) ?? DateTime.now(),
    );
  }

  /// Create from Firestore document data
  factory ProviderProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Provider profile document ${doc.id} is empty');
    }

    return ProviderProfile(
      id: data['id'] as String? ?? doc.id,
      name: data['name'] as String? ?? '',
      profileImageUrl: data['profileImageUrl'] as String?,
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      services: List<String>.from(data['services'] as List<dynamic>? ?? const <String>[]),
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      totalJobs: (data['totalJobs'] as num?)?.toInt() ?? 0,
      isOnline: data['isOnline'] as bool? ?? false,
      address: data['address'] as String?,
      createdAt: _parseDate(data['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(data['updatedAt']) ?? DateTime.now(),
    );
  }

  /// Get formatted rating text
  String get ratingText {
    if (totalJobs == 0) return 'New Provider';
    return '${rating.toStringAsFixed(1)} ⭐ ($totalJobs reviews)';
  }

  /// Get availability status text
  String get statusText => isOnline ? 'Online' : 'Offline';

  /// Get services as formatted string
  String get servicesText {
    if (services.isEmpty) return 'No services';
    if (services.length <= 3) {
      return services.join(', ');
    }
    return '${services.take(2).join(', ')} +${services.length - 2} more';
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }

  /// Provide rich demo data so the dashboard can render when Firestore is disabled.
  factory ProviderProfile.demo() {
    final now = DateTime.now();
    return ProviderProfile(
      id: 'demo-provider',
      name: 'Demo Home Services',
      profileImageUrl: null,
      email: 'demo.provider@homigo.com',
      phone: '+91 98765 43210',
      services: const [
        'Premium Home Cleaning',
        'Deep Sanitization',
        'Appliance Repair',
      ],
      rating: 4.8,
      totalJobs: 486,
      isOnline: true,
      address: '9th Cross, Indiranagar, Bengaluru',
      createdAt: now.subtract(const Duration(days: 400)),
      updatedAt: now,
    );
  }
}
