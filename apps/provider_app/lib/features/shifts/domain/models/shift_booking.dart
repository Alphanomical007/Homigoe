import 'package:cloud_firestore/cloud_firestore.dart';

class ShiftBooking {
  final String id;
  final String providerId;
  final String date; // yyyy-MM-dd
  final String slotId;
  final DateTime? createdAt;

  const ShiftBooking({
    required this.id,
    required this.providerId,
    required this.date,
    required this.slotId,
    this.createdAt,
  });

  factory ShiftBooking.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    DateTime? toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      return null;
    }

    return ShiftBooking(
      id: doc.id,
      providerId: data['providerId'] as String? ?? '',
      date: data['date'] as String? ?? '',
      slotId: data['slotId'] as String? ?? '',
      createdAt: toDate(data['createdAt']),
    );
  }
}
