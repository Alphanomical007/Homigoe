
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TrackingRepository {
  final FirebaseFirestore _firestore;

  TrackingRepository(this._firestore);

  Stream<Map<String, dynamic>?> trackProviderLocation(String providerId) {
    return _firestore
        .collection('providers')
        .doc(providerId)
        .collection('liveLocation')
        .doc('current')
        .snapshots()
        .map((doc) => doc.data());
  }
}

final trackingRepositoryProvider = Provider<TrackingRepository>((ref) {
  return TrackingRepository(FirebaseFirestore.instance);
});

final providerLocationStreamProvider = StreamProvider.family<Map<String, dynamic>?, String>((ref, providerId) {
  final repository = ref.watch(trackingRepositoryProvider);
  return repository.trackProviderLocation(providerId);
});
