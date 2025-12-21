import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../shared/theme/design_tokens.dart';

enum JobStatus {
  pending,
  confirmed,
  enRoute,
  inProgress,
  completed,
  cancelled,
}

class ProviderJob {
  final String id;
  final String providerId;
  final String customerId;
  final String customerName;
  final String? customerPhoto;
  final String customerPhone;
  final String serviceId;
  final String serviceName;
  final String serviceDescription;
  final JobStatus status;
  final DateTime scheduledDate;
  final DateTime? completedAt;
  final String timeSlot;
  final double price;
  final String address;
  final Map<String, dynamic> location; // For GeoPoint or lat/lng
  final String? instructions;
  final bool requiresRating;

  const ProviderJob({
    required this.id,
    required this.providerId,
    required this.customerId,
    required this.customerName,
    this.customerPhoto,
    required this.customerPhone,
    required this.serviceId,
    required this.serviceName,
    required this.serviceDescription,
    required this.status,
    required this.scheduledDate,
    this.completedAt,
    required this.timeSlot,
    required this.price,
    required this.address,
    required this.location,
    this.instructions,
    this.requiresRating = false,
  });

  factory ProviderJob.fromJson(Map<String, dynamic> json) {
    return ProviderJob(
      id: json['id'] as String? ?? '',
      providerId: json['providerId'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      customerName: json['customerName'] as String? ?? 'Unknown Customer',
      customerPhoto: json['customerPhoto'] as String?,
      customerPhone: json['customerPhone'] as String? ?? '',
      serviceId: json['serviceId'] as String? ?? '',
      serviceName: json['serviceName'] as String? ?? 'Service',
      serviceDescription: json['serviceDescription'] as String? ?? '',
      status: _parseStatus(json['status'] as String?),
      scheduledDate: _parseDateTime(json['scheduledDate']),
      completedAt: _parseDateTime(json['completedAt']),
      timeSlot: json['timeSlot'] as String? ?? 'Any time',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      address: json['address'] as String? ?? '',
      location: json['location'] as Map<String, dynamic>? ?? {},
      instructions: json['instructions'] as String?,
      requiresRating: json['requiresRating'] as bool? ?? false,
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    // Handle Firestore Timestamp dynamically to keep model pure
    try {
      return (value as dynamic).toDate();
    } catch (_) {
      return DateTime.now();
    }
  }

  static JobStatus _parseStatus(String? status) {
    switch (status) {
      case 'pending':
        return JobStatus.pending;
      case 'confirmed':
        return JobStatus.confirmed;
      case 'en_route':
      case 'enRoute':
        return JobStatus.enRoute;
      case 'in_progress':
      case 'inProgress':
        return JobStatus.inProgress;
      case 'completed':
        return JobStatus.completed;
      case 'cancelled':
        return JobStatus.cancelled;
      default:
        return JobStatus.pending;
    }
  }

  // Getters for UI logic
  
  Color get statusColor {
    switch (status) {
      case JobStatus.pending:
        return DesignTokens.warning;
      case JobStatus.confirmed:
        return DesignTokens.info;
      case JobStatus.enRoute:
        return DesignTokens.info;
      case JobStatus.inProgress:
        return DesignTokens.primary;
      case JobStatus.completed:
        return DesignTokens.success;
      case JobStatus.cancelled:
        return DesignTokens.error;
    }
  }

  String get statusText {
    switch (status) {
      case JobStatus.pending:
        return 'Pending Request';
      case JobStatus.confirmed:
        return 'Confirmed';
      case JobStatus.enRoute:
        return 'En Route';
      case JobStatus.inProgress:
        return 'In Progress';
      case JobStatus.completed:
        return 'Completed';
      case JobStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get formattedPrice {
    return NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 0,
      locale: 'en_IN',
    ).format(price);
  }

  String get formattedDate {
    return DateFormat('MMM d, y').format(scheduledDate);
  }

  bool get isToday {
    final now = DateTime.now();
    return scheduledDate.year == now.year &&
        scheduledDate.month == now.month &&
        scheduledDate.day == now.day;
  }

  IconData get serviceIconData {
    // This is a simplified logic. In a real app, you might map service IDs or types to icons.
    // Or this might have been stored in the DB.
    // For now, return generic or map based on name.
    final name = serviceName.toLowerCase();
    if (name.contains('clean')) return Icons.cleaning_services;
    if (name.contains('repair') || name.contains('fix')) return Icons.build;
    if (name.contains('plumb')) return Icons.plumbing;
    if (name.contains('electric')) return Icons.electrical_services;
    if (name.contains('paint')) return Icons.format_paint;
    if (name.contains('garden') || name.contains('lawn')) return Icons.grass;
    return Icons.work;
  }

  double? get latitude {
    if (location.containsKey('latitude')) {
      return (location['latitude'] as num?)?.toDouble();
    }
    return null;
  }

  double? get longitude {
    if (location.containsKey('longitude')) {
      return (location['longitude'] as num?)?.toDouble();
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'providerId': providerId,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhoto': customerPhoto,
      'customerPhone': customerPhone,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'serviceDescription': serviceDescription,
      'status': _statusToString(status),
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'timeSlot': timeSlot,
      'price': price,
      'address': address,
      'location': location,
      'instructions': instructions,
      'requiresRating': requiresRating,
    };
  }

  String _statusToString(JobStatus status) {
    switch (status) {
      case JobStatus.pending:
        return 'pending';
      case JobStatus.confirmed:
        return 'confirmed';
      case JobStatus.enRoute:
        return 'en_route';
      case JobStatus.inProgress:
        return 'in_progress';
      case JobStatus.completed:
        return 'completed';
      case JobStatus.cancelled:
        return 'cancelled';
    }
  }
}
