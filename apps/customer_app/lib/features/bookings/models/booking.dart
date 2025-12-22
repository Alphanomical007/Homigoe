import 'package:flutter/material.dart';
import '../../../../shared/utils/format_utils.dart';
import '../../../../shared/utils/service_utils.dart';

/// Booking status enumeration
enum BookingStatus {
  pending, // Initial state before payment/dispatch
  searching, // Actively looking for providers
  paymentProcessing,
  paymentFailed,
  confirmed,
  enRoute,
  inProgress,
  completed,
  cancelled,
  rescheduled,
}

extension BookingStatusMapper on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'PENDING';
      case BookingStatus.searching:
        return 'FINDING PROVIDER';
      case BookingStatus.paymentProcessing:
        return 'PAYMENT PROCESSING';
      case BookingStatus.paymentFailed:
        return 'PAYMENT FAILED';
      case BookingStatus.confirmed:
        return 'CONFIRMED';
      case BookingStatus.enRoute:
        return 'PROVIDER EN ROUTE';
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

  Color get color {
    switch (this) {
      case BookingStatus.pending:
        return const Color(0xFF9E9E9E); // Grey
      case BookingStatus.searching:
        return const Color(0xFFFF9800); // Orange pulse
      case BookingStatus.paymentProcessing:
        return const Color(0xFF2196F3); // Blue
      case BookingStatus.paymentFailed:
        return const Color(0xFFF44336); // Red
      case BookingStatus.confirmed:
        return const Color(0xFF4CAF50); // Green
      case BookingStatus.enRoute:
        return const Color(0xFF2196F3); // Blue
      case BookingStatus.inProgress:
        return const Color(0xFF3F51B5); // Indigo
      case BookingStatus.completed:
        return const Color(0xFF9C27B0); // Purple
      case BookingStatus.cancelled:
        return const Color(0xFFB71C1C); // Dark red
      case BookingStatus.rescheduled:
        return const Color(0xFFFF9800); // Orange
    }
  }

  static BookingStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return BookingStatus.pending;
      case 'searching':
      case 'SEARCHING': // Handle backend uppercase
        return BookingStatus.searching;
      case 'payment_processing':
        return BookingStatus.paymentProcessing;
      case 'payment_failed':
        return BookingStatus.paymentFailed;
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'en_route':
      case 'enRoute':
        return BookingStatus.enRoute;
      case 'in_progress':
      case 'inProgress':
        return BookingStatus.inProgress;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      case 'rescheduled':
        return BookingStatus.rescheduled;
      default:
        return BookingStatus.pending;
    }
  }

  String get firestoreValue {
    switch (this) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.searching:
        return 'searching';
      case BookingStatus.paymentProcessing:
        return 'payment_processing';
      case BookingStatus.paymentFailed:
        return 'payment_failed';
      case BookingStatus.confirmed:
        return 'confirmed';
      case BookingStatus.enRoute:
        return 'en_route';
      case BookingStatus.inProgress:
        return 'in_progress';
      case BookingStatus.completed:
        return 'completed';
      case BookingStatus.cancelled:
        return 'cancelled';
      case BookingStatus.rescheduled:
        return 'rescheduled';
    }
  }
}

/// Booking data model
class Booking {
  final String id;
  final String userId;
  final String serviceName;
  final String? serviceDescription;
  final String serviceIcon;
  final String? serviceCategory;
  final String? serviceCategoryKey;
  final DateTime scheduledDate;
  final String timeSlot;
  final String address;
  final String currency;
  final double price;
  final BookingStatus status;
  final double? latitude;
  final double? longitude;
  final String? providerId;
  final String? providerName;
  final String? providerPhoto;
  final double? providerRating;
  final String? providerPhone;
  final String? providerMatchStrategy;
  final List<String>? providerServices;
  final List<String>? providerServiceKeys;
  final String? providerMatchedServiceKey;
  final DateTime? providerAssignedAt;
  final String? instructions;
  final String? paymentStatus;
  final String? otp;
  final List<Map<String, dynamic>>? adminLog;
  final List<Map<String, dynamic>>? statusHistory;
  final Map<String, dynamic>? reviewStatus;

  Booking({
    required this.id,
    required this.userId,
    required this.serviceName,
    this.serviceDescription,
    required this.serviceIcon,
    this.serviceCategory,
    this.serviceCategoryKey,
    required this.scheduledDate,
    required this.timeSlot,
    required this.address,
    this.latitude,
    this.longitude,
    required this.currency,
    required this.price,
    required this.status,
    this.providerId,
    this.providerName,
    this.providerPhoto,
    this.providerRating,
    this.providerPhone,
    this.providerMatchStrategy,
    this.providerServices,
    this.providerServiceKeys,
    this.providerMatchedServiceKey,
    this.providerAssignedAt,
    this.instructions,
    this.paymentStatus,
    this.otp,
    this.adminLog,
    this.statusHistory,
    this.reviewStatus,
  });

  bool get isUpcoming {
    return status == BookingStatus.pending ||
           status == BookingStatus.searching ||
           status == BookingStatus.paymentProcessing ||
           status == BookingStatus.confirmed ||
           status == BookingStatus.enRoute ||
           status == BookingStatus.rescheduled ||
           status == BookingStatus.inProgress;
  }

  bool get isPast {
    return status == BookingStatus.completed ||
           status == BookingStatus.cancelled ||
           status == BookingStatus.paymentFailed;
  }

  Color get statusColor => status.color;
  String get statusText => status.label;
  
  String get formattedAmount {
    return FormatUtils.formatCurrency(
      price,
      symbol: '₹',
      decimalDigits: 0,
    );
  }

  String get formattedDate {
    return FormatUtils.formatDate(scheduledDate);
  }

  IconData get serviceIconData {
    return ServiceUtils.getIconData(serviceIcon);
  }

  String get providerMatchLabel {
    final String strategy = switch (providerMatchStrategy) {
      'preferred' => 'Preferred provider',
      'auto' => 'Auto-matched provider',
      String value when value.isNotEmpty => value[0].toUpperCase() + value.substring(1),
      _ => 'Service Provider',
    };

    if (providerMatchedServiceKey == null ||
        providerMatchedServiceKey!.isEmpty) {
      return strategy;
    }

    final String key = providerMatchedServiceKey!
        .replaceAll('-', ' ')
        .split(' ')
        .map((word) => word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
        .join(' ');

    return '$strategy • $key';
  }

  factory Booking.fromFirestore(Map<String, dynamic> data, String id) {
    // Extract lat/lng from address map if available, or top-level if migrated
    double? lat;
    double? lng;

    if (data['address'] is Map) {
      final addr = data['address'] as Map<String, dynamic>;
      lat = (addr['latitude'] as num?)?.toDouble();
      lng = (addr['longitude'] as num?)?.toDouble();
    } else {
       lat = (data['latitude'] as num?)?.toDouble();
       lng = (data['longitude'] as num?)?.toDouble();
    }

    return Booking(
      id: id,
      userId: data['userId'] ?? '',
      serviceName: data['serviceName'] ?? 'Service',
      serviceDescription: data['serviceDescription'],
      serviceIcon: data['serviceIcon'] ?? 'default',
      serviceCategory: data['serviceCategory'],
      serviceCategoryKey: data['serviceCategoryKey'],
      scheduledDate: (data['scheduledDate'] as dynamic)?.toDate() ?? DateTime.now(),
      timeSlot: data['timeSlot'] ?? 'To be scheduled',
      address: data['address'] is Map 
          ? (data['address']['line1'] ?? 'Address unavailable')
          : (data['address'] ?? 'Address unavailable'),
      latitude: lat,
      longitude: lng,
      currency: data['currency'] ?? 'inr',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      status: BookingStatusMapper.fromString(data['status'] ?? 'pending'),
      providerId: data['providerId'],
      providerName: data['providerName'],
      providerPhoto: data['providerPhoto'],
      providerRating: (data['providerRating'] as num?)?.toDouble(),
      providerPhone: data['providerPhone'],
      providerMatchStrategy: data['providerMatchStrategy'],
      providerServices: (data['providerServices'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      providerServiceKeys: (data['providerServiceKeys'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      providerMatchedServiceKey: data['providerMatchedServiceKey'],
      providerAssignedAt: (data['providerAssignedAt'] as dynamic)?.toDate(),
      instructions: data['instructions'],
      paymentStatus: data['paymentStatus'],
      otp: data['otp'],
      adminLog: (data['adminLog'] as List<dynamic>?)?.map((e) => e as Map<String, dynamic>).toList(),
      statusHistory: (data['statusHistory'] as List<dynamic>?)?.map((e) => e as Map<String, dynamic>).toList(),
      reviewStatus: data['reviewStatus'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'serviceName': serviceName,
      'serviceDescription': serviceDescription,
      'serviceIcon': serviceIcon,
      'serviceCategory': serviceCategory,
      'serviceCategoryKey': serviceCategoryKey,
      'scheduledDate': scheduledDate,
      'timeSlot': timeSlot,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'currency': currency,
      'price': price,
      'status': status.firestoreValue,
      'providerId': providerId,
      'providerName': providerName,
      'providerPhoto': providerPhoto,
      'providerRating': providerRating,
      'providerPhone': providerPhone,
      'providerMatchStrategy': providerMatchStrategy,
      'providerServices': providerServices,
      'providerServiceKeys': providerServiceKeys,
      'providerMatchedServiceKey': providerMatchedServiceKey,
      'providerAssignedAt': providerAssignedAt,
      'instructions': instructions,
      'paymentStatus': paymentStatus,
      'otp': otp,
      'adminLog': adminLog,
      'statusHistory': statusHistory,
      'reviewStatus': reviewStatus,
    };
  }
}