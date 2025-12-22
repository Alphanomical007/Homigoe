import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/shift_booking.dart';
import '../../domain/models/shift_slot.dart';

class ProviderShiftService {
  ProviderShiftService._internal({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static ProviderShiftService? _testInstance;
  static final ProviderShiftService _instance = ProviderShiftService._internal();

  factory ProviderShiftService({FirebaseFirestore? firestore}) {
    if (_testInstance != null) return _testInstance!;
    if (firestore != null) return ProviderShiftService._internal(firestore: firestore);
    return _instance;
  }

  @visibleForTesting
  static void debugOverride(ProviderShiftService instance) {
    _testInstance = instance;
  }

  @visibleForTesting
  static void resetDebugOverride() {
    _testInstance = null;
  }

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _slots =>
      _firestore.collection('shift_slots');

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection('shift_bookings');

  Stream<List<ShiftSlot>> watchSlotsForDate(String date) {
    String fmtDate(DateTime d) {
      final y = d.year.toString().padLeft(4, '0');
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      return '$y-$m-$day';
    }

    String? normalizeDateString(String raw) {
      final cleaned = raw.trim();
      if (cleaned.isEmpty) return null;

      // If the string is already in yyyy-MM-dd, keep it.
      final simple = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      if (simple.hasMatch(cleaned)) return cleaned;

      // Handle common variants like yyyy-MM-ddTHH:mm:ss or yyyy-MM-dd HH:mm:ss.
      final splitOn = cleaned.contains('T')
          ? 'T'
          : (cleaned.contains(' ') ? ' ' : null);
      if (splitOn != null) {
        final head = cleaned.split(splitOn).first.trim();
        if (simple.hasMatch(head)) return head;
      }

      // Last resort: attempt DateTime.parse.
      try {
        final parsed = DateTime.parse(cleaned);
        return fmtDate(parsed);
      } catch (_) {
        return null;
      }
    }

    DateTime? asDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    // We intentionally avoid compound Firestore queries here to:
    // - not require composite indexes,
    // - not miss docs where `isActive` is absent,
    // - handle `date` stored as either String or Timestamp.
    return _slots.limit(500).snapshots().map((snapshot) {
      final filtered = <ShiftSlot>[];

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final dynamic rawDate = data['date'] ??
          data['dateTs'] ??
          data['startAt'] ??
          data['startTime'] ??
          data['start'];

        final DateTime? dateObj = rawDate is String ? null : asDate(rawDate);
        final String? slotDateFromString = rawDate is String
          ? normalizeDateString(rawDate)
          : null;

        final String? slotDateLocal = dateObj == null ? null : fmtDate(dateObj);
        final String? slotDateUtc = dateObj == null ? null : fmtDate(dateObj.toUtc());

        final bool matches = <String?>[slotDateFromString, slotDateLocal, slotDateUtc]
          .where((v) => v?.isNotEmpty ?? false)
          .contains(date);
        if (!matches) continue;

        final bool isActive = data['isActive'] != false;
        if (!isActive) continue;

        final slot = ShiftSlot.fromDoc(doc);
        if (slot.date.isEmpty) continue;
        filtered.add(slot);
      }

      filtered.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
      return filtered;
    });
  }

  Stream<List<ShiftBooking>> watchBookingsForDate({
    required String providerId,
    required String date,
  }) {
    return _bookings
        .where('providerId', isEqualTo: providerId)
        .where('date', isEqualTo: date)
        .limit(200)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ShiftBooking.fromDoc(doc))
            .toList(growable: false));
  }

  Future<void> toggleBooking({
    required String providerId,
    required ShiftSlot slot,
    required bool shouldBook,
  }) async {
    if (providerId.isEmpty) {
      throw Exception('Missing provider id');
    }
    if (slot.id.isEmpty) {
      throw Exception('Missing slot id');
    }

    final bookingDocId = '${slot.date}_${slot.id}_$providerId';
    final bookingRef = _bookings.doc(bookingDocId);
    final slotRef = _slots.doc(slot.id);

    await _firestore.runTransaction((txn) async {
      final slotSnap = await txn.get(slotRef);
      final slotData = slotSnap.data() ?? <String, dynamic>{};
      final int capacity = (slotData['capacity'] as num?)?.toInt() ?? 0;
      final int booked = (slotData['bookedCount'] as num?)?.toInt() ?? 0;

      final bookingSnap = await txn.get(bookingRef);
      final bool alreadyBooked = bookingSnap.exists;

      if (shouldBook) {
        if (alreadyBooked) {
          return;
        }
        if (capacity > 0 && booked >= capacity) {
          throw Exception('This shift is already full');
        }

        txn.set(bookingRef, <String, dynamic>{
          'providerId': providerId,
          'date': slot.date,
          'slotId': slot.id,
          'category': slot.category,
          'startMinutes': slot.startMinutes,
          'endMinutes': slot.endMinutes,
          'createdAt': FieldValue.serverTimestamp(),
        });

        txn.update(slotRef, <String, dynamic>{
          'bookedCount': FieldValue.increment(1),
        });
      } else {
        if (!alreadyBooked) {
          return;
        }

        txn.delete(bookingRef);
        txn.update(slotRef, <String, dynamic>{
          'bookedCount': FieldValue.increment(-1),
        });
      }
    });
  }
}
