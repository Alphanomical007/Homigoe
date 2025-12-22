import 'package:cloud_firestore/cloud_firestore.dart';

enum ProviderPayoutStatus {
  pending,
  approved,
  paid,
  rejected,
}

ProviderPayoutStatus providerPayoutStatusFromString(String? value) {
  switch (value) {
    case 'approved':
      return ProviderPayoutStatus.approved;
    case 'paid':
      return ProviderPayoutStatus.paid;
    case 'rejected':
      return ProviderPayoutStatus.rejected;
    case 'pending':
    default:
      return ProviderPayoutStatus.pending;
  }
}

String providerPayoutStatusToString(ProviderPayoutStatus status) {
  switch (status) {
    case ProviderPayoutStatus.approved:
      return 'approved';
    case ProviderPayoutStatus.paid:
      return 'paid';
    case ProviderPayoutStatus.rejected:
      return 'rejected';
    case ProviderPayoutStatus.pending:
      return 'pending';
  }
}

class ProviderPayoutRequest {
  final String id;
  final String providerId;
  final double amount;
  final String currency;
  final DateTime periodStart;
  final DateTime periodEnd;
  final ProviderPayoutStatus status;
  final DateTime? createdAt;
  final DateTime? processedAt;
  final String? payoutReference;
  final String? notes;
  final String? payoutAccountId;
  final Map<String, dynamic>? payoutAccount;
  final String? payoutMethod;

  const ProviderPayoutRequest({
    required this.id,
    required this.providerId,
    required this.amount,
    required this.currency,
    required this.periodStart,
    required this.periodEnd,
    required this.status,
    this.createdAt,
    this.processedAt,
    this.payoutReference,
    this.notes,
    this.payoutAccountId,
    this.payoutAccount,
    this.payoutMethod,
  });

  factory ProviderPayoutRequest.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};

    DateTime? toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return ProviderPayoutRequest(
      id: doc.id,
      providerId: data['providerId'] as String? ?? '',
      amount: (data['amount'] as num? ?? 0).toDouble(),
      currency: data['currency'] as String? ?? 'INR',
      periodStart: (toDate(data['periodStart']) ?? DateTime.now()),
      periodEnd: (toDate(data['periodEnd']) ?? DateTime.now()),
      status: providerPayoutStatusFromString(data['status'] as String?),
      createdAt: toDate(data['createdAt']),
      processedAt: toDate(data['processedAt']),
      payoutReference: data['payoutReference'] as String?,
      notes: data['notes'] as String?,
      payoutAccountId: data['payoutAccountId'] as String?,
      payoutAccount: (data['payoutAccount'] is Map)
          ? Map<String, dynamic>.from(
              data['payoutAccount'] as Map<dynamic, dynamic>,
            )
          : null,
      payoutMethod: data['payoutMethod'] as String?,
    );
  }

  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'providerId': providerId,
      'amount': amount,
      'currency': currency,
      'periodStart': Timestamp.fromDate(periodStart),
      'periodEnd': Timestamp.fromDate(periodEnd),
      'status': providerPayoutStatusToString(status),
      'createdAt': FieldValue.serverTimestamp(),
      'processedAt': null,
      'payoutReference': payoutReference,
      'notes': notes,
      'payoutAccountId': payoutAccountId,
      'payoutAccount': payoutAccount,
      'payoutMethod': payoutMethod,
    };
  }
}
