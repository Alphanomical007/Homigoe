import 'package:cloud_firestore/cloud_firestore.dart';

class ProviderRateCard {
  final String id;

  final double minimumFare;
  final double includedKm;
  final double perKmCharge;

  final double waitFreeMinutes;
  final double waitPerMinCharge;

  final double customerCancelFee;
  final double noShowFee;

  final bool surgeActive;
  final double surgeMultiplier;
  final String surgeMessage;

  final String currency;
  final DateTime? updatedAt;

  const ProviderRateCard({
    required this.id,
    required this.minimumFare,
    required this.includedKm,
    required this.perKmCharge,
    required this.waitFreeMinutes,
    required this.waitPerMinCharge,
    required this.customerCancelFee,
    required this.noShowFee,
    required this.surgeActive,
    required this.surgeMultiplier,
    required this.surgeMessage,
    required this.currency,
    this.updatedAt,
  });

  factory ProviderRateCard.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};

    DateTime? toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    double toDouble(dynamic value, {double fallback = 0}) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? fallback;
      return fallback;
    }

    return ProviderRateCard(
      id: doc.id,
      minimumFare: toDouble(data['minimumFare'], fallback: 40),
      includedKm: toDouble(data['includedKm'], fallback: 2),
      perKmCharge: toDouble(data['perKmCharge'], fallback: 10),
      waitFreeMinutes: toDouble(data['waitFreeMinutes'], fallback: 5),
      waitPerMinCharge: toDouble(data['waitPerMinCharge'], fallback: 2),
      customerCancelFee: toDouble(data['customerCancelFee'], fallback: 20),
      noShowFee: toDouble(data['noShowFee'], fallback: 30),
      surgeActive: data['surgeActive'] as bool? ?? true,
      surgeMultiplier: toDouble(data['surgeMultiplier'], fallback: 1.2),
      surgeMessage: data['surgeMessage'] as String? ?? 'Demand is High',
      currency: (data['currency'] as String? ?? 'INR').toUpperCase(),
      updatedAt: toDate(data['updatedAt'] ?? data['lastUpdatedAt']),
    );
  }
}
