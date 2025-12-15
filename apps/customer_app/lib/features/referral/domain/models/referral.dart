
import 'package:cloud_firestore/cloud_firestore.dart';

enum ReferralStatus {
  pending,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case ReferralStatus.pending:
        return 'Pending';
      case ReferralStatus.completed:
        return 'Credited';
      case ReferralStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class Referral {
  final String id;
  final String refereeName;
  final DateTime date;
  final double amount;
  final ReferralStatus status;

  const Referral({
    required this.id,
    required this.refereeName,
    required this.date,
    required this.amount,
    required this.status,
  });

  factory Referral.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Referral(
      id: doc.id,
      refereeName: data['refereeName'] as String? ?? 'Unknown User',
      date: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      status: ReferralStatus.values.firstWhere(
        (e) => e.name == (data['status'] as String?),
        orElse: () => ReferralStatus.pending,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'refereeName': refereeName,
      'createdAt': Timestamp.fromDate(date),
      'amount': amount,
      'status': status.name,
    };
  }
}
