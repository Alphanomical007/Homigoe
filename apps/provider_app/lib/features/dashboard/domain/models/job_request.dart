import 'package:freezed_annotation/freezed_annotation.dart';

part 'job_request.freezed.dart';
part 'job_request.g.dart';

/// Represents a job request with all its details
@freezed
class JobRequest with _$JobRequest {
  const factory JobRequest({
    required String id,
    required String serviceName,
    required String customerName,
    required String address,
    required DateTime scheduledAt,
    required double amount,
    required JobStatus status,
    String? customerPhone,
    String? serviceDescription,
    String? instructions,
    @Default('INR') String currency,
    List<Map<String, dynamic>>? adminLog,
    List<Map<String, dynamic>>? statusHistory,
  }) = _JobRequest;

  factory JobRequest.fromJson(Map<String, dynamic> json) =>
      _$JobRequestFromJson(json);
}

/// Status of a job request
enum JobStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('accepted')
  accepted,
  @JsonValue('inProgress')
  inProgress,
  @JsonValue('completed')
  completed,
  @JsonValue('cancelled')
  cancelled,
}
