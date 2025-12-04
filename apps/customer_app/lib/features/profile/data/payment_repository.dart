import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/models/saved_payment_method.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(FirebaseFirestore.instance);
});

class PaymentRepository {
  final FirebaseFirestore _firestore;

  PaymentRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _getPaymentMethodsCollection(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('payment_methods');
  }

  Stream<List<SavedPaymentMethod>> watchPaymentMethods(String userId) {
    return _getPaymentMethodsCollection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => SavedPaymentMethod.fromFirestore(doc))
          .toList();
    });
  }

  Future<void> addPaymentMethod(String userId, SavedPaymentMethod method) async {
    // If this is the first method or marked as default, ensure others are not default
    if (method.isDefault) {
      await _clearDefaultPaymentMethod(userId);
    } else {
      // Check if it's the first one, if so make it default
      final snapshot = await _getPaymentMethodsCollection(userId).limit(1).get();
      if (snapshot.docs.isEmpty) {
        method = method.copyWith(isDefault: true);
      }
    }

    await _getPaymentMethodsCollection(userId).add(method.toMap());
  }

  Future<void> deletePaymentMethod(String userId, String methodId) async {
    await _getPaymentMethodsCollection(userId).doc(methodId).delete();
  }

  Future<void> setDefaultPaymentMethod(String userId, String methodId) async {
    final batch = _firestore.batch();
    final collection = _getPaymentMethodsCollection(userId);

    // Get all payment methods to find current default
    final snapshot = await collection.get();
    
    for (final doc in snapshot.docs) {
      if (doc.id == methodId) {
        batch.update(doc.reference, {'isDefault': true});
      } else if (doc.data()['isDefault'] == true) {
        batch.update(doc.reference, {'isDefault': false});
      }
    }

    await batch.commit();
  }

  Future<void> _clearDefaultPaymentMethod(String userId) async {
    final collection = _getPaymentMethodsCollection(userId);
    final snapshot = await collection.where('isDefault', isEqualTo: true).get();
    
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isDefault': false});
    }
    await batch.commit();
  }
}
