import 'package:flutter/material.dart';
import '../../../home/domain/models/provider_job.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Upcoming jobs card showing provider's scheduled appointments
class UpcomingJobsCard extends StatelessWidget {
  final List<ProviderJob> upcomingJobs;
  final VoidCallback? onViewAll;
  final Function(ProviderJob)? onJobTap;

  const UpcomingJobsCard({
    super.key,
    required this.upcomingJobs,
    this.onViewAll,
    this.onJobTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              DesignTokens.primary.withValues(alpha: 0.05),
              DesignTokens.primary.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      color: DesignTokens.primaryDark,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Upcoming Jobs',
                      style: DesignTokens.titleLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: DesignTokens.textHigh,
                      ),
                    ),
                  ],
                ),
                if (upcomingJobs.length > 3 && onViewAll != null)
                  TextButton(
                    onPressed: onViewAll,
                    child: Text(
                      'View All',
                      style: DesignTokens.labelMedium.copyWith(
                        color: DesignTokens.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Jobs list or empty state
            if (upcomingJobs.isEmpty)
              _buildEmptyState()
            else
              Column(
                children: [
                  // Show up to 3 upcoming jobs
                  ...upcomingJobs
                      .where((job) => 
                          job.status == JobStatus.pending || 
                          job.status == JobStatus.confirmed)
                      .take(3)
                      .map((job) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildJobItem(job, context),
                          )),
                  
                  // Summary footer
                  if (upcomingJobs.length > 3)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: DesignTokens.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.more_horiz,
                            color: DesignTokens.primaryDark,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '+${upcomingJobs.length - 3} more jobs',
                            style: DesignTokens.labelMedium.copyWith(
                              color: DesignTokens.primaryDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.event_available,
            size: 48,
            color: DesignTokens.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No Upcoming Jobs',
            style: DesignTokens.titleLarge.copyWith(
              color: DesignTokens.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your scheduled appointments will appear here',
            style: DesignTokens.bodySmall.copyWith(
              color: DesignTokens.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildJobItem(ProviderJob job, BuildContext context) {
    return InkWell(
      onTap: onJobTap != null ? () => onJobTap!(job) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Job header
            Row(
              children: [
                // Service icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: DesignTokens.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    job.serviceIconData,
                    size: 20,
                    color: DesignTokens.primaryDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.serviceName,
                        style: DesignTokens.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: DesignTokens.textHigh,
                        ),
                      ),
                      Text(
                        job.customerName,
                        style: DesignTokens.bodySmall.copyWith(
                          color: DesignTokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                // Price
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: DesignTokens.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    job.formattedPrice,
                    style: DesignTokens.labelSmall.copyWith(
                      color: DesignTokens.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Job details
            Row(
              children: [
                // Date and time
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: DesignTokens.textMuted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${job.formattedDate} • ${job.timeSlot}',
                    style: DesignTokens.bodySmall.copyWith(
                      color: DesignTokens.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(job.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    job.statusText,
                    style: DesignTokens.labelSmall.copyWith(
                      color: _getStatusColor(job.status),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            
            if (job.address.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: DesignTokens.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      job.address,
                      style: DesignTokens.bodySmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(JobStatus status) {
    switch (status) {
      case JobStatus.pending:
        return DesignTokens.warning;
      case JobStatus.confirmed:
        return DesignTokens.success;
      case JobStatus.inProgress:
        return DesignTokens.primary;
      case JobStatus.completed:
        return DesignTokens.success;
      case JobStatus.cancelled:
        return DesignTokens.error;
    }
  }
}

/// Compact version for smaller spaces
class CompactUpcomingJobsCard extends StatelessWidget {
  final List<ProviderJob> upcomingJobs;
  final VoidCallback? onTap;

  const CompactUpcomingJobsCard({
    super.key,
    required this.upcomingJobs,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final nextJob = upcomingJobs.isNotEmpty ? upcomingJobs.first : null;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.schedule,
                color: DesignTokens.primaryDark,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next Job',
                      style: DesignTokens.labelMedium.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                    Text(
                      nextJob?.serviceName ?? 'No upcoming jobs',
                      style: DesignTokens.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: DesignTokens.textHigh,
                      ),
                    ),
                    if (nextJob != null)
                      Text(
                        '${nextJob.formattedDate} • ${nextJob.timeSlot}',
                        style: DesignTokens.bodySmall.copyWith(
                          color: DesignTokens.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (nextJob != null)
                    Text(
                      nextJob.formattedPrice,
                      style: DesignTokens.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: DesignTokens.success,
                      ),
                    ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: DesignTokens.textMuted,
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
