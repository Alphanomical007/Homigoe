import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../dashboard/domain/models/job_request.dart';
import '../../../../shared/utils/format_utils.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/buttons/secondary_button.dart';

class JobOfferAlert extends StatelessWidget {
  final JobRequest offer;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const JobOfferAlert({
    super.key,
    required this.offer,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    // Only show if status is pending
    if (offer.status != JobStatus.pending) return const SizedBox.shrink();

    // Map JobOffer to a temporary Job object for display if needed, 
    // or just display raw data.
    // For now, we just show a simple alert card.

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Theme.of(context).colorScheme.primary, width: 1.5),
      ),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.work_outline, // Default icon or pass mapped one
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'New Job Offer!',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        'Expires soon',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Job Details
            _buildDetailRow(
              context,
              icon: Icons.work_outline,
              label: 'Service',
              value: offer.serviceName,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              icon: Icons.location_on_outlined,
              label: 'Location',
              value: offer.address,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              icon: Icons.calendar_today_outlined,
              label: 'Time',
              value: '${DateFormat('MMM d').format(offer.scheduledAt)} • ${DateFormat('h:mm a').format(offer.scheduledAt)}',
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              icon: Icons.attach_money,
              label: 'Earnings',
              value: FormatUtils.formatCurrency(offer.amount),
              isHighlight: true,
            ),

            const SizedBox(height: 32),

            // Actions
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Decline',
                    onPressed: onReject,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: 'Accept',
                    onPressed: onAccept,
                  ),
                ),
              ],
            ),
          ],
        ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isHighlight = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          isHighlight ? FontWeight.bold : FontWeight.normal,
                      color: isHighlight
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
