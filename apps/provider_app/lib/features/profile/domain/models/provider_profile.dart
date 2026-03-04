import 'package:cloud_firestore/cloud_firestore.dart';

import 'provider_portfolio_item.dart';
import 'provider_service_offering.dart';

/// Provider profile model
class ProviderProfile {
  static const Set<String> _canonicalServiceIds = <String>{
    'cleaning',
    'appliance',
    'electrician',
    'plumber',
    'carpentry',
    'painting',
    'beauty',
    'laundry',
    'moving',
    'auto-care',
    'food-delivery',
    'grocery',
    'medicine',
    'travel',
    'mobility',
    'entertainment',
  };

  static const Map<String, String> _serviceAliases = <String, String>{
    'appliance-repair': 'appliance',
    'appliance_repair': 'appliance',
    'ac_repair': 'appliance',
    'electrical': 'electrician',
    'plumbing': 'plumber',
    'home_cleaning': 'cleaning',
    'salon_at_home': 'beauty',
    'beauty_salon': 'beauty',
    'dry_cleaning': 'laundry',
    'packers_movers': 'moving',
    'car_wash': 'auto-care',
    'food': 'food-delivery',
    'takeaway': 'food-delivery',
    'insta_grocery': 'grocery',
    'pharmacy': 'medicine',
    'hotel_booking': 'travel',
    'taxi': 'mobility',
    'movie_tickets': 'entertainment',
  };

  static String _normalizeServiceId(String rawValue) {
    final String normalized =
        rawValue.trim().toLowerCase().replaceAll(' ', '_');
    if (_canonicalServiceIds.contains(normalized)) {
      return normalized;
    }
    return _serviceAliases[normalized] ?? normalized;
  }

  static List<String> _normalizeServiceIds(List<String> values) {
    return values
        .map(_normalizeServiceId)
        .where((String id) => _canonicalServiceIds.contains(id))
        .toSet()
        .toList();
  }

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
  final double? latitude;
  final double? longitude;
  final String? geohash;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Personal & Contact Information
  final DateTime? dateOfBirth;
  final String? gender;
  final String? alternatePhone;
  final String? emergencyContactName;
  final String? emergencyContactPhone;

  // Business Information
  final String? businessName;
  final String? businessRegistrationNumber;
  final String? gstNumber;
  final String? panNumber;
  final String? bankAccountNumber;
  final String? ifscCode;
  final String? bankAccountHolderName;
  final List<String> certifications;
  final int experienceYears;

  // Preferences
  final String? language;
  final bool notificationsEnabled;
  final bool emailNotifications;
  final bool smsNotifications;
  final String? workingRadius; // in km
  final Map<String, bool> availability; // day of week: available
  final String? preferredPaymentMethod;

  // Statistics & Performance
  final int completedJobs;
  final int cancelledJobs;
  final double totalEarned;
  final double averageResponseTime; // in minutes
  final int customerRetentionRate; // percentage
  final DateTime? lastJobDate;
  
  // Computed/Aliased getters for UI compatibility
  double get responseRate => 0.95; // Placeholder/mock
  String get responseTime => '${averageResponseTime.toInt()} min';
  double get completionRate => completedJobs / (completedJobs + cancelledJobs + 1); // Avoid division by zero

  // Verification & Status
  final bool isVerified;
  final bool isActive;
  final bool backgroundCheckCompleted;
  final String? verificationDocuments; // comma-separated URLs or IDs

  // Additional
  final String? referralCode;
  final String? referredBy;
  final String? notes; // Admin notes
  final List<String> specializations; // Specific skills/specializations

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
    this.latitude,
    this.longitude,
    this.geohash,
    required this.createdAt,
    required this.updatedAt,
    // New fields with defaults
    this.dateOfBirth,
    this.gender,
    this.alternatePhone,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.businessName,
    this.businessRegistrationNumber,
    this.gstNumber,
    this.panNumber,
    this.bankAccountNumber,
    this.ifscCode,
    this.bankAccountHolderName,
    this.certifications = const <String>[],
    this.experienceYears = 0,
    this.language,
    this.notificationsEnabled = true,
    this.emailNotifications = true,
    this.smsNotifications = false,
    this.workingRadius,
    this.availability = const <String, bool>{},
    this.preferredPaymentMethod,
    this.completedJobs = 0,
    this.cancelledJobs = 0,
    this.totalEarned = 0.0,
    this.averageResponseTime = 0.0,
    this.customerRetentionRate = 0,
    this.lastJobDate,
    this.isVerified = false,
    this.isActive = true,
    this.backgroundCheckCompleted = false,
    this.verificationDocuments,
    this.referralCode,
    this.referredBy,
    this.notes,
    this.specializations = const <String>[],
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
    double? latitude,
    double? longitude,
    String? geohash,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dateOfBirth,
    String? gender,
    String? alternatePhone,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? businessName,
    String? businessRegistrationNumber,
    String? gstNumber,
    String? panNumber,
    String? bankAccountNumber,
    String? ifscCode,
    String? bankAccountHolderName,
    List<String>? certifications,
    int? experienceYears,
    String? language,
    bool? notificationsEnabled,
    bool? emailNotifications,
    bool? smsNotifications,
    String? workingRadius,
    Map<String, bool>? availability,
    String? preferredPaymentMethod,
    int? completedJobs,
    int? cancelledJobs,
    double? totalEarned,
    double? averageResponseTime,
    int? customerRetentionRate,
    DateTime? lastJobDate,
    bool? isVerified,
    bool? isActive,
    bool? backgroundCheckCompleted,
    String? verificationDocuments,
    String? referralCode,
    String? referredBy,
    String? notes,
    List<String>? specializations,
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
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      geohash: geohash ?? this.geohash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      alternatePhone: alternatePhone ?? this.alternatePhone,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      businessName: businessName ?? this.businessName,
      businessRegistrationNumber: businessRegistrationNumber ?? this.businessRegistrationNumber,
      gstNumber: gstNumber ?? this.gstNumber,
      panNumber: panNumber ?? this.panNumber,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      bankAccountHolderName: bankAccountHolderName ?? this.bankAccountHolderName,
      certifications: certifications ?? this.certifications,
      experienceYears: experienceYears ?? this.experienceYears,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      workingRadius: workingRadius ?? this.workingRadius,
      availability: availability ?? this.availability,
      preferredPaymentMethod: preferredPaymentMethod ?? this.preferredPaymentMethod,
      completedJobs: completedJobs ?? this.completedJobs,
      cancelledJobs: cancelledJobs ?? this.cancelledJobs,
      totalEarned: totalEarned ?? this.totalEarned,
      averageResponseTime: averageResponseTime ?? this.averageResponseTime,
      customerRetentionRate: customerRetentionRate ?? this.customerRetentionRate,
      lastJobDate: lastJobDate ?? this.lastJobDate,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      backgroundCheckCompleted: backgroundCheckCompleted ?? this.backgroundCheckCompleted,
      verificationDocuments: verificationDocuments ?? this.verificationDocuments,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy ?? this.referredBy,
      notes: notes ?? this.notes,
      specializations: specializations ?? this.specializations,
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
      'latitude': latitude,
      'longitude': longitude,
      'geohash': geohash,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'alternatePhone': alternatePhone,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'businessName': businessName,
      'businessRegistrationNumber': businessRegistrationNumber,
      'gstNumber': gstNumber,
      'panNumber': panNumber,
      'bankAccountNumber': bankAccountNumber,
      'ifscCode': ifscCode,
      'bankAccountHolderName': bankAccountHolderName,
      'certifications': certifications,
      'experienceYears': experienceYears,
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'emailNotifications': emailNotifications,
      'smsNotifications': smsNotifications,
      'workingRadius': workingRadius,
      'availability': availability,
      'preferredPaymentMethod': preferredPaymentMethod,
      'completedJobs': completedJobs,
      'cancelledJobs': cancelledJobs,
      'totalEarned': totalEarned,
      'averageResponseTime': averageResponseTime,
      'customerRetentionRate': customerRetentionRate,
      'lastJobDate': lastJobDate?.toIso8601String(),
      'isVerified': isVerified,
      'isActive': isActive,
      'backgroundCheckCompleted': backgroundCheckCompleted,
      'verificationDocuments': verificationDocuments,
      'referralCode': referralCode,
      'referredBy': referredBy,
      'notes': notes,
      'specializations': specializations,
    };
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestoreMap({bool includeTimestamps = true}) {
    // Guardrail: avoid accidentally storing huge payloads (e.g. data URIs/base64)
    // inside the provider profile root document.
    final List<ProviderPortfolioItem> sanitizedPortfolio = portfolio
        .where((ProviderPortfolioItem item) {
          final String value = item.url ?? item.storagePath ?? '';
          if (value.isEmpty) return false;
          if (value.startsWith('data:')) return false;
          // Keep URLs/paths reasonably small. Oversized strings can exceed the
          // Firestore 1MB document limit when combined with other fields.
          if (value.length > 2048) return false;
          return true;
        })
        .take(20)
        .toList();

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
      // Store work samples only once to avoid duplicating large lists.
      // We standardize on `workSamples` as the persisted field, and the model
      // reader supports both `portfolio` and `workSamples`.
      if (sanitizedPortfolio.isNotEmpty)
        'workSamples': sanitizedPortfolio
            .map((ProviderPortfolioItem e) => e.toFirestoreMap())
            .where((Map<String, dynamic> map) => map.isNotEmpty)
            .toList(),
      'bio': bio,
      if (hourlyRate != null) 'hourlyRate': hourlyRate,
      'rating': rating,
      'totalJobs': totalJobs,
      'isOnline': isOnline,
      'address': address,
      'location': (latitude != null && longitude != null) 
          ? GeoPoint(latitude!, longitude!) 
          : null,
      'geohash': geohash,
      if (includeTimestamps)
        'createdAt': Timestamp.fromDate(createdAt),
      if (includeTimestamps)
        'updatedAt': Timestamp.fromDate(updatedAt),
      // New fields
      if (dateOfBirth != null) 'dateOfBirth': Timestamp.fromDate(dateOfBirth!),
      'gender': gender,
      'alternatePhone': alternatePhone,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'businessName': businessName,
      'businessRegistrationNumber': businessRegistrationNumber,
      'gstNumber': gstNumber,
      'panNumber': panNumber,
      'bankAccountNumber': bankAccountNumber,
      'ifscCode': ifscCode,
      'bankAccountHolderName': bankAccountHolderName,
      'certifications': certifications,
      'experienceYears': experienceYears,
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'emailNotifications': emailNotifications,
      'smsNotifications': smsNotifications,
      'workingRadius': workingRadius,
      'availability': availability,
      'preferredPaymentMethod': preferredPaymentMethod,
      'completedJobs': completedJobs,
      'cancelledJobs': cancelledJobs,
      'totalEarned': totalEarned,
      'averageResponseTime': averageResponseTime,
      'customerRetentionRate': customerRetentionRate,
      if (lastJobDate != null) 'lastJobDate': Timestamp.fromDate(lastJobDate!),
      'isVerified': isVerified,
      'isActive': isActive,
      'backgroundCheckCompleted': backgroundCheckCompleted,
      'verificationDocuments': verificationDocuments,
      'referralCode': referralCode,
      'referredBy': referredBy,
      'notes': notes,
      'specializations': specializations,
    };
  }

  /// Create from cache JSON
  factory ProviderProfile.fromCacheJson(Map<String, dynamic> json) {
    final List<String> normalizedServices = _normalizeServiceIds(
      List<String>.from(json['services'] ?? const <String>[]),
    );

    return ProviderProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      profileImageUrl: json['profileImageUrl'],
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      services: normalizedServices,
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
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      geohash: json['geohash'] as String?,
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(json['updatedAt']) ?? DateTime.now(),
      // New fields
      dateOfBirth: _parseDate(json['dateOfBirth']),
      gender: json['gender'],
      alternatePhone: json['alternatePhone'],
      emergencyContactName: json['emergencyContactName'],
      emergencyContactPhone: json['emergencyContactPhone'],
      businessName: json['businessName'],
      businessRegistrationNumber: json['businessRegistrationNumber'],
      gstNumber: json['gstNumber'],
      panNumber: json['panNumber'],
      bankAccountNumber: json['bankAccountNumber'],
      ifscCode: json['ifscCode'],
      bankAccountHolderName: json['bankAccountHolderName'],
      certifications: List<String>.from(json['certifications'] ?? const <String>[]),
      experienceYears: json['experienceYears'] ?? 0,
      language: json['language'],
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      emailNotifications: json['emailNotifications'] ?? true,
      smsNotifications: json['smsNotifications'] ?? false,
      workingRadius: json['workingRadius'],
      availability: Map<String, bool>.from(json['availability'] ?? const <String, bool>{}),
      preferredPaymentMethod: json['preferredPaymentMethod'],
      completedJobs: json['completedJobs'] ?? 0,
      cancelledJobs: json['cancelledJobs'] ?? 0,
      totalEarned: (json['totalEarned'] ?? 0.0).toDouble(),
      averageResponseTime: (json['averageResponseTime'] ?? 0.0).toDouble(),
      customerRetentionRate: json['customerRetentionRate'] ?? 0,
      lastJobDate: _parseDate(json['lastJobDate']),
      isVerified: json['isVerified'] ?? false,
      isActive: json['isActive'] ?? true,
      backgroundCheckCompleted: json['backgroundCheckCompleted'] ?? false,
      verificationDocuments: json['verificationDocuments'],
      referralCode: json['referralCode'],
      referredBy: json['referredBy'],
      notes: json['notes'],
      specializations: List<String>.from(json['specializations'] ?? const <String>[]),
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

    // Extract lat/lng
    double? latitude;
    double? longitude;

    if (data['location'] != null) {
      if (data['location'] is GeoPoint) {
        final gp = data['location'] as GeoPoint;
        latitude = gp.latitude;
        longitude = gp.longitude;
      } else if (data['location'] is Map) {
        final loc = data['location'] as Map;
        latitude = (loc['latitude'] as num?)?.toDouble();
        longitude = (loc['longitude'] as num?)?.toDouble();
      }
    } else if (data['coordinates'] != null) {
       if (data['coordinates'] is List && (data['coordinates'] as List).length >= 2) {
         // coords removed as unused
         // usually [long, lat] for GeoJSON, but check context. Assuming [lat, long] or [long, lat]. 
         // Most usage in this codebase implies simple separate fields or GeoPoint.
         // Let's stick to explicit fields if present.
       }
    }
    // Fallback to separate fields if present
    if (latitude == null && data['latitude'] != null) {
      latitude = (data['latitude'] as num).toDouble();
    }
    if (longitude == null && data['longitude'] != null) {
      longitude = (data['longitude'] as num).toDouble();
    }

    // Extract services - could be in different locations
    List<String> services = <String>[];
    final List<ProviderServiceOffering> serviceCatalog = <ProviderServiceOffering>[];
    if (data['services'] != null) {
      services = List<String>.from(data['services'] as List<dynamic>);
    } else if (data['categories'] != null) {
      services = List<String>.from(data['categories'] as List<dynamic>);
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
        services.addAll(
          serviceCatalog
              .map((ProviderServiceOffering e) => e.category)
              .whereType<String>(),
        );
      }
    }
    services = _normalizeServiceIds(services);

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
      latitude: latitude,
      longitude: longitude,
      geohash: data['geohash'] as String?,
      createdAt: _parseDate(data['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(data['updatedAt']) ?? DateTime.now(),
      // New fields with safe parsing
      dateOfBirth: _parseDate(data['dateOfBirth']),
      gender: data['gender'] as String?,
      alternatePhone: data['alternatePhone'] as String?,
      emergencyContactName: data['emergencyContactName'] as String?,
      emergencyContactPhone: data['emergencyContactPhone'] as String?,
      businessName: data['businessName'] as String?,
      businessRegistrationNumber: data['businessRegistrationNumber'] as String?,
      gstNumber: data['gstNumber'] as String?,
      panNumber: data['panNumber'] as String?,
      bankAccountNumber: data['bankAccountNumber'] as String?,
      ifscCode: data['ifscCode'] as String?,
      bankAccountHolderName: data['bankAccountHolderName'] as String?,
      certifications: data['certifications'] != null 
          ? List<String>.from(data['certifications'] as List)
          : const <String>[],
      experienceYears: (data['experienceYears'] as num?)?.toInt() ?? 0,
      language: data['language'] as String?,
      notificationsEnabled: data['notificationsEnabled'] as bool? ?? true,
      emailNotifications: data['emailNotifications'] as bool? ?? true,
      smsNotifications: data['smsNotifications'] as bool? ?? false,
      workingRadius: data['workingRadius'] as String?,
      availability: data['availability'] != null
          ? Map<String, bool>.from(data['availability'] as Map)
          : const <String, bool>{},
      preferredPaymentMethod: data['preferredPaymentMethod'] as String?,
      completedJobs: (data['completedJobs'] as num?)?.toInt() ?? 0,
      cancelledJobs: (data['cancelledJobs'] as num?)?.toInt() ?? 0,
      totalEarned: (data['totalEarned'] as num?)?.toDouble() ?? 0.0,
      averageResponseTime: (data['averageResponseTime'] as num?)?.toDouble() ?? 0.0,
      customerRetentionRate: (data['customerRetentionRate'] as num?)?.toInt() ?? 0,
      lastJobDate: _parseDate(data['lastJobDate']),
      isVerified: data['isVerified'] as bool? ?? false,
      isActive: data['isActive'] as bool? ?? true,
      backgroundCheckCompleted: data['backgroundCheckCompleted'] as bool? ?? false,
      verificationDocuments: data['verificationDocuments'] as String?,
      referralCode: data['referralCode'] as String?,
      referredBy: data['referredBy'] as String?,
      notes: data['notes'] as String?,
      specializations: data['specializations'] != null
          ? List<String>.from(data['specializations'] as List)
          : const <String>[],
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