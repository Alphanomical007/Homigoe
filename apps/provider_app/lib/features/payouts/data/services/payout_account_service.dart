import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/payout_account.dart';

class PayoutAccountService {
  PayoutAccountService._internal({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static PayoutAccountService? _testInstance;
  static final PayoutAccountService _instance =
      PayoutAccountService._internal();

  factory PayoutAccountService({FirebaseFirestore? firestore}) {
    if (_testInstance != null) return _testInstance!;
    if (firestore != null) return PayoutAccountService._internal(firestore: firestore);
    return _instance;
  }

  @visibleForTesting
  static void debugOverride(PayoutAccountService instance) {
    _testInstance = instance;
  }

  @visibleForTesting
  static void resetDebugOverride() {
    _testInstance = null;
  }

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _accounts(String userId) {
    return _firestore.collection('users').doc(userId).collection('payoutAccounts');
  }

  Stream<List<PayoutAccount>> watchAccounts(String userId) {
    return _accounts(userId).limit(50).snapshots().map((snapshot) {
      final items = snapshot.docs.map((doc) => PayoutAccount.fromDoc(doc)).toList(growable: false);
      final sorted = items.toList(growable: true);
      sorted.sort((a, b) {
        if (a.isDefault != b.isDefault) {
          return a.isDefault ? -1 : 1;
        }
        final DateTime aCreated = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final DateTime bCreated = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bCreated.compareTo(aCreated);
      });
      return sorted;
    });
  }

  Future<void> addBankAccount({
    required String userId,
    required String bankName,
    required String accountHolderName,
    required String accountLast4,
    required String ifsc,
    bool setAsDefault = false,
  }) async {
    if (userId.isEmpty) {
      throw Exception('Missing user id');
    }
    if (bankName.trim().isEmpty) {
      throw Exception('Missing bank name');
    }
    if (accountHolderName.trim().isEmpty) {
      throw Exception('Missing account holder name');
    }
    if (accountLast4.trim().isEmpty) {
      throw Exception('Missing account last 4');
    }
    if (ifsc.trim().isEmpty) {
      throw Exception('Missing IFSC');
    }

    final accounts = _accounts(userId);

    // If this is the first account, set as default.
    final existing = await accounts.limit(1).get();
    final bool shouldDefault = setAsDefault || existing.docs.isEmpty;

    final doc = accounts.doc();
    final account = PayoutAccount(
      id: doc.id,
      type: PayoutAccountType.bank,
      bankName: bankName,
      accountHolderName: accountHolderName,
      accountLast4: accountLast4,
      ifsc: ifsc,
      upiId: null,
      isDefault: shouldDefault,
      createdAt: null,
    );

    await _firestore.runTransaction((txn) async {
      if (shouldDefault) {
        final snapshot = await accounts.get();
        for (final d in snapshot.docs) {
          txn.update(d.reference, <String, dynamic>{'isDefault': false});
        }
      }
      txn.set(doc, account.toCreateMap());
    });
  }

  Future<void> addUpiAccount({
    required String userId,
    required String upiId,
    String? accountHolderName,
    bool setAsDefault = false,
  }) async {
    if (userId.isEmpty) {
      throw Exception('Missing user id');
    }
    if (upiId.trim().isEmpty) {
      throw Exception('Missing UPI ID');
    }

    final accounts = _accounts(userId);

    // If this is the first account, set as default.
    final existing = await accounts.limit(1).get();
    final bool shouldDefault = setAsDefault || existing.docs.isEmpty;

    final doc = accounts.doc();
    final account = PayoutAccount(
      id: doc.id,
      type: PayoutAccountType.upi,
      bankName: null,
      accountHolderName: (accountHolderName ?? '').trim().isEmpty
          ? null
          : accountHolderName!.trim(),
      accountLast4: null,
      ifsc: null,
      upiId: upiId.trim(),
      isDefault: shouldDefault,
      createdAt: null,
    );

    await _firestore.runTransaction((txn) async {
      if (shouldDefault) {
        final snapshot = await accounts.get();
        for (final d in snapshot.docs) {
          txn.update(d.reference, <String, dynamic>{'isDefault': false});
        }
      }
      txn.set(doc, account.toCreateMap());
    });
  }

  Future<void> setDefault({
    required String userId,
    required String accountId,
  }) async {
    final accounts = _accounts(userId);

    await _firestore.runTransaction((txn) async {
      final snapshot = await accounts.get();
      for (final d in snapshot.docs) {
        txn.update(d.reference, <String, dynamic>{
          'isDefault': d.id == accountId,
        });
      }
    });
  }
}
