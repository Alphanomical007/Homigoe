import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../home/domain/models/provider_job.dart';
import 'earnings_detail_screen.dart';

class EarningsPage extends ConsumerWidget {
  const EarningsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerId = ref.watch(currentProviderIdProvider);
    final jobService = JobFirestoreService();

    if (providerId.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<List<ProviderJob>>(
      stream: jobService.getCompletedJobs(providerId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }

        final jobs = snapshot.data ?? [];
        final totalRevenue = jobs.fold<double>(
          0,
          (sum, job) => sum + job.price,
        );

        return EarningsDetailScreen(
          jobs: jobs,
          totalRevenue: totalRevenue,
        );
      },
    );
  }
}
