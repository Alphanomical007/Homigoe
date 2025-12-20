import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/promotional_banner.dart';

final promotionsRepositoryProvider = Provider<PromotionsRepository>((ref) {
  return PromotionsRepository(FirebaseFirestore.instance);
});

final activePromotionsProvider = StreamProvider<List<PromotionalBanner>>((ref) {
  return ref.watch(promotionsRepositoryProvider).watchActivePromotions();
});

class PromotionsRepository {
  final FirebaseFirestore _firestore;

  PromotionsRepository(this._firestore);

  Stream<List<PromotionalBanner>> watchActivePromotions() {
    return _firestore
        .collection('promotions')
        .where('isActive', isEqualTo: true)
        .orderBy('displayOrder')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PromotionalBanner.fromFirestore(doc))
          .where((banner) => banner.isCurrentlyActive) // Double check dates
          .toList();
    });
  }
}
