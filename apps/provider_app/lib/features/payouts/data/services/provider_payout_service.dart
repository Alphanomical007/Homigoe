import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/provider_payout_request.dart';

class ProviderPayoutService {
  ProviderPayoutService._internal({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static ProviderPayoutService? _testInstance;
  static final ProviderPayoutService _instance =
      ProviderPayoutService._internal();

  factory ProviderPayoutService({FirebaseFirestore? firestore}) {
    if (_testInstance != null) {
      return _testInstance!;
    }
    if (firestore != null) {
      return ProviderPayoutService._internal(firestore: firestore);
    }
    return _instance;
  }

  @visibleForTesting
  static void debugOverride(ProviderPayoutService instance) {
    _testInstance = instance;
  }

  @visibleForTesting
  static void resetDebugOverride() {
    _testInstance = null;
  }

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _payoutsCollection =>
      _firestore.collection('provider_payout_requests');

  Stream<List<ProviderPayoutRequest>> watchPayoutRequests(String providerId) {
    // Avoid Firestore composite-index requirements by not mixing
    // `where(providerId==)` with `orderBy(createdAt)`.
    // Sort client-side instead.
    return _payoutsCollection
        .where('providerId', isEqualTo: providerId)
        .limit(50)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map((doc) => ProviderPayoutRequest.fromDoc(doc))
              .toList(growable: false);

          final sorted = items.toList(growable: true);
          sorted.sort((a, b) {
            final DateTime aCreated = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final DateTime bCreated = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return bCreated.compareTo(aCreated);
          });
          return sorted;
        });
  }

  Future<void> requestWeeklyPayout({
    required String providerId,
    required double amount,
    required DateTime periodStart,
    required DateTime periodEnd,
    String currency = 'INR',
    String? payoutAccountId,
    Map<String, dynamic>? payoutAccount,
    String? payoutMethod,
    String? notes,
  }) async {
    if (providerId.isEmpty) {
      throw Exception('Missing provider id');
    }
    if (amount <= 0) {
      throw Exception('Withdrawal amount must be greater than 0');
    }

    // Best-effort duplicate prevention for the same week without requiring
    // a composite Firestore index.
    final QuerySnapshot<Map<String, dynamic>> existing = await _payoutsCollection
        .where('providerId', isEqualTo: providerId)
        .limit(50)
        .get();

    final Timestamp startTs = Timestamp.fromDate(periodStart);
    final Timestamp endTs = Timestamp.fromDate(periodEnd);
    final bool alreadyRequested = existing.docs.any((doc) {
      final data = doc.data();
      final String status = (data['status'] as String?) ?? '';
      if (status != 'pending' && status != 'approved' && status != 'paid') {
        return false;
      }
      return data['periodStart'] == startTs && data['periodEnd'] == endTs;
    });

    if (alreadyRequested) {
      throw Exception('A payout request for this week already exists');
    }

    final request = ProviderPayoutRequest(
      id: '',
      providerId: providerId,
      amount: amount,
      currency: currency,
      periodStart: periodStart,
      periodEnd: periodEnd,
      status: ProviderPayoutStatus.pending,
      payoutAccountId: payoutAccountId,
      payoutAccount: payoutAccount,
      payoutMethod: payoutMethod,
      notes: notes,
    );

    await _payoutsCollection.add(request.toCreateMap());
  }
}
