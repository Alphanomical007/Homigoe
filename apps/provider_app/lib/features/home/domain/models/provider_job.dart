import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../shared/utils/format_utils.dart';
import '../../../../shared/utils/service_utils.dart';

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
  final String? serviceId;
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
  final Map<String, dynamic>? reviewStatus;
  final double? latitude;
  final double? longitude;

  /// Compatibility getter for UI that uses 'location'
  String get location => address;

  const ProviderJob({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    this.customerPhoto,
    this.serviceId,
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
    this.reviewStatus,
    this.latitude,
    this.longitude,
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
    return FormatUtils.formatDate(scheduledDate);
  }

  /// Get formatted price
  String get formattedPrice {
    final isWhole = price.truncateToDouble() == price;
    return FormatUtils.formatCurrency(price, decimalDigits: isWhole ? 0 : 2);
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
    return ServiceUtils.getIconData(serviceIcon);
  }

  /// Create copy with updated fields
  ProviderJob copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? customerPhoto,
    String? serviceId,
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
    Map<String, dynamic>? reviewStatus,
    double? latitude,
    double? longitude,
  }) {
    return ProviderJob(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerPhoto: customerPhoto ?? this.customerPhoto,
      serviceId: serviceId ?? this.serviceId,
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
      reviewStatus: reviewStatus ?? this.reviewStatus,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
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
      'serviceId': serviceId,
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
      'reviewStatus': reviewStatus,
      'latitude': latitude,
      'longitude': longitude,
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
      serviceId: json['serviceId'] ?? json['service_id'] as String?,
      serviceName: json['serviceName'] ?? json['serviceTitle'] ?? '',
      serviceDescription: json['serviceDescription'] ??
          json['serviceDetails'] ??
          '',
      serviceIcon: json['serviceIcon'] ??
          json['icon'] ??
          json['serviceIconName'] ??
          ServiceUtils.getIconNameFromCategory(json['serviceCategory']),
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
      reviewStatus: json['reviewStatus'] as Map<String, dynamic>?,
      latitude: _parseCoordinate(json, 'latitude'),
      longitude: _parseCoordinate(json, 'longitude'),
    );
  }

  static double? _parseCoordinate(Map<String, dynamic> json, String key) {
    if (json.containsKey(key) && json[key] != null) {
      return (json[key] as num).toDouble();
    }
    // Fallback: Check inside address map if it exists
    if (json['address'] is Map) {
      final addr = json['address'] as Map<String, dynamic>;
      if (addr.containsKey(key) && addr[key] != null) {
        return (addr[key] as num).toDouble();
      }
    }
    return null;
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
}




