import 'package:flutter/material.dart';
import '../../../home/domain/models/provider_job.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/primary_button.dart';

/// Job card widget for displaying job information in the My Jobs screen
class JobCard extends StatelessWidget {
  final ProviderJob job;
  final bool isUpcoming;
  final VoidCallback? onStartNavigation;
  final VoidCallback? onChatWithCustomer;
  final VoidCallback? onViewDetails;
  final VoidCallback? onViewReceipt;
  final VoidCallback? onContactCustomer;
  final Function(JobStatus)? onUpdateStatus;
  final VoidCallback? onCallCustomer;

  const JobCard({
    super.key,
    required this.job,
    required this.isUpcoming,
    this.onStartNavigation,
    this.onChatWithCustomer,
    this.onViewDetails,
    this.onViewReceipt,
    this.onContactCustomer,
    this.onUpdateStatus,
    this.onCallCustomer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.06),
            offset: const Offset(0, 3),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildJobDetails(),
          _buildCustomerInfo(),
          if (job.instructions?.isNotEmpty == true) _buildInstructions(),
          _buildActions(),
        ],
      ),
    );
  }

  /// Build job card header with status and price
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: job.statusColor.withValues(alpha: 0.08),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
        border: Border(
          bottom: BorderSide(
            color: job.statusColor.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Service icon with enhanced styling
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: job.statusColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  job.serviceIconData,
                  color: job.statusColor,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              // Service name and status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.serviceName,
                      style: AppTextStyles.h6.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: job.statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        job.statusText,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: job.statusColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Price with better styling
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
                child: Text(
                  job.formattedPrice,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (job.status == JobStatus.completed && job.requiresRating) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.star_rate_rounded, size: 18, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Awaiting customer rating',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Build job details section
  Widget _buildJobDetails() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service description
          Text(
            job.serviceDescription,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          
          const SizedBox(height: 14),
          
          // Date, time, and location with icons
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: job.formattedDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.access_time_outlined,
                  label: 'Time',
                  value: job.timeSlot,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          _buildDetailItem(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: job.address,
            isAddress: true,
          ),
        ],
      ),
    );
  }

  /// Build customer information section
  Widget _buildCustomerInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Customer avatar with enhanced styling
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 8,
                )
              ],
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              backgroundImage: job.customerPhoto != null 
                  ? NetworkImage(job.customerPhoto!)
                  : null,
              child: job.customerPhoto == null
                  ? Icon(
                      Icons.person,
                      color: AppColors.primary,
                      size: 22,
                    )
                  : null,
            ),
          ),
          
          const SizedBox(width: 14),
          
          // Customer details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.customerName,
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  job.customerPhone,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // Call button
          IconButton(
            onPressed: onCallCustomer,
            icon: const Icon(Icons.call_outlined),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              foregroundColor: AppColors.primary,
              minimumSize: const Size(40, 40),
            ),
            tooltip: 'Call Customer',
          ),
        ],
      ),
    );
  }

  /// Build instructions section
  Widget _buildInstructions() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.warning.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              color: AppColors.warning,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Instructions',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    job.instructions!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build action buttons section
  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: isUpcoming ? _buildUpcomingActions() : _buildCompletedActions(),
    );
  }

  /// Build action buttons for upcoming jobs
  Widget _buildUpcomingActions() {
    return Column(
      children: [
        // Primary action based on job status
        if (job.status == JobStatus.inProgress || 
            (job.status == JobStatus.confirmed && job.isToday)) ...[
          // Show "Mark as Complete" button for active jobs
          PrimaryButton(
            title: 'Mark Job as Complete',
            onPressed: onViewDetails, // This will navigate to details screen where completion happens
            height: 44,
          ),
        ] else ...[
          // Show "Start Navigation" for future jobs
          PrimaryButton(
            title: 'Start Navigation',
            onPressed: onStartNavigation,
            height: 44,
          ),
        ],
        
        const SizedBox(height: 8),
        
        // Secondary actions
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onChatWithCustomer,
                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                label: const Text('Chat'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: BorderSide(
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onViewDetails,
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('Details'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: BorderSide(
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ],
        ),
        
        // Status update options for confirmed jobs (quick actions)
        if (job.status == JobStatus.confirmed && !job.isToday) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => onUpdateStatus?.call(JobStatus.inProgress),
                  icon: const Icon(Icons.play_arrow, size: 16),
                  label: const Text('Start Job'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Build action buttons for completed jobs
  Widget _buildCompletedActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onViewReceipt,
            icon: const Icon(Icons.receipt_outlined, size: 16),
            label: const Text('Receipt'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              side: BorderSide(
                color: AppColors.border.withValues(alpha: 0.5),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onViewDetails,
            icon: const Icon(Icons.visibility_outlined, size: 16),
            label: const Text('Details'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              side: BorderSide(
                color: AppColors.border.withValues(alpha: 0.5),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onContactCustomer,
            icon: const Icon(Icons.contact_support_outlined, size: 16),
            label: const Text('Contact'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              side: BorderSide(
                color: AppColors.border.withValues(alpha: 0.5),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ],
    );
  }

  /// Build detail item widget
  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    bool isAddress = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          maxLines: isAddress ? 2 : 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }


}
