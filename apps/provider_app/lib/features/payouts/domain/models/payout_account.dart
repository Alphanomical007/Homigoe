import 'package:cloud_firestore/cloud_firestore.dart';

enum PayoutAccountType {
  bank,
  upi,
}

PayoutAccountType payoutAccountTypeFromString(String? value) {
  switch (value) {
    case 'upi':
      return PayoutAccountType.upi;
    case 'bank':
    default:
      return PayoutAccountType.bank;
  }
}

String payoutAccountTypeToString(PayoutAccountType type) {
  switch (type) {
    case PayoutAccountType.upi:
      return 'upi';
    case PayoutAccountType.bank:
      return 'bank';
  }
}

class PayoutAccount {
  final String id;
  final PayoutAccountType type;
  final String? bankName;
  final String? accountHolderName;
  final String? accountLast4;
  final String? ifsc;
  final String? upiId;
  final bool isDefault;
  final DateTime? createdAt;

  const PayoutAccount({
    required this.id,
    required this.type,
    this.bankName,
    this.accountHolderName,
    this.accountLast4,
    this.ifsc,
    this.upiId,
    required this.isDefault,
    this.createdAt,
  });

  factory PayoutAccount.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    DateTime? toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      return null;
    }

    return PayoutAccount(
      id: doc.id,
      type: payoutAccountTypeFromString(data['type'] as String?),
      bankName: data['bankName'] as String?,
      accountHolderName: data['accountHolderName'] as String?,
      accountLast4: data['accountLast4'] as String?,
      ifsc: data['ifsc'] as String?,
      upiId: data['upiId'] as String?,
      isDefault: data['isDefault'] == true,
      createdAt: toDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'type': payoutAccountTypeToString(type),
      'bankName': bankName,
      'accountHolderName': accountHolderName,
      'accountLast4': accountLast4,
      'ifsc': ifsc,
      'upiId': upiId,
      'isDefault': isDefault,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toSnapshotMap() {
    return <String, dynamic>{
      'id': id,
      'type': payoutAccountTypeToString(type),
      'bankName': bankName,
      'accountHolderName': accountHolderName,
      'accountLast4': accountLast4,
      'ifsc': ifsc,
      'upiId': upiId,
    };
  }
}
