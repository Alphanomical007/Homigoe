import 'package:flutter/foundation.dart';

@immutable
class CompletedEarningEntry {
  const CompletedEarningEntry({
    required this.completedAt,
    required this.amount,
    this.durationMinutes = 0,
  });

  final DateTime completedAt;
  final double amount;
  final int durationMinutes;
}
