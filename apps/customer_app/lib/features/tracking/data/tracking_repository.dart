import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final trackingRepositoryProvider = Provider<TrackingRepository>((ref) {
  return TrackingRepository(FirebaseFirestore.instance);
});

class TrackingRepository {
  final FirebaseFirestore _firestore;

  TrackingRepository(this._firestore);

  Stream<ProviderLocation?> streamProviderLocation(String providerId) {
    return _firestore
        .collection('providers')
        .doc(providerId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) return null;

      // Check for currentLocation map
      final currentLocation = data['currentLocation'] as Map<String, dynamic>?;
      if (currentLocation == null) return null;

      // Get timestamp from root if available
      final timestamp = data['lastLocationUpdate'] as Timestamp?;
      
      return ProviderLocation.fromMap(currentLocation, timestamp);
    });
  }
}

class ProviderLocation {
  final double latitude;
  final double longitude;
  final double heading;
  final double speed;
  final DateTime timestamp;

  ProviderLocation({
    required this.latitude,
    required this.longitude,
    required this.heading,
    required this.speed,
    required this.timestamp,
  });

  factory ProviderLocation.fromMap(Map<String, dynamic> data, Timestamp? timestamp) {
    return ProviderLocation(
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      heading: (data['heading'] as num?)?.toDouble() ?? 0.0,
      speed: (data['speed'] as num?)?.toDouble() ?? 0.0,
      timestamp: timestamp?.toDate() ?? DateTime.now(),
    );
  }
}
