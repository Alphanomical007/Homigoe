import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/jobs/presentation/providers/job_providers.dart';
import '../../features/jobs/presentation/pages/active_job_details_screen.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../features/jobs/domain/models/provider_job.dart';

class ProviderActivityPill extends ConsumerWidget {
  const ProviderActivityPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch upcoming jobs to find active ones
    final upcomingAsync = ref.watch(upcomingJobsProvider);

    return upcomingAsync.when(
      data: (jobs) {
        // Filter for jobs that are effectively "active" (In Progress or En Route types)
        // For now, let's show the first upcoming job if any exist, or specifically filtered ones.
        // Assuming 'upcoming' jobs includes Accepted/InProgress.
        if (jobs.isEmpty) return const SizedBox.shrink();

        // Let's pick the first one as the "active" one to show in the pill
        final ProviderJob activeJob = jobs.first;

        return Positioned(
          left: 16,
          right: 16,
          bottom: 80 + MediaQuery.of(context).padding.bottom + 16,
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ActiveJobDetailsScreen(job: activeJob),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: DesignTokens.surface.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Job Icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: DesignTokens.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(activeJob.serviceIconData, 
                            color: DesignTokens.primary, size: 24),
                      ),
                      const SizedBox(width: 12),

                      // Text Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              activeJob.customerName,
                              style: DesignTokens.labelMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: DesignTokens.textHigh,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              activeJob.statusText,
                              style: DesignTokens.bodySmall.copyWith(
                                color: activeJob.statusColor,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // VIEW Button
                      Container(
                        decoration: BoxDecoration(
                          color: DesignTokens.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Text(
                          'VIEW',
                          style: DesignTokens.labelSmall.copyWith(
                            color: DesignTokens.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
