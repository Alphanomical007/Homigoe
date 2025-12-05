import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homigo/features/favorites/domain/models/favorite_provider.dart';
import 'package:homigo/features/search/domain/models/service_provider.dart';

final favoritesServiceProvider = Provider<FavoritesService>((ref) {
  return FavoritesService(
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
  );
});

final favoritesStreamProvider = StreamProvider.autoDispose<List<FavoriteProvider>>((ref) {
  final service = ref.watch(favoritesServiceProvider);
  return service.watchFavorites();
});

class FavoritesService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FavoritesService({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  String? get _userId => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? get _favoritesRef {
    final uid = _userId;
    if (uid == null) return null;
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  Stream<List<FavoriteProvider>> watchFavorites() {
    final ref = _favoritesRef;
    if (ref == null) return Stream.value([]);

    return ref
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FavoriteProvider.fromFirestore(doc))
            .toList());
  }

  Future<void> toggleFavorite({
    required ServiceProvider provider,
  }) async {
    final ref = _favoritesRef;
    if (ref == null) throw Exception('User not logged in');

    final docRef = ref.doc(provider.id);
    final doc = await docRef.get();

    if (doc.exists) {
      await docRef.delete();
    } else {
      final favorite = FavoriteProvider(
        id: provider.id,
        providerId: provider.id,
        providerName: provider.name,
        serviceCategory: provider.category,
        providerPhoto: provider.photoUrl,
        rating: provider.rating,
        reviewCount: provider.reviewCount,
        addedAt: DateTime.now(),
      );
      // We convert to JSON but remove the 'id' as it's the doc ID
      final json = favorite.toJson();
      json.remove('id');
      await docRef.set(json);
    }
  }

  Future<bool> isFavorite(String providerId) async {
    finalref = _favoritesRef;
    if (finalref == null) return false;

    final doc = await finalref.doc(providerId).get();
    return doc.exists;
  }
}
