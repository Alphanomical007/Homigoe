import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider_app/features/home/domain/models/provider_job.dart';
import 'package:provider_app/features/jobs/data/services/job_firestore_service.dart';
import 'package:provider_app/features/jobs/data/services/job_service.dart';

class _MockJobFirestoreService extends Mock implements JobFirestoreService {}

void main() {
  late _MockJobFirestoreService mockFirestoreService;
  late JobService jobService;
  final DateTime now = DateTime.now();

  setUpAll(() {
    registerFallbackValue(JobStatus.pending);
  });

  setUp(() {
    mockFirestoreService = _MockJobFirestoreService();
  });

  ProviderJob buildJob({JobStatus status = JobStatus.pending}) {
    return ProviderJob(
      id: 'job-test-1',
      customerId: 'customer-123',
      customerName: 'Test Customer',
      customerPhone: '+91 99999 99999',
      serviceName: 'AC Service',
      serviceDescription: 'Routine maintenance',
      serviceIcon: 'ac',
      scheduledDate: now.add(const Duration(days: 1)),
      timeSlot: '10:00 AM - 11:00 AM',
      address: '123 Test Street, Bengaluru',
      price: 599,
      status: status,
      createdAt: now.subtract(const Duration(days: 1)),
    );
  }

  group('JobService status transitions', () {
    test('completeJob promotes job to completed and flags rating requirement', () async {
  final job = buildJob(status: JobStatus.inProgress);
      when(() => mockFirestoreService.updateJobStatus(any(), any())).thenAnswer((_) async {});

      jobService = JobService(
        firestoreService: mockFirestoreService,
        seedJobs: [job],
      );

      await jobService.completeJob(job.id);

      verify(() => mockFirestoreService.updateJobStatus(job.id, JobStatus.completed)).called(1);

      final updatedJob = await jobService.getJobById(job.id);
      expect(updatedJob, isNotNull);
      expect(updatedJob!.status, JobStatus.completed);
      expect(updatedJob.requiresRating, isTrue);
      expect(updatedJob.completedAt, isNotNull);
    });

    test('startJob moves job into inProgress without toggling rating', () async {
  final job = buildJob(status: JobStatus.confirmed);
      when(() => mockFirestoreService.updateJobStatus(any(), any())).thenAnswer((_) async {});

      jobService = JobService(
        firestoreService: mockFirestoreService,
        seedJobs: [job],
      );

      await jobService.startJob(job.id);

      verify(() => mockFirestoreService.updateJobStatus(job.id, JobStatus.inProgress)).called(1);

      final updatedJob = await jobService.getJobById(job.id);
      expect(updatedJob, isNotNull);
      expect(updatedJob!.status, JobStatus.inProgress);
      expect(updatedJob.requiresRating, isFalse);
      expect(updatedJob.completedAt, isNull);
    });
  });
}
