import 'package:cloud_firestore/cloud_firestore.dart';

import 'provider_portfolio_item.dart';
import 'provider_service_offering.dart';

/// Provider profile model
class ProviderProfile {
  final String id;
  final String name;
  final String? profileImageUrl;
  final String email;
  final String phone;
  final List<String> services;
  final List<ProviderServiceOffering> serviceCatalog;
  final List<ProviderPortfolioItem> portfolio;
  final String? bio;
  final double? hourlyRate;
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
    this.serviceCatalog = const <ProviderServiceOffering>[],
    this.portfolio = const <ProviderPortfolioItem>[],
    this.bio,
    this.hourlyRate,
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
    List<ProviderServiceOffering>? serviceCatalog,
    List<ProviderPortfolioItem>? portfolio,
    String? bio,
    double? hourlyRate,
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
      serviceCatalog: serviceCatalog ?? this.serviceCatalog,
      portfolio: portfolio ?? this.portfolio,
      bio: bio ?? this.bio,
      hourlyRate: hourlyRate ?? this.hourlyRate,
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
      'serviceCatalog': serviceCatalog
          .map((ProviderServiceOffering e) => e.toCacheJson())
          .toList(),
        'portfolio': portfolio
          .map((ProviderPortfolioItem e) => e.toCacheJson())
          .toList(),
      'bio': bio,
      'hourlyRate': hourlyRate,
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
      'serviceCatalog': serviceCatalog
          .map(
            (ProviderServiceOffering e) =>
                e.toFirestoreMap(includeTimestamp: includeTimestamps),
          )
          .toList(),
      if (portfolio.isNotEmpty)
        'portfolio': portfolio
            .map((ProviderPortfolioItem e) => e.toFirestoreMap())
            .toList(),
      if (portfolio.isNotEmpty)
        'workSamples': portfolio
            .map((ProviderPortfolioItem e) => e.toFirestoreMap())
            .toList(),
      'bio': bio,
      if (hourlyRate != null) 'hourlyRate': hourlyRate,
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
      serviceCatalog: (json['serviceCatalog'] as List<dynamic>? ?? const <dynamic>[])
          .map((dynamic e) => ProviderServiceOffering.fromCacheJson(
              Map<String, dynamic>.from(e as Map)))
          .toList(),
        portfolio: (json['portfolio'] as List<dynamic>? ?? const <dynamic>[])
          .map((dynamic e) => ProviderPortfolioItem.fromCacheJson(
            Map<String, dynamic>.from(e as Map)))
          .toList(),
      bio: json['bio'] as String?,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble(),
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalJobs: json['totalJobs'] ?? 0,
      isOnline: json['isOnline'] ?? false,
      address: json['address'],
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(json['updatedAt']) ?? DateTime.now(),
    );
  }

  /// Create from Firestore document data
  /// Supports both unified 'users' collection (where providers have role='provider')
  /// and legacy 'providers' collection structure
  factory ProviderProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Provider profile document ${doc.id} is empty');
    }
    
    // Extract name from different possible fields
    String name = '';
    if (data['name'] != null) {
      name = data['name'] as String;
    } else if (data['displayName'] != null) {
      name = data['displayName'] as String;
    } else if (data['profile'] != null) {
      final profile = data['profile'] as Map<String, dynamic>;
      final firstName = profile['firstName'] as String? ?? '';
      final lastName = profile['lastName'] as String? ?? '';
      name = '$firstName $lastName'.trim();
    }

    // Extract phone from different possible fields
    final phone = data['phone'] as String? ?? 
                  data['phoneNumber'] as String? ?? '';

    // Extract email
    final email = data['email'] as String? ?? '';

    // Extract profile image URL
    String? profileImageUrl = data['profileImageUrl'] as String?;
    if (profileImageUrl == null && data['profile'] != null) {
      final profile = data['profile'] as Map<String, dynamic>;
      profileImageUrl = profile['photoURL'] as String?;
    }

    // Extract address
    String? addressText;
    final address = data['address'];
    if (address is String) {
      addressText = address;
    } else if (address is Map && data['profile'] != null) {
      final profile = data['profile'] as Map<String, dynamic>;
      final addr = profile['address'] as Map?;
      if (addr != null) {
        final street = addr['street'] ?? '';
        final city = addr['city'] ?? '';
        final state = addr['state'] ?? '';
        final zipCode = addr['zipCode'] ?? '';
        addressText = '$street, $city, $state $zipCode'.trim();
      }
    }

    // Extract services - could be in different locations
    List<String> services = <String>[];
    final List<ProviderServiceOffering> serviceCatalog = <ProviderServiceOffering>[];
    if (data['services'] != null) {
      services = List<String>.from(data['services'] as List<dynamic>);
    } else if (data['providerDetails'] != null) {
      final providerDetails = data['providerDetails'] as Map<String, dynamic>;
      if (providerDetails['serviceCategories'] != null) {
        services = List<String>.from(providerDetails['serviceCategories'] as List<dynamic>);
      } else if (providerDetails['linkedServices'] != null) {
        services = List<String>.from(providerDetails['linkedServices'] as List<dynamic>);
      }
    }

    if (data['serviceCatalog'] != null) {
      final List<dynamic> catalog = data['serviceCatalog'] as List<dynamic>;
      serviceCatalog.addAll(catalog.map((dynamic entry) {
        return ProviderServiceOffering.fromFirestoreMap(
          Map<String, dynamic>.from(entry as Map),
        );
      }));
      if (services.isEmpty) {
        services.addAll(serviceCatalog.map((ProviderServiceOffering e) => e.name));
      }
    }

    final List<ProviderPortfolioItem> portfolio = <ProviderPortfolioItem>[];

    void addPortfolio(dynamic source) {
      if (source is List) {
        for (final dynamic entry in source) {
          if (entry is String) {
            if (entry.startsWith('http')) {
              portfolio.add(ProviderPortfolioItem(url: entry));
            } else {
              portfolio.add(ProviderPortfolioItem(storagePath: entry));
            }
            continue;
          }
          if (entry is Map<String, dynamic>) {
            portfolio.add(ProviderPortfolioItem.fromFirestoreMap(entry));
          } else if (entry is Map) {
            portfolio.add(ProviderPortfolioItem.fromFirestoreMap(
              Map<String, dynamic>.from(entry),
            ));
          }
        }
      }
    }

    addPortfolio(data['portfolio']);
    addPortfolio(data['workSamples']);
    if (data['providerDetails'] != null &&
        data['providerDetails'] is Map<String, dynamic>) {
      final Map<String, dynamic> providerDetails =
          data['providerDetails'] as Map<String, dynamic>;
      addPortfolio(providerDetails['portfolio']);
      addPortfolio(providerDetails['workSamples']);
    }

    final String? bio = data['bio'] as String? ??
        (data['providerDetails'] is Map<String, dynamic>
            ? (data['providerDetails'] as Map<String, dynamic>)['bio'] as String?
            : null);

    final double? hourlyRate = (data['hourlyRate'] as num?)?.toDouble();

    // Extract rating and total jobs
    double rating = 0.0;
    int totalJobs = 0;
    
    if (data['rating'] != null) {
      rating = (data['rating'] as num).toDouble();
    } else if (data['providerDetails'] != null) {
      final providerDetails = data['providerDetails'] as Map<String, dynamic>;
      rating = (providerDetails['rating'] as num?)?.toDouble() ?? 0.0;
    }

    if (data['totalJobs'] != null) {
      totalJobs = (data['totalJobs'] as num).toInt();
    } else if (data['providerDetails'] != null) {
      final providerDetails = data['providerDetails'] as Map<String, dynamic>;
      totalJobs = (providerDetails['completedJobs'] as num?)?.toInt() ?? 0;
    }

    // Extract online status
    final isOnline = data['isOnline'] as bool? ?? 
                     (data['presenceStatus'] == 'online');

    return ProviderProfile(
      id: data['uid'] as String? ?? data['id'] as String? ?? doc.id,
      name: name.isNotEmpty ? name : 'Unknown Provider',
      profileImageUrl: profileImageUrl,
      email: email,
      phone: phone,
      services: services,
      serviceCatalog: serviceCatalog,
      portfolio: portfolio,
      bio: bio,
      hourlyRate: hourlyRate,
      rating: rating,
      totalJobs: totalJobs,
      isOnline: isOnline,
      address: addressText,
      createdAt: _parseDate(data['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(data['updatedAt']) ?? DateTime.now(),
    );
  }

  /// Factory for demo/test data
  factory ProviderProfile.demo() {
    return ProviderProfile(
      id: 'demo_provider_123',
      name: 'Alex Johnson',
      profileImageUrl: null,
      email: 'alex.johnson@homigo.com',
      phone: '+1-555-0123',
      services: const ['Plumbing', 'Electrical', 'Gas Fitting'],
      serviceCatalog: const <ProviderServiceOffering>[
        ProviderServiceOffering(
          id: 'svc_plumbing',
          name: 'Plumbing Maintenance',
          category: 'Home Services',
          basePrice: 799,
          durationMinutes: 90,
          description: 'Fix leaks, replace faucets, and inspect your plumbing system.',
        ),
        ProviderServiceOffering(
          id: 'svc_electrical',
          name: 'Electrical Repair',
          category: 'Electrical',
          basePrice: 999,
          durationMinutes: 60,
          description: 'Resolve short circuits, install fixtures, and safety checks.',
        ),
      ],
      portfolio: const <ProviderPortfolioItem>[
        ProviderPortfolioItem(
          url: 'https://picsum.photos/800/600?random=901',
          description: 'Kitchen refit with concealed plumbing',
        ),
        ProviderPortfolioItem(
          url: 'https://picsum.photos/800/600?random=902',
          description: 'Emergency electrical repair wrap-up',
        ),
      ],
      bio:
          'Certified handyman with a decade of experience helping homes stay safe and functional.',
      hourlyRate: 499,
      rating: 4.8,
      totalJobs: 127,
      isOnline: true,
      address: '123 Main St, San Francisco, CA 94105',
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      updatedAt: DateTime.now(),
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
}