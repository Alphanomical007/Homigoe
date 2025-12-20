import 'package:flutter/material.dart';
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
    this.icon,
    this.providerName,
    this.providerPhoto,
  });

  final IconData? icon;
  final String? providerName;
  final String? providerPhoto;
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
    // Watch the bookings provider directly
    // ignore: deprecated_member_use
    return _ref.watch(userBookingsProvider.stream).map((bookings) {
      final alerts = <JobAlert>[];
      
      for (final booking in bookings) {
        // Active Statuses
        if (booking.isUpcoming) { // Use the getter we saw in Booking model
          
          String title = booking.serviceName;
          String message = 'Details';
          JobAlertType type = JobAlertType.info;

          if (booking.status == BookingStatus.inProgress) {
            title = 'Service In Progress'; // Simplified
            message = booking.providerName != null 
                ? '${booking.providerName} is working' 
                : 'Service is being fulfilled';
            type = JobAlertType.info;
          } else if (booking.status == BookingStatus.confirmed) {
            title = 'Booking Confirmed';
            message = booking.providerAssignedAt != null
                ? '${booking.providerName} assigned'
                : 'Scheduled for ${booking.scheduledDate.hour}:${booking.scheduledDate.minute.toString().padLeft(2, '0')}';
            type = JobAlertType.success;
          } else if (booking.status == BookingStatus.searching) {
            title = 'Finding Provider';
            message = 'Looking for the best expert...';
            type = JobAlertType.warning;
          } else if (booking.status == BookingStatus.pending) {
             title = 'Booking Pending';
             message = 'Waiting for confirmation';
             type = JobAlertType.info;
          }

          alerts.add(
            JobAlert(
              id: 'active_${booking.id}',
              title: title,
              message: message,
              bookingId: booking.id,
              timestamp: booking.scheduledDate,
              type: type,
              icon: booking.serviceIconData,
              providerName: booking.providerName,
              providerPhoto: booking.providerPhoto,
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
