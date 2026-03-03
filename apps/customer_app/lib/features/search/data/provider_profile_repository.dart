import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/service_provider.dart';

class ProviderProfileInsights {
  const ProviderProfileInsights({
    this.completedJobs = 0,
    this.totalJobs = 0,
    this.averageResponseMinutes,
    this.customerRetentionRate,
    this.lastActiveAt,
    this.isOnline,
    this.isVerified,
    this.phoneNumber,
    this.availabilityByDay = const <String, bool>{},
  });

  final int completedJobs;
  final int totalJobs;
  final double? averageResponseMinutes;
  final int? customerRetentionRate;
  final DateTime? lastActiveAt;
  final bool? isOnline;
  final bool? isVerified;
  final String? phoneNumber;
  final Map<String, bool> availabilityByDay;
}

final providerProfileRepositoryProvider = Provider<ProviderProfileRepository>((ref) {
  return ProviderProfileRepository(
    firestore: FirebaseFirestore.instance,
  );
});

class ProviderProfileRepository {
  ProviderProfileRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  Future<ProviderProfileInsights?> resolveProviderInsights({
    required String providerId,
  }) async {
    if (providerId.trim().isEmpty) return null;

    final providersDoc = await _firestore.collection('providers').doc(providerId).get();
    if (providersDoc.exists) {
      return _mapInsights(providersDoc.data());
    }

    final usersDoc = await _firestore.collection('users').doc(providerId).get();
    if (usersDoc.exists) {
      final data = usersDoc.data();
      final role = _asString(data?['role'])?.toLowerCase();
      if (role == null || role == 'provider') {
        return _mapInsights(data);
      }
    }

    final usersByProviderId = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'provider')
        .where('providerId', isEqualTo: providerId)
        .limit(1)
        .get();

    if (usersByProviderId.docs.isNotEmpty) {
      return _mapInsights(usersByProviderId.docs.first.data());
    }

    return null;
  }

  Future<ServiceProvider?> resolveProviderProfile({
    required String providerId,
    ServiceProvider? fallback,
  }) async {
    if (providerId.trim().isEmpty) return fallback;

    final providersDoc = await _firestore.collection('providers').doc(providerId).get();
    if (providersDoc.exists) {
      final mapped = _mapProviderDoc(
        providersDoc,
        fallback: fallback,
      );
      if (mapped != null) return mapped;
    }

    final usersDoc = await _firestore.collection('users').doc(providerId).get();
    if (usersDoc.exists) {
      final mapped = _mapProviderDoc(
        usersDoc,
        fallback: fallback,
      );
      if (mapped != null) return mapped;
    }

    final usersByProviderId = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'provider')
        .where('providerId', isEqualTo: providerId)
        .limit(1)
        .get();

    if (usersByProviderId.docs.isNotEmpty) {
      final mapped = _mapProviderDoc(
        usersByProviderId.docs.first,
        fallback: fallback,
      );
      if (mapped != null) return mapped;
    }

    return fallback;
  }

  ServiceProvider? _mapProviderDoc(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    ServiceProvider? fallback,
  }) {
    final data = doc.data();
    if (data == null) return fallback;

    final isUsersCollection = doc.reference.parent.id == 'users';
    final role = _asString(data['role'])?.toLowerCase();
    if (isUsersCollection && role != null && role != 'provider') {
      return fallback;
    }

    final id = _asString(data['providerId']) ?? doc.id;
    final name = _asString(data['displayName']) ??
        _asString(data['fullName']) ??
        _asString(data['name']) ??
        fallback?.name;

    if (name == null || name.trim().isEmpty) {
      return fallback;
    }

    final category = _asString(data['primaryCategory']) ??
        _asString(data['serviceCategory']) ??
        _asString(data['category']) ??
        fallback?.category ??
        'General';

    final rating = _asDouble(data['rating']) ??
        _asDouble(data['averageRating']) ??
        fallback?.rating ??
        0.0;

    final reviewCount = _asInt(data['reviewCount']) ??
        _asInt(data['totalReviews']) ??
        _asInt(data['completedJobs']) ??
        fallback?.reviewCount ??
        0;

    final isAvailable = _asBool(data['isOnline']) ??
        _asBool(data['isAvailable']) ??
        _asBool((data['availability'] as Map?)?['isAvailable']) ??
        fallback?.isAvailable ??
        false;

    final joinedAt = _asDateTime(data['joinedAt']) ??
        _asDateTime(data['createdAt']) ??
        fallback?.joinedAt;

    final services = _extractServices(data) ?? fallback?.services;

    return ServiceProvider(
      id: id,
      name: name,
      category: category,
      photoUrl: _asString(data['photoUrl']) ?? _asString(data['profilePicture']) ?? fallback?.photoUrl,
      rating: rating,
      reviewCount: reviewCount,
      isAvailable: isAvailable,
      description: _asString(data['bio']) ?? _asString(data['description']) ?? fallback?.description,
      services: services,
      isVerified: _asBool(data['isVerified']) ?? fallback?.isVerified ?? false,
      joinedAt: joinedAt,
    );
  }

  List<String>? _extractServices(Map<String, dynamic> data) {
    final values = <String>{};

    void addValue(dynamic value) {
      final parsed = _asString(value);
      if (parsed != null && parsed.trim().isNotEmpty) {
        values.add(parsed.trim());
      }
    }

    final servicesOffered = data['servicesOffered'];
    if (servicesOffered is List) {
      for (final item in servicesOffered) {
        addValue(item);
      }
    }

    final serviceOfferings = data['serviceOfferings'];
    if (serviceOfferings is List) {
      for (final item in serviceOfferings) {
        if (item is Map) {
          addValue(item['serviceName']);
          addValue(item['name']);
          addValue(item['serviceId']);
        } else {
          addValue(item);
        }
      }
    }

    final serviceCatalog = data['serviceCatalog'];
    if (serviceCatalog is List) {
      for (final item in serviceCatalog) {
        if (item is Map) {
          addValue(item['name']);
          addValue(item['serviceName']);
          addValue(item['id']);
        }
      }
    }

    if (values.isEmpty) return null;
    return values.toList(growable: false);
  }

  String? _asString(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    return value.toString();
  }

  double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  bool? _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) {
      final lower = value.toLowerCase();
      if (lower == 'true' || lower == 'yes' || lower == '1') return true;
      if (lower == 'false' || lower == 'no' || lower == '0') return false;
    }
    if (value is num) {
      if (value == 1) return true;
      if (value == 0) return false;
    }
    return null;
  }

  DateTime? _asDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    return null;
  }

  ProviderProfileInsights? _mapInsights(Map<String, dynamic>? data) {
    if (data == null) return null;

    final completedJobs = _asInt(data['completedJobs']) ?? 0;
    final totalJobs = _asInt(data['totalJobs']) ??
        _asInt(data['jobsCompleted']) ??
        completedJobs;
    final averageResponseMinutes = _asDouble(data['averageResponseTime']) ??
        _asDouble(data['averageResponseMinutes']);
    final retention = _asInt(data['customerRetentionRate']);
    final lastActiveAt = _asDateTime(data['lastActiveAt']) ?? _asDateTime(data['updatedAt']);
    final phoneNumber = _asString(data['phone']) ?? _asString(data['phoneNumber']);
    final availabilityByDay = _asBoolMap(data['availability']) ?? const <String, bool>{};

    return ProviderProfileInsights(
      completedJobs: completedJobs,
      totalJobs: totalJobs,
      averageResponseMinutes: averageResponseMinutes,
      customerRetentionRate: retention,
      lastActiveAt: lastActiveAt,
      isOnline: _asBool(data['isOnline']) ?? _asBool(data['isAvailable']),
      isVerified: _asBool(data['isVerified']),
      phoneNumber: phoneNumber,
      availabilityByDay: availabilityByDay,
    );
  }

  Map<String, bool>? _asBoolMap(dynamic value) {
    if (value is! Map) return null;
    final result = <String, bool>{};
    value.forEach((key, item) {
      final normalizedKey = _asString(key);
      final normalizedValue = _asBool(item);
      if (normalizedKey != null && normalizedValue != null) {
        result[normalizedKey] = normalizedValue;
      }
    });
    return result;
  }
}