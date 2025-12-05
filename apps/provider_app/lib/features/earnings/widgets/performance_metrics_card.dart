import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Performance metrics card showing key performance indicators
class PerformanceMetricsCard extends StatelessWidget {
  final Map<String, dynamic> metrics;

  const PerformanceMetricsCard({
    super.key,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    // Extract metrics with safe defaults
    final double completionRate = (metrics['completionRate'] as num?)?.toDouble() ?? 0.0;
    final double averageRating = (metrics['rating'] as num?)?.toDouble() ?? 0.0;
    final String responseTime = metrics['responseTime'] as String? ?? 'N/A';
    final int totalJobs = (metrics['totalJobs'] as num?)?.toInt() ?? 0;

    return Container(
      padding: EdgeInsets.all(DesignTokens.spacing16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(
          color: DesignTokens.borderSubtle,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance Metrics',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: DesignTokens.spacing16),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  label: 'Completion Rate',
                  value: '${(completionRate * 100).toInt()}%',
                  icon: Icons.check_circle_outline,
                  color: DesignTokens.success,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  label: 'Avg Rating',
                  value: averageRating.toStringAsFixed(1),
                  icon: Icons.star_border,
                  color: DesignTokens.warning,
                ),
              ),
            ],
          ),
          SizedBox(height: DesignTokens.spacing16),
          Divider(color: DesignTokens.borderSubtle),
          SizedBox(height: DesignTokens.spacing16),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  label: 'Response Time',
                  value: responseTime,
                  icon: Icons.timer_outlined,
                  color: DesignTokens.primary,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  label: 'Total Jobs',
                  value: totalJobs.toString(),
                  icon: Icons.work_outline,
                  color: DesignTokens.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: color,
            ),
            SizedBox(width: DesignTokens.spacing8),
            Expanded(
              child: Text(
                label,
                style: DesignTokens.labelSmall.copyWith(
                  color: DesignTokens.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: DesignTokens.spacing8),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            value,
            style: DesignTokens.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: DesignTokens.textHigh,
            ),
          ),
        ),
      ],
    );
  }
}
