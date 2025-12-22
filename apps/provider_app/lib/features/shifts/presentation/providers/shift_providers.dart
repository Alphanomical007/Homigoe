import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/domain/providers/auth_providers.dart';
import '../../data/services/provider_shift_service.dart';
import '../../domain/models/shift_booking.dart';
import '../../domain/models/shift_slot.dart';

final providerShiftServiceProvider = Provider<ProviderShiftService>((ref) {
  return ProviderShiftService();
});

final shiftSlotsForDateProvider = StreamProvider.autoDispose.family<List<ShiftSlot>, String>((ref, date) {
  final service = ref.watch(providerShiftServiceProvider);
  if (date.isEmpty) {
    return Stream.value(const <ShiftSlot>[]);
  }
  return service.watchSlotsForDate(date);
});

final shiftBookingsForDateProvider = StreamProvider.autoDispose.family<List<ShiftBooking>, String>((ref, date) {
  final service = ref.watch(providerShiftServiceProvider);
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty || date.isEmpty) {
    return Stream.value(const <ShiftBooking>[]);
  }
  return service.watchBookingsForDate(providerId: providerId, date: date);
});
