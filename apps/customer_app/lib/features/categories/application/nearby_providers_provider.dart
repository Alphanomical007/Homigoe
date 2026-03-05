import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../search/domain/models/service_provider.dart';

/// Streams online providers for a given category ID from Firestore.
final nearbyProvidersStreamProvider =
    StreamProvider.family<List<ServiceProvider>, String>((ref, categoryId) {
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('providers')
      .where('isOnline', isEqualTo: true)
      .snapshots()
      .map((snapshot) {
    final providers = <ServiceProvider>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final cat = (data['primaryCategory'] as String? ??
              data['serviceCategory'] as String? ??
              data['category'] as String? ??
              '')
          .toLowerCase()
          .trim();

      // Match category or show all if category filter doesn't match any
      if (cat == categoryId.toLowerCase() ||
          cat.contains(categoryId.toLowerCase()) ||
          categoryId.toLowerCase().contains(cat)) {
        providers.add(_mapProvider(doc.id, data));
      }
    }

    // Sort by rating desc, then availability
    providers.sort((a, b) {
      if (a.isAvailable != b.isAvailable) {
        return a.isAvailable ? -1 : 1;
      }
      return b.rating.compareTo(a.rating);
    });

    return providers;
  });
});

/// Streams ALL online providers (for categories without specific matching).
final allOnlineProvidersStreamProvider =
    StreamProvider<List<ServiceProvider>>((ref) {
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('providers')
      .where('isOnline', isEqualTo: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => _mapProvider(doc.id, doc.data()))
        .toList()
      ..sort((a, b) {
        if (a.isAvailable != b.isAvailable) return a.isAvailable ? -1 : 1;
        return b.rating.compareTo(a.rating);
      });
  });
});

ServiceProvider _mapProvider(String docId, Map<String, dynamic> data) {
  return ServiceProvider(
    id: data['providerId'] as String? ?? docId,
    name: data['displayName'] as String? ??
        data['fullName'] as String? ??
        data['name'] as String? ??
        'Provider',
    category: data['primaryCategory'] as String? ??
        data['serviceCategory'] as String? ??
        data['category'] as String? ??
        'General',
    photoUrl: data['photoUrl'] as String? ??
        data['profilePicture'] as String?,
    rating: _toDouble(data['rating'] ?? data['averageRating']),
    reviewCount: _toInt(data['reviewCount'] ?? data['totalReviews']),
    isAvailable: data['isOnline'] as bool? ??
        data['isAvailable'] as bool? ??
        false,
    description: data['bio'] as String? ?? data['description'] as String?,
    services: _extractServices(data),
    isVerified: data['isVerified'] as bool? ?? false,
  );
}

double _toDouble(dynamic v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0.0;
  return 0.0;
}

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}

List<String>? _extractServices(Map<String, dynamic> data) {
  final offered = data['servicesOffered'];
  if (offered is List) {
    return offered
        .map((e) => e?.toString())
        .where((e) => e != null && e.trim().isNotEmpty)
        .cast<String>()
        .toList();
  }
  return null;
}
