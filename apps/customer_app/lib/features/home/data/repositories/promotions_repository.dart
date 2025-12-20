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
        .snapshots()
        .map((snapshot) {
      final banners = snapshot.docs
          .map((doc) => PromotionalBanner.fromFirestore(doc))
          .where((banner) => banner.isCurrentlyActive) // Double check dates
          .toList();
      
      // Client-side sort to avoid composite index requirement
      banners.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return banners;
    });
  }
}
