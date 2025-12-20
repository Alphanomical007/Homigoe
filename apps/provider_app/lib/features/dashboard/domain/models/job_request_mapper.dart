import 'package:provider_app/features/jobs/domain/models/provider_job.dart' as provider_model;
import 'package:provider_app/features/dashboard/domain/models/job_request.dart';

extension JobRequestMapper on JobRequest {
  provider_model.ProviderJob toProviderJob() {
    return provider_model.ProviderJob(
      id: id,
      providerId: '', // Default as request doesn't imply provider assignment yet usually
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone ?? '',
      serviceId: serviceId ?? '',
      serviceName: serviceName,
      serviceDescription: serviceDescription ?? '',
      scheduledDate: scheduledAt,
      timeSlot: '', // TimeSlot might need parsing or formatting from scheduledAt
      address: address,
      price: amount,
      status: _mapStatus(status),
      instructions: instructions,
      location: {
        'latitude': latitude,
        'longitude': longitude,
      },
      requiresRating: false,
    );
  }

  provider_model.JobStatus _mapStatus(JobStatus status) {
    switch (status) {
      case JobStatus.pending:
        return provider_model.JobStatus.pending;
      case JobStatus.accepted:
      case JobStatus.confirmed:
        return provider_model.JobStatus.confirmed;
      case JobStatus.inProgress:
        return provider_model.JobStatus.inProgress;
      case JobStatus.completed:
        return provider_model.JobStatus.completed;
      case JobStatus.cancelled:
        return provider_model.JobStatus.cancelled;
    }
  }
}
