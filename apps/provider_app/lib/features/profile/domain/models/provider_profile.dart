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

  /// Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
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

  /// Create from JSON from Firestore
  factory ProviderProfile.fromJson(Map<String, dynamic> json) {
    return ProviderProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      profileImageUrl: json['profileImageUrl'],
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      services: List<String>.from(json['services'] ?? []),
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalJobs: json['totalJobs'] ?? 0,
      isOnline: json['isOnline'] ?? false,
      address: json['address'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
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
}

/// Demo provider profile for testing
ProviderProfile get demoProviderProfile => ProviderProfile(
  id: 'provider_demo_123',
  name: 'Rajesh Kumar',
  profileImageUrl: 'https://i.pravatar.cc/150?img=1',
  email: 'rajesh.kumar@example.com',
  phone: '+91 98765 43210',
  services: ['AC Service', 'Electrical Work', 'Plumbing'],
  rating: 4.8,
  totalJobs: 156,
  isOnline: false,
  address: 'Bangalore, Karnataka',
  createdAt: DateTime.now().subtract(const Duration(days: 180)),
  updatedAt: DateTime.now(),
);