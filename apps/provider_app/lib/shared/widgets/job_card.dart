import 'package:flutter/material.dart';
import '../../features/home/domain/models/provider_job.dart';

/// A reusable job card widget that displays job information using Material 3 design.
/// 
/// This widget uses the app's global [CardTheme] for consistent styling across the app.
/// It displays:
/// - Service title with icon
/// - Date and time
/// - Customer/Partner name
/// - Job status with color-coded tag
/// 
/// Usage:
/// ```dart
/// JobCard(
///   job: providerJob,
///   onTap: () => Navigator.push(...),
/// )
/// ```
class JobCard extends StatelessWidget {
  /// The job to display
  final ProviderJob job;
  
  /// Optional callback when the card is tapped
  final VoidCallback? onTap;
  
  /// Whether to show the customer name (default: true)
  final bool showCustomerName;
  
  /// Custom elevation override (uses cardTheme if null)
  final double? elevation;

  const JobCard({
    super.key,
    required this.job,
    this.onTap,
    this.showCustomerName = true,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardTheme = theme.cardTheme;
    
    return Card(
      elevation: elevation ?? cardTheme.elevation,
      child: InkWell(
        onTap: onTap,
        borderRadius: cardTheme.shape is RoundedRectangleBorder
            ? (cardTheme.shape as RoundedRectangleBorder).borderRadius as BorderRadius?
            : BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 12),
              _buildJobInfo(context),
              const SizedBox(height: 12),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the header section with service icon, title, and status tag
  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        // Service Icon
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.12),
                theme.colorScheme.primary.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            job.serviceIconData,
            color: theme.colorScheme.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        
        // Service Title
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.serviceName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                job.serviceDescription,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        
        // Status Tag
        JobStatusTag(
          status: job.status,
          statusText: job.statusText,
          statusColor: job.statusColor,
        ),
      ],
    );
  }

  /// Builds the job information section with date, time, and price
  Widget _buildJobInfo(BuildContext context) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        // Date
        Expanded(
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  job.formattedDate,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        
        // Time
        Expanded(
          child: Row(
            children: [
              Icon(
                Icons.access_time_outlined,
                size: 16,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  job.timeSlot,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the footer section with customer name and price
  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Customer Name
        if (showCustomerName)
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 16,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    job.customerName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        
        // Price
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            job.formattedPrice,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// A reusable status tag widget that displays job status with color-coded background.
/// 
/// The tag automatically adjusts its colors based on the job status:
/// - Pending: Orange
/// - Confirmed: Green
/// - In Progress: Blue
/// - Completed: Purple
/// - Cancelled: Red
/// 
/// Usage:
/// ```dart
/// JobStatusTag(
///   status: JobStatus.confirmed,
///   statusText: 'CONFIRMED',
///   statusColor: Colors.green,
/// )
/// ```
class JobStatusTag extends StatelessWidget {
  /// The job status
  final JobStatus status;
  
  /// The status text to display
  final String statusText;
  
  /// The color for the status
  final Color statusColor;
  
  /// Optional custom padding
  final EdgeInsets? padding;

  const JobStatusTag({
    super.key,
    required this.status,
    required this.statusText,
    required this.statusColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        statusText,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: statusColor,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
