// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$JobRequestImpl _$$JobRequestImplFromJson(Map<String, dynamic> json) =>
    _$JobRequestImpl(
      id: json['id'] as String,
      serviceName: json['serviceName'] as String,
      customerName: json['customerName'] as String,
      address: json['address'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      amount: (json['amount'] as num).toDouble(),
      status: $enumDecode(_$JobStatusEnumMap, json['status']),
      customerPhone: json['customerPhone'] as String?,
      serviceDescription: json['serviceDescription'] as String?,
      instructions: json['instructions'] as String?,
      currency: json['currency'] as String? ?? 'INR',
    );

Map<String, dynamic> _$$JobRequestImplToJson(_$JobRequestImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'serviceName': instance.serviceName,
      'customerName': instance.customerName,
      'address': instance.address,
      'scheduledAt': instance.scheduledAt.toIso8601String(),
      'amount': instance.amount,
      'status': _$JobStatusEnumMap[instance.status]!,
      'customerPhone': instance.customerPhone,
      'serviceDescription': instance.serviceDescription,
      'instructions': instance.instructions,
      'currency': instance.currency,
    };

const _$JobStatusEnumMap = {
  JobStatus.pending: 'pending',
  JobStatus.accepted: 'accepted',
  JobStatus.inProgress: 'inProgress',
  JobStatus.completed: 'completed',
  JobStatus.cancelled: 'cancelled',
};
