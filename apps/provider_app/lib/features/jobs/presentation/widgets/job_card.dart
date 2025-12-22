import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/models/provider_job.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';

/// One unified Job Card for all states: Requests, Upcoming, Active, History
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
  
  // Request Actions
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  // General Callback (if whole card is tappable)
  final VoidCallback? onTap;

  const JobCard({
    super.key,
    required this.job,
    this.isUpcoming = false,
    this.onStartNavigation,
    this.onChatWithCustomer,
    this.onViewDetails,
    this.onViewReceipt,
    this.onContactCustomer,
    this.onUpdateStatus,
    this.onCallCustomer,
    this.onAccept,
    this.onDecline,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _StatusPalette.from(job.statusColor);
    final bool isRequest = job.status == JobStatus.pending && onAccept != null;

    final cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(palette, isRequest),
        _buildJobDetails(),
        _buildCustomerInfo(),
        if (job.instructions?.isNotEmpty == true) _buildInstructions(),
        if (_hasActions) _buildActions(isRequest),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        boxShadow: DesignTokens.cardShadow,
      ),
      child: onTap != null 
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
              child: cardContent,
            )
          : cardContent,
    );
  }
  
  bool get _hasActions => 
      onAccept != null || 
      onDecline != null || 
      onStartNavigation != null || 
      onViewDetails != null || 
      onChatWithCustomer != null ||
      onContactCustomer != null ||
      onViewReceipt != null;

  Widget _buildHeader(_StatusPalette palette, bool isRequest) {
    return Container(
      padding: EdgeInsets.all(DesignTokens.spacing16),
      decoration: BoxDecoration(
        color: palette.headerBackground.withValues(alpha: 0.6), // Glass-like feel
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(DesignTokens.radiusLg),
          topRight: Radius.circular(DesignTokens.radiusLg),
        ),
        // Removed bottom border for cleaner look
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(DesignTokens.spacing12),
                decoration: BoxDecoration(
                  color: palette.iconBackground,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                child: Icon(
                  job.serviceIconData,
                  color: palette.iconColor,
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
                      style: DesignTokens.titleMedium.copyWith(
                        color: DesignTokens.textHigh,
                      ),
                    ),
                    SizedBox(height: DesignTokens.spacing4),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: DesignTokens.spacing12,
                        vertical: DesignTokens.spacing4,
                      ),
                      decoration: BoxDecoration(
                        color: palette.statusBadgeBackground,
                        borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                      ),
                      child: Text(
                        isRequest ? 'New Request' : job.statusText,
                        style: DesignTokens.caption.copyWith(
                          color: palette.statusTextColor,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: DesignTokens.spacing12),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: DesignTokens.spacing12,
                  vertical: DesignTokens.spacing8,
                ),
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                  border: Border.all(
                    color: DesignTokens.primary.withValues(alpha: 0.24),
                  ),
                ),
                child: Text(
                  job.formattedPrice,
                  style: DesignTokens.label.copyWith(
                    color: DesignTokens.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          if (job.status == JobStatus.completed && job.requiresRating) ...[
            SizedBox(height: DesignTokens.spacing12),
            Container(
              padding: EdgeInsets.all(DesignTokens.spacing12),
              decoration: BoxDecoration(
                color: DesignTokens.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                border: Border.all(
                  color: DesignTokens.warning.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.star_rate_rounded, size: 18, color: DesignTokens.warning),
                  SizedBox(width: DesignTokens.spacing8),
                  Expanded(
                    child: Text(
                      'Awaiting customer rating',
                      style: DesignTokens.bodyMedium.copyWith(
                        color: DesignTokens.warning,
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

  Widget _buildJobDetails() {
    return Padding(
      padding: EdgeInsets.all(DesignTokens.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            job.serviceDescription,
            style: DesignTokens.body.copyWith(
              color: DesignTokens.textMedium,
              height: 1.45,
            ),
          ),
          SizedBox(height: DesignTokens.spacing16),
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: job.formattedDate,
                ),
              ),
              SizedBox(width: DesignTokens.spacing12),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.access_time_outlined,
                  label: 'Time',
                  value: job.timeSlot,
                ),
              ),
            ],
          ),
          SizedBox(height: DesignTokens.spacing12),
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

  Widget _buildCustomerInfo() {
    final photoUrl = (job.customerPhoto ?? '').trim();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: DesignTokens.spacing16),
      child: Container(
        padding: EdgeInsets.all(DesignTokens.spacing12),
        decoration: BoxDecoration(
          color: DesignTokens.surfaceMuted,
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          border: Border.all(
            color: DesignTokens.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: DesignTokens.primary.withValues(alpha: 0.15),
                  width: 2,
                ),
              ),
              child: photoUrl.isNotEmpty
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: photoUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Icon(
                          Icons.person,
                          color: DesignTokens.primary,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.person,
                      color: DesignTokens.primary,
                    ),
            ),
            SizedBox(width: DesignTokens.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.customerName,
                    style: DesignTokens.label.copyWith(
                      color: DesignTokens.textHigh,
                    ),
                  ),
                  SizedBox(height: DesignTokens.spacing4),
                  Text(
                    job.customerPhone,
                    style: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.textMedium,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (onCallCustomer != null)
              IconButton(
                onPressed: onCallCustomer,
                icon: const Icon(Icons.call_outlined),
                style: IconButton.styleFrom(
                  backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
                  foregroundColor: DesignTokens.primaryDark,
                  minimumSize: const Size(40, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  ),
                ),
                tooltip: 'Call Customer',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Padding(
      padding: EdgeInsets.all(DesignTokens.spacing16),
      child: Container(
        padding: EdgeInsets.all(DesignTokens.spacing12),
        decoration: BoxDecoration(
          color: DesignTokens.warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          border: Border.all(
            color: DesignTokens.warning.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              color: DesignTokens.warning,
              size: 20,
            ),
            SizedBox(width: DesignTokens.spacing8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Instructions',
                    style: DesignTokens.label.copyWith(
                      color: DesignTokens.warning,
                    ),
                  ),
                  SizedBox(height: DesignTokens.spacing4),
                  Text(
                    job.instructions!,
                    style: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.textMedium,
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

  Widget _buildActions(bool isRequest) {
    return Container(
      padding: EdgeInsets.all(DesignTokens.spacing16),
      decoration: BoxDecoration(
        color: DesignTokens.background,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(DesignTokens.radiusLg),
          bottomRight: Radius.circular(DesignTokens.radiusLg),
        ),
      ),
      child: isRequest 
          ? _buildRequestActions()
          : (isUpcoming ? _buildUpcomingActions() : _buildCompletedActions()),
    );
  }

  Widget _buildRequestActions() {
    return Row(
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
          child: PrimaryButton(
            onPressed: onAccept,
            label: 'Accept',
            height: 44, // Match typical button height
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (job.status == JobStatus.inProgress ||
            (job.status == JobStatus.confirmed && job.isToday))
          PrimaryButton(
            label: 'Mark Job as Complete',
            onPressed: onViewDetails,
            icon: Icons.done_all,
            height: DesignTokens.buttonHeightMd,
          )
        else
          PrimaryButton(
            label: 'Start Navigation',
            onPressed: onStartNavigation,
            icon: Icons.navigation_outlined,
            height: DesignTokens.buttonHeightMd,
          ),
        SizedBox(height: DesignTokens.spacing12),
        Row(
          children: [
            if (onCallCustomer != null)
              Expanded(
                child: _buildOutlinedAction(
                  icon: Icons.call_outlined,
                  label: 'Call',
                  onPressed: onCallCustomer,
                ),
              ),
            if (onCallCustomer != null) SizedBox(width: DesignTokens.spacing12),
            Expanded(
              child: _buildOutlinedAction(
                icon: Icons.chat_bubble_outline,
                label: 'Chat',
                onPressed: onChatWithCustomer,
              ),
            ),
            SizedBox(width: DesignTokens.spacing12),
            Expanded(
              child: _buildOutlinedAction(
                icon: Icons.visibility_outlined,
                label: 'Details',
                onPressed: onViewDetails,
              ),
            ),
          ],
        ),
         if (job.status == JobStatus.confirmed && !job.isToday) ...[
          SizedBox(height: DesignTokens.spacing8),
          TextButton.icon(
            onPressed: () => onUpdateStatus?.call(JobStatus.inProgress),
            icon: const Icon(Icons.play_arrow, size: 16),
            label: const Text('Start Job'),
            style: TextButton.styleFrom(
              foregroundColor: DesignTokens.primary,
              padding: EdgeInsets.symmetric(
                vertical: DesignTokens.spacing8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCompletedActions() {
    return Row(
      children: [
        Expanded(
          child: _buildOutlinedAction(
            icon: Icons.receipt_outlined,
            label: 'Receipt',
            onPressed: onViewReceipt,
          ),
        ),
        SizedBox(width: DesignTokens.spacing12),
        Expanded(
          child: _buildOutlinedAction(
            icon: Icons.visibility_outlined,
            label: 'Details',
            onPressed: onViewDetails,
          ),
        ),
        SizedBox(width: DesignTokens.spacing12),
        Expanded(
          child: _buildOutlinedAction(
            icon: Icons.contact_support_outlined,
            label: 'Contact',
            onPressed: onContactCustomer,
          ),
        ),
      ],
    );
  }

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
              size: 16,
              color: DesignTokens.textMuted,
            ),
            SizedBox(width: DesignTokens.spacing4),
            Text(
              label,
              style: DesignTokens.caption.copyWith(
                color: DesignTokens.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: DesignTokens.spacing4),
        Text(
          value,
          style: DesignTokens.bodyMedium.copyWith(
            color: DesignTokens.textHigh,
            fontWeight: FontWeight.w500,
          ),
          maxLines: isAddress ? 2 : 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildOutlinedAction({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: DesignTokens.textMedium,
        side: BorderSide(
          color: DesignTokens.textMuted.withValues(alpha: 0.3),
        ),
        padding: EdgeInsets.symmetric(
          vertical: DesignTokens.spacing12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        ),
      ),
    );
  }
}

class _StatusPalette {
  final Color base;
  final Color headerBackground;
  final Color headerBorder;
  final Color iconBackground;
  final Color iconColor;
  final Color statusBadgeBackground;
  final Color statusTextColor;

  const _StatusPalette({
    required this.base,
    required this.headerBackground,
    required this.headerBorder,
    required this.iconBackground,
    required this.iconColor,
    required this.statusBadgeBackground,
    required this.statusTextColor,
  });

  factory _StatusPalette.from(Color base) {
    final headerBackground = Color.lerp(base, DesignTokens.surface, 0.92)!;
    final headerBorder = Color.lerp(base, DesignTokens.surface, 0.75)!;
    final iconBackground = Color.lerp(base, DesignTokens.surface, 0.88)!;
    final statusBadgeBackground = Color.lerp(base, DesignTokens.surface, 0.84)!;
    final statusTextColor = Color.lerp(base, Colors.black, 0.15)!;
    final iconColor = Color.lerp(base, Colors.black, 0.1)!;

    return _StatusPalette(
      base: base,
      headerBackground: headerBackground,
      headerBorder: headerBorder,
      iconBackground: iconBackground,
      iconColor: iconColor,
      statusBadgeBackground: statusBadgeBackground,
      statusTextColor: statusTextColor,
    );
  }
}
