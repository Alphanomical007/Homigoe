import 'package:flutter/material.dart';

/// Booking status enumeration
enum BookingStatus {
  confirmed,
  inProgress,
  completed,
  cancelled,
  rescheduled,
}

/// Booking data model
class Booking {
  final String id;
  final String serviceName;
  final String serviceDescription;
  final String serviceIcon;
  final DateTime scheduledDate;
  final String timeSlot;
  final String address;
  final double price;
  final BookingStatus status;
  final String? providerName;
  final String? providerPhoto;
  final double? providerRating;
  final String? providerPhone;
  final String? instructions;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.serviceName,
    required this.serviceDescription,
    required this.serviceIcon,
    required this.scheduledDate,
    required this.timeSlot,
    required this.address,
    required this.price,
    required this.status,
    this.providerName,
    this.providerPhoto,
    this.providerRating,
    this.providerPhone,
    this.instructions,
    required this.createdAt,
  });

  /// Check if booking is in the past
  bool get isPast {
    final now = DateTime.now();
    final bookingDateTime = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      int.parse(timeSlot.split(':')[0]),
    );
    return bookingDateTime.isBefore(now) || status == BookingStatus.completed || status == BookingStatus.cancelled;
  }

  /// Check if booking is upcoming
  bool get isUpcoming => !isPast;

  /// Get formatted date string
  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final day = scheduledDate.day;
    final month = months[scheduledDate.month - 1];
    final year = scheduledDate.year;
    
    return '$day $month $year';
  }

  /// Get status display text
  String get statusText {
    switch (status) {
      case BookingStatus.confirmed:
        return 'CONFIRMED';
      case BookingStatus.inProgress:
        return 'IN PROGRESS';
      case BookingStatus.completed:
        return 'COMPLETED';
      case BookingStatus.cancelled:
        return 'CANCELLED';
      case BookingStatus.rescheduled:
        return 'RESCHEDULED';
    }
  }

  /// Get status color
  Color get statusColor {
    switch (status) {
      case BookingStatus.confirmed:
        return const Color(0xFF4CAF50); // Green
      case BookingStatus.inProgress:
        return const Color(0xFF2196F3); // Blue
      case BookingStatus.completed:
        return const Color(0xFF9C27B0); // Purple
      case BookingStatus.cancelled:
        return const Color(0xFFF44336); // Red
      case BookingStatus.rescheduled:
        return const Color(0xFFFF9800); // Orange
    }
  }

  /// Get service icon
  IconData get serviceIconData {
    switch (serviceIcon) {
      case 'ac':
        return Icons.ac_unit;
      case 'cleaning':
        return Icons.cleaning_services;
      case 'plumbing':
        return Icons.plumbing;
      case 'electrical':
        return Icons.electrical_services;
      case 'painting':
        return Icons.format_paint;
      default:
        return Icons.home_repair_service;
    }
  }
}