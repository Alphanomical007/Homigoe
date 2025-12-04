import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/cards/modern_card.dart' as modern;
import '../../domain/models/job_request.dart';

/// Interactive card displaying a job in the queue
class JobQueueCard extends StatelessWidget {
  const JobQueueCard({
    super.key,
    required this.job,
    required this.onTap,
  });

  final JobRequest job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusColor = _getStatusColor();
    final cardBackground = Color.lerp(
      statusColor,
      colorScheme.surface,
      0.92,
    )!;
    final statusTint = Color.lerp(
      statusColor,
      colorScheme.surface,
      0.7,
    )!;

    return modern.ModernCard(
      onTap: onTap,
      margin: EdgeInsets.zero,
      padding: EdgeInsets.all(DesignTokens.spacing16),
      color: cardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: statusTint,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                child: Icon(
                  _getServiceIcon(),
                  color: statusColor,
                  size: 24,
                ),
              ),
              SizedBox(width: DesignTokens.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.serviceName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: DesignTokens.spacing4),
                    Text(
                      job.customerName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: DesignTokens.spacing12,
                  vertical: DesignTokens.spacing8 * 0.75,
                ),
                decoration: BoxDecoration(
                  color: statusTint,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                child: Text(
                  _getStatusText(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: DesignTokens.spacing12),
          Wrap(
            spacing: DesignTokens.spacing16,
            runSpacing: DesignTokens.spacing8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetaItem(
                icon: Icons.access_time,
                label: DateFormat('MMM dd, hh:mm a').format(job.scheduledAt),
              ),
              _MetaItem(
                icon: Icons.location_on,
                label: job.address,
                maxLines: 1,
              ),
            ],
          ),
          SizedBox(height: DesignTokens.spacing12),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: DesignTokens.spacing12,
              vertical: DesignTokens.spacing8,
            ),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.currency_rupee,
                  size: 16,
                  color: colorScheme.primary,
                ),
                SizedBox(width: DesignTokens.spacing4),
                Text(
                  job.amount.toStringAsFixed(0),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getServiceIcon() {
    switch (job.status) {
      case JobStatus.pending:
        return Icons.schedule;
      case JobStatus.accepted:
        return Icons.handshake;
      case JobStatus.inProgress:
        return Icons.work_history;
      case JobStatus.completed:
        return Icons.verified;
      default:
        return Icons.home_repair_service;
    }
  }

  Color _getStatusColor() {
    switch (job.status) {
      case JobStatus.pending:
        return DesignTokens.warning;
      case JobStatus.accepted:
        return DesignTokens.primary;
      case JobStatus.inProgress:
        return DesignTokens.info;
      case JobStatus.completed:
        return DesignTokens.success;
      default:
        return DesignTokens.textMuted;
    }
  }

  String _getStatusText() {
    switch (job.status) {
      case JobStatus.pending:
        return 'Pending';
      case JobStatus.accepted:
        return 'Accepted';
      case JobStatus.inProgress:
        return 'In Progress';
      case JobStatus.completed:
        return 'Completed';
      default:
        return 'Unknown';
    }
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
    this.maxLines,
  });

  final IconData icon;
  final String label;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 16,
            color: DesignTokens.textDisabled,
          ),
          SizedBox(width: DesignTokens.spacing4),
          Expanded(
            child: Text(
              label,
              maxLines: maxLines ?? 2,
              overflow: TextOverflow.ellipsis,
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
