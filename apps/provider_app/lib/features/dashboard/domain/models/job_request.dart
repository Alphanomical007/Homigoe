

/// Represents a job request with all its details
/// Represents a job request with all its details
class JobRequest {
  final String id;
  final String serviceName;
  final String customerName;
  final String address;
  final DateTime scheduledAt;
  final double amount;
  final JobStatus status;
  final String customerId;
  final String? serviceId;
  final String? serviceIcon;
  final String? customerPhone;
  final String? serviceDescription;
  final String? instructions;
  final String currency;
  final List<Map<String, dynamic>>? adminLog;
  final List<Map<String, dynamic>>? statusHistory;
  final double? latitude;
  final double? longitude;

  const JobRequest({
    required this.id,
    required this.serviceName,
    required this.customerName,
    required this.address,
    required this.scheduledAt,
    required this.amount,
    required this.status,
    required this.customerId,
    this.serviceId,
    this.serviceIcon,
    this.customerPhone,
    this.serviceDescription,
    this.instructions,
    this.currency = 'INR',
    this.adminLog,
    this.statusHistory,
    this.latitude,
    this.longitude,
  });

  factory JobRequest.fromJson(Map<String, dynamic> json) {
    return JobRequest(
      id: json['id'] as String,
      serviceName: json['serviceName'] as String,
      customerName: json['customerName'] as String,
      address: json['address'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      amount: (json['amount'] as num).toDouble(),
      status: JobStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => JobStatus.pending,
      ),
      customerId: json['customerId'] as String? ?? '',
      serviceId: json['serviceId'] as String?,
      serviceIcon: json['serviceIcon'] as String?,
      customerPhone: json['customerPhone'] as String?,
      serviceDescription: json['serviceDescription'] as String?,
      instructions: json['instructions'] as String?,
      currency: json['currency'] as String? ?? 'INR',
      adminLog: (json['adminLog'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
      statusHistory: (json['statusHistory'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceName': serviceName,
      'customerName': customerName,
      'address': address,
      'scheduledAt': scheduledAt.toIso8601String(),
      'amount': amount,
      'status': status.name, // Access enum name
      'customerId': customerId,
      'serviceId': serviceId,
      'serviceIcon': serviceIcon,
      'customerPhone': customerPhone,
      'serviceDescription': serviceDescription,
      'instructions': instructions,
      'currency': currency,
      'adminLog': adminLog,
      'statusHistory': statusHistory,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  JobRequest copyWith({
    String? id,
    String? serviceName,
    String? customerName,
    String? address,
    DateTime? scheduledAt,
    double? amount,
    JobStatus? status,
    String? customerId,
    String? serviceId,
    String? serviceIcon,
    String? customerPhone,
    String? serviceDescription,
    String? instructions,
    String? currency,
    List<Map<String, dynamic>>? adminLog,
    List<Map<String, dynamic>>? statusHistory,
    double? latitude,
    double? longitude,
  }) {
    return JobRequest(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      customerName: customerName ?? this.customerName,
      address: address ?? this.address,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      customerId: customerId ?? this.customerId,
      serviceId: serviceId ?? this.serviceId,
      serviceIcon: serviceIcon ?? this.serviceIcon,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      instructions: instructions ?? this.instructions,
      currency: currency ?? this.currency,
      adminLog: adminLog ?? this.adminLog,
      statusHistory: statusHistory ?? this.statusHistory,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

// Extension to convert JobRequest to ProviderJob (to avoid circular dependency if possible, or just helper)
// But since we are inside models, let's just make it a method or extension if ProviderJob is accessible.
// Since we can't easily import ProviderJob here without checking, let's do it in the dashboard page or 
// add the valid import. For now, we'll keep the model pure data.
// Actually, better to place the conversion in the DashboardPage logic or a mapper file.

/// Status of a job request
enum JobStatus {
  pending,
  accepted,
  confirmed,
  inProgress,
  completed,
  cancelled,
}
