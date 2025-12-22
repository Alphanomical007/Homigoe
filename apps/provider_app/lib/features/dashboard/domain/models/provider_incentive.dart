import 'package:cloud_firestore/cloud_firestore.dart';

class ProviderIncentive {
  final String id;
  final String title;
  final String description;
  /// Display-ready reward text. Example: "+ ₹150" or "₹50 / order".
  final String rewardText;
  /// Optional type/category identifier (e.g. "rain_bonus", "peak_target").
  final String type;
  final bool isActive;
  final int sortOrder;
  final DateTime? startAt;
  final DateTime? endAt;

  const ProviderIncentive({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardText,
    required this.type,
    required this.isActive,
    required this.sortOrder,
    this.startAt,
    this.endAt,
  });

  factory ProviderIncentive.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};

    DateTime? toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return ProviderIncentive(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      rewardText: data['rewardText'] as String? ?? '',
      type: data['type'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
      sortOrder: (data['sortOrder'] as num? ?? 0).toInt(),
      startAt: toDate(data['startAt']),
      endAt: toDate(data['endAt']),
    );
  }
}
