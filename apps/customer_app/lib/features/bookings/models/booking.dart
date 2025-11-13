import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Booking status enumeration
enum BookingStatus {
  pending,
  paymentProcessing,
  paymentFailed,
  confirmed,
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
      case BookingStatus.paymentProcessing:
        return 'PAYMENT PROCESSING';
      case BookingStatus.paymentFailed:
        return 'PAYMENT FAILED';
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

  Color get color {
    switch (this) {
      case BookingStatus.pending:
        return const Color(0xFF9E9E9E); // Grey
      case BookingStatus.paymentProcessing:
        return const Color(0xFF2196F3); // Blue
      case BookingStatus.paymentFailed:
        return const Color(0xFFF44336); // Red
      case BookingStatus.confirmed:
        return const Color(0xFF4CAF50); // Green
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
      case 'payment_processing':
        return BookingStatus.paymentProcessing;
      case 'payment_failed':
        return BookingStatus.paymentFailed;
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'in_progress':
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
      case BookingStatus.paymentProcessing:
        return 'payment_processing';
      case BookingStatus.paymentFailed:
        return 'payment_failed';
      case BookingStatus.confirmed:
        return 'confirmed';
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
  final String? preferredProviderId;
  final String? instructions;
  final String? paymentIntentId;
  final String? paymentStatus;
  final String? otp; // 6-digit OTP for job verification
  final DateTime createdAt;
  final DateTime updatedAt;

  const Booking({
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
  this.preferredProviderId,
    this.instructions,
    this.paymentIntentId,
    this.paymentStatus,
    this.otp,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPast {
    final now = DateTime.now();
    if (status == BookingStatus.completed || status == BookingStatus.cancelled) {
      return true;
    }
    return scheduledDate.isBefore(now);
  }

  bool get isUpcoming => !isPast;

  String get formattedDate => DateFormat('dd MMM yyyy').format(scheduledDate);

  String get formattedAmount =>
      NumberFormat.simpleCurrency(name: currency.toUpperCase())
          .format(price);

  String get statusText => status.label;

  Color get statusColor => status.color;

  IconData get serviceIconData {
    switch (serviceIcon) {
      case 'ac':
      case 'ac_unit':
        return Icons.ac_unit;
      case 'cleaning':
      case 'cleaning_services':
        return Icons.cleaning_services;
      case 'plumbing':
        return Icons.plumbing;
      case 'electrical':
      case 'electrical_services':
        return Icons.electrical_services;
      case 'painting':
      case 'format_paint':
        return Icons.format_paint;
      case 'delivery':
        return Icons.delivery_dining;
      case 'moving':
        return Icons.local_shipping;
      default:
        return Icons.home_repair_service;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': userId,
      'serviceName': serviceName,
      'service': serviceName,
      'serviceDescription': serviceDescription,
      'serviceIcon': serviceIcon,
      'serviceCategory': serviceCategory,
      'serviceCategoryKey': serviceCategoryKey,
      'scheduledAt': Timestamp.fromDate(scheduledDate),
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'timeSlot': timeSlot,
      'address': address,
      'currency': currency,
      'totalAmount': price,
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
      'providerAssignedAt': providerAssignedAt == null
          ? null
          : Timestamp.fromDate(providerAssignedAt!),
      'preferredProviderId': preferredProviderId,
      'instructions': instructions,
      'otp': otp,
      'payment': {
        'intentId': paymentIntentId,
        'status': paymentStatus,
      },
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory Booking.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    final Map<String, dynamic> payment = data['payment'] is Map
      ? Map<String, dynamic>.from(data['payment'] as Map)
      : <String, dynamic>{};
    final Map<String, dynamic> pricing = data['pricing'] is Map
      ? Map<String, dynamic>.from(data['pricing'] as Map)
      : <String, dynamic>{};
    final Map<String, dynamic> serviceCategoryData =
      data['serviceCategory'] is Map
        ? Map<String, dynamic>.from(data['serviceCategory'] as Map)
        : <String, dynamic>{};

    final DateTime scheduledAt =
        (data['scheduledDate'] as Timestamp?)?.toDate() ??
        (data['scheduledAt'] as Timestamp?)?.toDate() ??
        (data['scheduledTime'] as Timestamp?)?.toDate() ??
        DateTime.now();
    final DateTime createdAt =
        (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    final DateTime updatedAt =
        (data['updatedAt'] as Timestamp?)?.toDate() ?? createdAt;

    return Booking(
      id: snapshot.id,
      userId: (data['customerId'] as String?) ?? '',
      serviceName: (data['serviceName'] as String?) ?? 'Service',
      serviceDescription: data['serviceDescription'] as String?,
      serviceIcon: (data['serviceIcon'] as String?) ?? 'home_repair_service',
      serviceCategory: _readCategory(data['serviceCategory']),
      serviceCategoryKey: (data['serviceCategoryKey'] as String?) ??
          (serviceCategoryData['key'] as String?) ??
          (serviceCategoryData['id'] as String?),
      scheduledDate: scheduledAt,
      timeSlot: _readTimeSlot(data['timeSlot'] ?? data['scheduledTimeSlot']),
      address: _readAddress(data['address']),
      currency: _readCurrency(data['currency'] ?? pricing['currency']),
      price: _readDouble(
        data['price'] ??
            data['totalAmount'] ??
            data['totalPrice'] ??
            pricing['total'],
      ),
      status: BookingStatusMapper.fromString(
        (data['status'] as String?) ?? 'pending',
      ),
      providerId: data['providerId'] as String?,
      providerName: data['providerName'] as String?,
      providerPhoto: data['providerPhoto'] as String?,
      providerRating: (data['providerRating'] as num?)?.toDouble(),
      providerPhone: data['providerPhone'] as String?,
      providerMatchStrategy: data['providerMatchStrategy'] as String?,
      providerServices: _readStringList(data['providerServices']),
      providerServiceKeys: _readStringList(data['providerServiceKeys']),
      providerMatchedServiceKey: data['providerMatchedServiceKey'] as String?,
      providerAssignedAt:
          (data['providerAssignedAt'] as Timestamp?)?.toDate(),
      preferredProviderId: data['preferredProviderId'] as String?,
      instructions: data['instructions'] as String?,
      otp: data['otp'] as String?,
      paymentIntentId: (data['paymentIntentId'] as String?) ??
          (payment['intentId'] as String?),
      paymentStatus: (data['paymentStatus'] as String?) ??
          (payment['status'] as String?),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static double _readDouble(dynamic value) {
    if (value is int) {
      return value.toDouble();
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? 0;
    }
    return 0;
  }

  static List<String>? _readStringList(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is List) {
      return value.map((e) => e.toString()).toList(growable: false);
    }
    if (value is Iterable) {
      return value.map((e) => e.toString()).toList(growable: false);
    }
    if (value is Map) {
      // If it's a map, try to extract string values
      return value.values.map((e) => e.toString()).toList(growable: false);
    }
    if (value is String) {
      return [value];
    }
    return null;
  }

  static String? _readCategory(dynamic value) {
    if (value is String) {
      return value;
    }
    if (value is Map) {
      final map = value.cast<String, dynamic>();
      return (map['name'] as String?) ??
          (map['label'] as String?) ??
          (map['title'] as String?);
    }
    return null;
  }

  static String _readAddress(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    if (value is Map) {
      final map = value.cast<String, dynamic>();
      final parts = <String>[];
      for (final key in ['line1', 'line2', 'city', 'state', 'postalCode']) {
        final part = map[key];
        if (part is String && part.trim().isNotEmpty) {
          parts.add(part.trim());
        }
      }
      if (parts.isNotEmpty) {
        return parts.join(', ');
      }
    }
    return 'Address unavailable';
  }

  static String _readTimeSlot(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    if (value is Map) {
      final map = value.cast<String, dynamic>();
      final start = map['start'];
      final end = map['end'];
      if (start is String && end is String) {
        return '$start - $end';
      }
    }
    return 'To be scheduled';
  }

  static String _readCurrency(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.toLowerCase();
    }
    if (value is Map) {
      final map = value.cast<String, dynamic>();
      final code = (map['code'] as String?) ??
          (map['currency'] as String?) ??
          (map['symbol'] as String?);
      if (code != null && code.trim().isNotEmpty) {
        return code.toLowerCase();
      }
    }
    return 'inr';
  }
}