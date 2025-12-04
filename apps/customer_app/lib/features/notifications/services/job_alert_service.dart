import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../bookings/data/booking_repository.dart';
import '../../bookings/models/booking.dart';

class JobAlert {
  final String id;
  final String title;
  final String message;
  final String bookingId;
  final DateTime timestamp;
  final JobAlertType type;

  const JobAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.bookingId,
    required this.timestamp,
    required this.type,
  });
}

enum JobAlertType {
  info,
  success,
  warning,
  error,
}

class JobAlertService {
  final Ref _ref;

  JobAlertService(this._ref);

  Stream<List<JobAlert>> get activeAlertsStream {
    // ignore: deprecated_member_use
    return _ref.watch(userBookingsProvider.stream).map((bookings) {
      final alerts = <JobAlert>[];
      final now = DateTime.now();

      for (final booking in bookings) {
        // Example logic: Alert if booking is today and pending
        if (booking.scheduledDate.year == now.year &&
            booking.scheduledDate.month == now.month &&
            booking.scheduledDate.day == now.day &&
            booking.status == BookingStatus.pending) {
          alerts.add(
            JobAlert(
              id: 'today_pending_${booking.id}',
              title: 'Upcoming Job Today',
              message: 'You have a ${booking.serviceName} scheduled for today.',
              bookingId: booking.id,
              timestamp: now,
              type: JobAlertType.info,
            ),
          );
        }
        
        // Alert if payment failed
        if (booking.status == BookingStatus.paymentFailed) {
           alerts.add(
            JobAlert(
              id: 'payment_failed_${booking.id}',
              title: 'Payment Failed',
              message: 'Payment for ${booking.serviceName} failed. Please retry.',
              bookingId: booking.id,
              timestamp: now,
              type: JobAlertType.error,
            ),
          );
        }

        // Alert if provider assigned
        if (booking.status == BookingStatus.confirmed && booking.providerId != null) {
           alerts.add(
            JobAlert(
              id: 'provider_assigned_${booking.id}',
              title: 'Provider Assigned',
              message: '${booking.providerName} has been assigned to your ${booking.serviceName}.',
              bookingId: booking.id,
              timestamp: booking.providerAssignedAt ?? now,
              type: JobAlertType.success,
            ),
          );
        }

        // Alert if job in progress
        if (booking.status == BookingStatus.inProgress) {
           alerts.add(
            JobAlert(
              id: 'job_in_progress_${booking.id}',
              title: 'Job In Progress',
              message: 'Your ${booking.serviceName} is currently in progress.',
              bookingId: booking.id,
              timestamp: now,
              type: JobAlertType.info,
            ),
          );
        }
      }
      return alerts;
    });
  }
}

final jobAlertServiceProvider = Provider<JobAlertService>((ref) {
  return JobAlertService(ref);
});

final activeJobAlertsProvider = StreamProvider<List<JobAlert>>((ref) {
  final service = ref.watch(jobAlertServiceProvider);
  return service.activeAlertsStream;
});
