import 'package:cloud_firestore/cloud_firestore.dart';

class SavedPaymentMethod {
  final String id;
  final String type; // 'card', 'upi', etc.
  final String? last4;
  final String? cardBrand; // 'visa', 'mastercard', etc.
  final int? expiryMonth;
  final int? expiryYear;
  final String? holderName;
  final String? details;
  final bool isDefault;
  final DateTime createdAt;

  const SavedPaymentMethod({
    required this.id,
    required this.type,
    this.last4,
    this.cardBrand,
    this.expiryMonth,
    this.expiryYear,
    this.holderName,
    this.details,
    this.isDefault = false,
    required this.createdAt,
  });

  factory SavedPaymentMethod.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SavedPaymentMethod(
      id: doc.id,
      type: data['type'] as String? ?? 'unknown',
      last4: data['last4'] as String?,
      cardBrand: data['cardBrand'] as String?,
      expiryMonth: data['expiryMonth'] as int?,
      expiryYear: data['expiryYear'] as int?,
      holderName: data['holderName'] as String?,
      details: data['details'] as String?,
      isDefault: data['isDefault'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'last4': last4,
      'cardBrand': cardBrand,
      'expiryMonth': expiryMonth,
      'expiryYear': expiryYear,
      'holderName': holderName,
      'details': details,
      'isDefault': isDefault,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  SavedPaymentMethod copyWith({
    String? id,
    String? type,
    String? last4,
    String? cardBrand,
    int? expiryMonth,
    int? expiryYear,
    String? holderName,
    String? details,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return SavedPaymentMethod(
      id: id ?? this.id,
      type: type ?? this.type,
      last4: last4 ?? this.last4,
      cardBrand: cardBrand ?? this.cardBrand,
      expiryMonth: expiryMonth ?? this.expiryMonth,
      expiryYear: expiryYear ?? this.expiryYear,
      holderName: holderName ?? this.holderName,
      details: details ?? this.details,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
