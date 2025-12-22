import 'package:cloud_firestore/cloud_firestore.dart';

class ShiftSlot {
  final String id;
  final String date; // yyyy-MM-dd
  final String category; // e.g. Lunch, Snacks
  final int startMinutes; // minutes since midnight
  final int endMinutes;
  final bool isPeak;
  final String? demand; // e.g. high
  final int capacity;
  final int bookedCount;
  final bool isActive;

  const ShiftSlot({
    required this.id,
    required this.date,
    required this.category,
    required this.startMinutes,
    required this.endMinutes,
    required this.isPeak,
    required this.demand,
    required this.capacity,
    required this.bookedCount,
    required this.isActive,
  });

  factory ShiftSlot.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    int toInt(dynamic value, {int fallback = 0}) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return fallback;
    }

    DateTime? toDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    String fmtDate(DateTime d) {
      final y = d.year.toString().padLeft(4, '0');
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      return '$y-$m-$day';
    }

    int minutesSinceMidnight(DateTime d) => d.hour * 60 + d.minute;

    final DateTime? startAt = toDate(data['startAt'] ?? data['startTime'] ?? data['start']);
    final DateTime? endAt = toDate(data['endAt'] ?? data['endTime'] ?? data['end']);

    final String inferredDate = () {
      final raw = data['date'] ?? data['dateTs'];
      if (raw is String) return raw;
      final d = toDate(raw) ?? startAt;
      return d == null ? '' : fmtDate(d);
    }();

    final int inferredStartMinutes = () {
      final v = data['startMinutes'];
      final direct = toInt(v, fallback: -1);
      if (direct >= 0) return direct;
      return startAt == null ? 0 : minutesSinceMidnight(startAt);
    }();

    final int inferredEndMinutes = () {
      final v = data['endMinutes'];
      final direct = toInt(v, fallback: -1);
      if (direct >= 0) return direct;
      return endAt == null ? (inferredStartMinutes + 60) : minutesSinceMidnight(endAt);
    }();

    return ShiftSlot(
      id: doc.id,
      date: inferredDate,
      category: data['category'] as String? ?? 'Shift',
      startMinutes: inferredStartMinutes,
      endMinutes: inferredEndMinutes,
      isPeak: data['isPeak'] == true,
      demand: data['demand'] as String?,
      capacity: toInt(data['capacity'], fallback: 0),
      bookedCount: toInt(data['bookedCount'], fallback: 0),
      isActive: data['isActive'] != false,
    );
  }

  bool get isFull => capacity > 0 && bookedCount >= capacity;
}
