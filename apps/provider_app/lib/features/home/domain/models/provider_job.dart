import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Job status enumeration
enum JobStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
}

/// Provider job model
class ProviderJob {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String? customerPhoto;
  final String serviceName;
  final String serviceDescription;
  final String serviceIcon;
  final String? serviceCategory;
  final String? serviceCategoryKey;
  final DateTime scheduledDate;
  final String timeSlot;
  final String address;
  final double price;
  final JobStatus status;
  final String? instructions;
  final DateTime createdAt;
  final DateTime? completedAt;
  final bool requiresRating;
  final String? providerMatchStrategy;
  final String? providerMatchedServiceKey;
  final List<String>? providerServices;
  final List<String>? providerServiceKeys;

  const ProviderJob({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    this.customerPhoto,
    required this.serviceName,
    required this.serviceDescription,
    required this.serviceIcon,
    this.serviceCategory,
    this.serviceCategoryKey,
    required this.scheduledDate,
    required this.timeSlot,
    required this.address,
    required this.price,
    required this.status,
    this.instructions,
    required this.createdAt,
    this.completedAt,
    this.requiresRating = false,
    this.providerMatchStrategy,
    this.providerMatchedServiceKey,
    this.providerServices,
    this.providerServiceKeys,
  });

  /// Check if job is scheduled for today
  bool get isToday {
    final now = DateTime.now();
    return scheduledDate.day == now.day &&
           scheduledDate.month == now.month &&
           scheduledDate.year == now.year;
  }

  /// Check if job is upcoming
  bool get isUpcoming {
    return scheduledDate.isAfter(DateTime.now()) || 
           (isToday && status != JobStatus.completed);
  }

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

  /// Get formatted price
  String get formattedPrice {
    final isWhole = price.truncateToDouble() == price;
    final value = isWhole ? price.toStringAsFixed(0) : price.toStringAsFixed(2);
    return '₹$value';
  }

  /// Get status display text
  String get statusText {
    switch (status) {
      case JobStatus.pending:
        return 'PENDING';
      case JobStatus.confirmed:
        return 'CONFIRMED';
      case JobStatus.inProgress:
        return 'IN PROGRESS';
      case JobStatus.completed:
        return 'COMPLETED';
      case JobStatus.cancelled:
        return 'CANCELLED';
    }
  }

  /// Get status color
  Color get statusColor {
    switch (status) {
      case JobStatus.pending:
        return const Color(0xFFFF9800); // Orange
      case JobStatus.confirmed:
        return const Color(0xFF4CAF50); // Green
      case JobStatus.inProgress:
        return const Color(0xFF2196F3); // Blue
      case JobStatus.completed:
        return const Color(0xFF9C27B0); // Purple
      case JobStatus.cancelled:
        return const Color(0xFFF44336); // Red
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

  /// Create copy with updated fields
  ProviderJob copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? customerPhoto,
    String? serviceName,
    String? serviceDescription,
    String? serviceIcon,
    String? serviceCategory,
    String? serviceCategoryKey,
    DateTime? scheduledDate,
    String? timeSlot,
    String? address,
    double? price,
    JobStatus? status,
    String? instructions,
    DateTime? createdAt,
    DateTime? completedAt,
    bool? requiresRating,
    String? providerMatchStrategy,
    String? providerMatchedServiceKey,
    List<String>? providerServices,
    List<String>? providerServiceKeys,
  }) {
    return ProviderJob(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerPhoto: customerPhoto ?? this.customerPhoto,
      serviceName: serviceName ?? this.serviceName,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      serviceIcon: serviceIcon ?? this.serviceIcon,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      serviceCategoryKey: serviceCategoryKey ?? this.serviceCategoryKey,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      timeSlot: timeSlot ?? this.timeSlot,
      address: address ?? this.address,
      price: price ?? this.price,
      status: status ?? this.status,
      instructions: instructions ?? this.instructions,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      requiresRating: requiresRating ?? this.requiresRating,
      providerMatchStrategy: providerMatchStrategy ?? this.providerMatchStrategy,
      providerMatchedServiceKey: providerMatchedServiceKey ?? this.providerMatchedServiceKey,
      providerServices: providerServices ?? this.providerServices,
      providerServiceKeys: providerServiceKeys ?? this.providerServiceKeys,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerPhoto': customerPhoto,
      'serviceName': serviceName,
      'serviceDescription': serviceDescription,
      'serviceIcon': serviceIcon,
      'serviceCategory': serviceCategory,
      'serviceCategoryKey': serviceCategoryKey,
      'scheduledDate': scheduledDate.toIso8601String(),
      'timeSlot': timeSlot,
      'address': address,
      'price': price,
      'status': status.name,
      'instructions': instructions,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'requiresRating': requiresRating,
      'providerMatchStrategy': providerMatchStrategy,
      'providerMatchedServiceKey': providerMatchedServiceKey,
      'providerServices': providerServices,
      'providerServiceKeys': providerServiceKeys,
    };
  }

  /// Create from JSON
  factory ProviderJob.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value, {DateTime? fallback}) {
      if (value == null) return fallback ?? DateTime.now();
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? (fallback ?? DateTime.now());
      }
      if (value is num) {
        return DateTime.fromMillisecondsSinceEpoch(value.toInt());
      }
      return fallback ?? DateTime.now();
    }

    JobStatus parseStatus(dynamic value) {
      if (value is JobStatus) return value;
      final String statusString = (value?.toString() ?? 'pending').toLowerCase();
      for (final JobStatus status in JobStatus.values) {
        if (status.name.toLowerCase() == statusString) {
          return status;
        }
      }
      return JobStatus.pending;
    }

    double parsePrice(Map<String, dynamic> source) {
      dynamic value = source['price'] ??
          source['amount'] ??
          source['totalAmount'] ??
          source['totalPrice'] ??
          source['finalAmount'];

      if (value is Map) {
        final nested = value['total'] ?? value['value'] ?? value['amount'];
        if (nested != null) {
          value = nested;
        }
      }

      if (value == null) {
        final pricing = source['pricing'];
        if (pricing is Map) {
          value = pricing['total'] ??
              pricing['totalPrice'] ??
              pricing['subtotal'] ??
              pricing['basePrice'];
        }
      }

      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        final sanitized = value.replaceAll(RegExp(r'[^0-9\.-]+'), '');
        return double.tryParse(sanitized) ?? 0;
      }

      return 0;
    }

    String parseTimeSlot(dynamic value) {
      if (value == null) {
        return '';
      }
      if (value is String) {
        return value.trim();
      }
      if (value is Map) {
        final label = value['label'] ?? value['display'];
        final start = value['start'] ?? value['from'];
        final end = value['end'] ?? value['to'];
        if (label is String && label.trim().isNotEmpty) {
          return label.trim();
        }
        if (start != null && end != null) {
          return '${start.toString()} - ${end.toString()}';
        }
        if (start != null) {
          return start.toString();
        }
        if (end != null) {
          return end.toString();
        }
      }
      if (value is Iterable) {
        return value.map((item) => item.toString()).join(' - ');
      }
      return value.toString();
    }

    String parseAddress(dynamic value) {
      if (value == null) {
        return '';
      }
      if (value is String) {
        return value.trim();
      }
      if (value is Map) {
        final parts = <String>[];
        void addPart(dynamic input) {
          if (input == null) return;
          final text = input.toString().trim();
          if (text.isNotEmpty) {
            parts.add(text);
          }
        }

        addPart(value['street']);
        addPart(value['line1']);
        addPart(value['line2']);
        addPart(value['neighborhood']);
        addPart(value['city']);
        addPart(value['state']);
        addPart(value['zipCode'] ?? value['postalCode']);
        addPart(value['country']);

        if (parts.isEmpty && value['formattedAddress'] != null) {
          return value['formattedAddress'].toString();
        }

        return parts.join(', ');
      }
      if (value is Iterable) {
        return value.map((item) => item.toString()).join(', ');
      }
      return value.toString();
    }

    return ProviderJob(
      id: json['id'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? json['customerFullName'] ?? '',
      customerPhone: json['customerPhone'] ??
          json['customerContact'] ??
          json['contactNumber'] ??
          '',
      customerPhoto: json['customerPhoto'] ?? json['customerAvatar'],
      serviceName: json['serviceName'] ?? json['serviceTitle'] ?? '',
      serviceDescription: json['serviceDescription'] ??
          json['serviceDetails'] ??
          '',
      serviceIcon: json['serviceIcon'] ??
          json['icon'] ??
          json['serviceIconName'] ??
          _iconForCategory(json['serviceCategory']),
      serviceCategory: json['serviceCategory'] as String?,
      serviceCategoryKey: json['serviceCategoryKey'] as String?,
      scheduledDate: parseDate(
        json['scheduledDate'] ??
            json['scheduledAt'] ??
            json['serviceDate'] ??
            json['slotDate'],
      ),
      timeSlot: parseTimeSlot(
        json['timeSlot'] ??
            json['scheduledTimeSlot'] ??
            json['slot'] ??
            json['timeWindow'],
      ),
      address: parseAddress(json['address'] ?? json['serviceAddress']),
      price: parsePrice(json),
      status: parseStatus(json['status']),
      instructions: json['instructions'] ?? json['specialInstructions'],
      createdAt: parseDate(json['createdAt'], fallback: DateTime.now()),
      completedAt: json['completedAt'] != null ? parseDate(json['completedAt']) : null,
      requiresRating:
          json['requiresRating'] as bool? ??
          json['requiresProviderRating'] as bool? ??
          false,
      providerMatchStrategy: json['providerMatchStrategy'] as String? ??
          json['matchingStrategy'] as String?,
      providerMatchedServiceKey:
          json['providerMatchedServiceKey'] as String? ??
          json['assignedServiceKey'] as String?,
      providerServices: _readStringList(json['providerServices']),
      providerServiceKeys: _readStringList(json['providerServiceKeys']),
    );
  }

  static List<String>? _readStringList(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is Iterable) {
      return value.whereType<String>().toList(growable: false);
    }
    if (value is Map) {
      final results = <String>[];
      value.forEach((key, val) {
        if (val is bool) {
          if (val) {
            results.add(key.toString());
          }
          return;
        }
        if (val is String) {
          results.add(val);
          return;
        }
        final text = val?.toString().trim();
        if (text != null && text.isNotEmpty) {
          results.add(text);
          return;
        }
        final keyText = key.toString().trim();
        if (keyText.isNotEmpty) {
          results.add(keyText);
        }
      });
      return results.isEmpty ? null : results;
    }
    if (value is String) {
      return <String>[value];
    }
    return null;
  }

  static String _iconForCategory(dynamic category) {
    if (category == null) {
      return 'home_repair_service';
    }
    final normalized = category.toString().toLowerCase();
    if (normalized.contains('clean')) {
      return 'cleaning_services';
    }
    if (normalized.contains('plumb')) {
      return 'plumbing';
    }
    if (normalized.contains('electric')) {
      return 'electrical_services';
    }
    if (normalized.contains('paint')) {
      return 'format_paint';
    }
    if (normalized.contains('smart')) {
      return 'home';
    }
    if (normalized.contains('ac')) {
      return 'ac_unit';
    }
    return 'home_repair_service';
  }
}

/// Demo jobs for testing
List<ProviderJob> get demoUpcomingJobs => [
  ProviderJob(
    id: 'job_1',
    customerId: 'customer_1',
    customerName: 'Priya Sharma',
    customerPhone: '+91 98765 43210',
    customerPhoto: 'https://i.pravatar.cc/150?img=5',
    serviceName: 'AC Service',
    serviceDescription: 'Complete AC maintenance and cleaning',
    serviceIcon: 'ac',
    scheduledDate: DateTime.now().add(const Duration(hours: 2)),
    timeSlot: '10:00 AM - 11:00 AM',
    address: '123, Brigade Road, Bangalore, Karnataka 560025',
    price: 999.0,
    status: JobStatus.confirmed,
    instructions: 'Please check both bedroom ACs',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    requiresRating: false,
  ),
  ProviderJob(
    id: 'job_2',
    customerId: 'customer_2',
    customerName: 'Arjun Reddy',
    customerPhone: '+91 87654 32109',
    customerPhoto: 'https://i.pravatar.cc/150?img=8',
    serviceName: 'Electrical Work',
    serviceDescription: 'Fan installation and wiring check',
    serviceIcon: 'electrical',
    scheduledDate: DateTime.now().add(const Duration(days: 1)),
    timeSlot: '2:00 PM - 3:00 PM',
    address: '456, Koramangala, Bangalore, Karnataka 560034',
    price: 650.0,
    status: JobStatus.confirmed,
    instructions: 'Call before arrival',
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    requiresRating: false,
  ),
  ProviderJob(
    id: 'job_3',
    customerId: 'customer_3',
    customerName: 'Meera Nair',
    customerPhone: '+91 76543 21098',
    customerPhoto: 'https://i.pravatar.cc/150?img=9',
    serviceName: 'Home Cleaning',
    serviceDescription: 'Deep cleaning for 3BHK apartment',
    serviceIcon: 'cleaning',
    scheduledDate: DateTime.now().add(const Duration(days: 2)),
    timeSlot: '9:00 AM - 12:00 PM',
    address: '789, Whitefield, Bangalore, Karnataka 560066',
    price: 1500.0,
    status: JobStatus.pending,
    createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
    requiresRating: false,
  ),
];
