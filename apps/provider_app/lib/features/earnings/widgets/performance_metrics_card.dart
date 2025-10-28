import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';

/// Performance metrics card showing key performance indicators
/// 
/// Displays completion rate, average rating, earnings per job, and other metrics
class PerformanceMetricsCard extends StatelessWidget {
  final Map<String, dynamic> metrics;

  const PerformanceMetricsCard({
    super.key,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.analytics,
                  color: AppColors.success,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Performance Metrics',
                      style: AppTextStyles.h6.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Your service performance overview',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Metrics Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _MetricTile(
                icon: Icons.check_circle,
                label: 'Completion Rate',
                value: '${(metrics['completionRate'] ?? 0.0).toStringAsFixed(1)}%',
                color: AppColors.success,
                backgroundColor: AppColors.success.withValues(alpha: 0.1),
              ),
              _MetricTile(
                icon: Icons.star,
                label: 'Avg Rating',
                value: '${(metrics['averageRating'] ?? 0.0).toStringAsFixed(1)} ⭐',
                color: AppColors.accent,
                backgroundColor: AppColors.accent.withValues(alpha: 0.1),
              ),
              _MetricTile(
                icon: Icons.attach_money,
                label: 'Per Job Avg',
                value: '₹${(metrics['earningsPerJob'] ?? 0.0).toStringAsFixed(0)}',
                color: AppColors.primary,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              ),
              _MetricTile(
                icon: Icons.reviews,
                label: 'Total Reviews',
                value: '${metrics['totalReviews'] ?? 0}',
                color: AppColors.info,
                backgroundColor: AppColors.info.withValues(alpha: 0.1),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Summary Stats
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.greyLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _StatItem(
                    label: 'Total Jobs',
                    value: '${metrics['totalJobs'] ?? 0}',
                    icon: Icons.work,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: AppColors.border,
                ),
                Expanded(
                  child: _StatItem(
                    label: 'Completed',
                    value: '${metrics['completedJobs'] ?? 0}',
                    icon: Icons.done_all,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: AppColors.border,
                ),
                Expanded(
                  child: _StatItem(
                    label: 'Cancelled',
                    value: '${metrics['cancelledJobs'] ?? 0}',
                    icon: Icons.cancel,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual metric tile widget
class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color backgroundColor;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: 16,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.h6.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Stat item widget for the summary row
class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppColors.textSecondary,
          size: 16,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
