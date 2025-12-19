
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/core/providers/firebase_providers.dart';
import '../domain/models/referral.dart';

final referralRepositoryProvider = Provider<ReferralRepository>((ref) {
  return ReferralRepository(ref.read(firestoreProvider));
});

class ReferralRepository {
  final FirebaseFirestore _firestore;

  ReferralRepository(this._firestore);

  Stream<List<Referral>> watchReferrals(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('referrals')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Referral.fromFirestore(doc)).toList();
    });
  }

  Future<List<Referral>> getReferrals(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('referrals')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => Referral.fromFirestore(doc)).toList();
  }
}
