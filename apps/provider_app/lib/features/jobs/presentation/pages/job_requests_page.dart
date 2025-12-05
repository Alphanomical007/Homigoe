import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../home/domain/models/provider_job.dart';
import '../../data/services/job_firestore_service.dart';
import '../../../authentication/domain/providers/auth_providers.dart';

part 'job_requests_page.g.dart';

@riverpod
Stream<List<ProviderJob>> jobRequestsStream(JobRequestsStreamRef ref) {
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty) return const Stream.empty();
  return JobFirestoreService().watchJobRequests(providerId);
}

class JobRequestsPage extends ConsumerWidget {
  static const routeName = '/job-requests';

  const JobRequestsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(jobRequestsStreamProvider);
    final providerId = ref.watch(currentProviderIdProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: Text(
          'Job Requests',
          style: DesignTokens.headlineSmall.copyWith(fontWeight: FontWeight.w600),
        ),
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        elevation: 0,
      ),
      body: requestsAsync.when(
        data: (requests) {
          if (requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.assignment_turned_in_outlined, size: 64, color: DesignTokens.textDisabled),
                   const SizedBox(height: 16),
                   Text(
                     'No new job requests',
                     style: DesignTokens.headlineSmall.copyWith(color: DesignTokens.textMedium),
                   ),
                   const SizedBox(height: 8),
                   Text(
                     'New jobs assigned to you will appear here.',
                     style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMuted),
                   ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final job = requests[index];
              return _JobRequestCard(
                job: job,
                onAccept: () async {
                  try {
                    await JobFirestoreService().acceptJob(jobId: job.id, providerId: providerId);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Job accepted successfully!')),
                      );
                    }
                  } catch (e) {
                     if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to accept job: $e')),
                      );
                    }
                  }
                },
                onDecline: () async {
                   try {
                    await JobFirestoreService().declineJob(jobId: job.id, providerId: providerId);
                     if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Job declined.')),
                      );
                    }
                  } catch (e) {
                     if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to decline job: $e')),
                      );
                    }
                  }
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _JobRequestCard extends StatelessWidget {
  final ProviderJob job;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _JobRequestCard({
    required this.job,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.work_outline, color: DesignTokens.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.serviceName,
                      style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${job.customerName} • ${job.scheduledDate != null ? job.scheduledDate.toString().split(' ')[0] : 'No Date'}', // Simple date format
                      style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: DesignTokens.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  job.formattedPrice,
                  style: DesignTokens.labelMedium.copyWith(
                    color: DesignTokens.secondary,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(),
          ),
           Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: DesignTokens.textMuted),
               const SizedBox(width: 8),
              Expanded(
                child: Text(
                  job.address,
                  style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMedium),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.error,
                    side: BorderSide(color: DesignTokens.error),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DesignTokens.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
