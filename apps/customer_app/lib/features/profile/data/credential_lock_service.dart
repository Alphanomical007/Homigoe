import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CredentialLockType { email, phone }

class CredentialLockService {
  CredentialLockService(this._firestore);

  final FirebaseFirestore _firestore;
  static const _collection = 'credential_locks';

  Future<void> addLock({
    required String value,
    required CredentialLockType type,
    required Duration duration,
    String? uid,
    String? reason,
  }) async {
    final now = DateTime.now();
    final expiresAt = now.add(duration);
    await _firestore.collection(_collection).add({
      'value': value,
      'type': type.name,
      'createdAt': Timestamp.fromDate(now),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'uid': uid,
      'reason': reason,
    });
  }

  Future<bool> isLocked({
    required String value,
    required CredentialLockType type,
  }) async {
    final now = Timestamp.fromDate(DateTime.now());
    final snapshot = await _firestore
        .collection(_collection)
        .where('value', isEqualTo: value)
        .where('type', isEqualTo: type.name)
        .where('expiresAt', isGreaterThan: now)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> assertNotLocked({
    required String value,
    required CredentialLockType type,
  }) async {
    final locked = await isLocked(value: value, type: type);
    if (locked) {
      final humanType = type == CredentialLockType.email ? 'email' : 'phone number';
      throw Exception('This $humanType cannot be reused yet. Please try again later.');
    }
  }
}

final credentialLockServiceProvider = Provider<CredentialLockService>((ref) {
  return CredentialLockService(FirebaseFirestore.instance);
});
