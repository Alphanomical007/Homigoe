import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../models/booking.dart';

/// Rich booking card widget with all booking information and actions
class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;
  final VoidCallback? onReschedule;
  final VoidCallback? onChat;
  final VoidCallback? onCall;
  final VoidCallback? onViewDetails;
  final VoidCallback? onRate;
  final VoidCallback? onRebook;
  final VoidCallback? onNeedHelp;

  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
    this.onReschedule,
    this.onChat,
    this.onCall,
    this.onViewDetails,
    this.onRate,
    this.onRebook,
    this.onNeedHelp,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: AppColors.primary.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap ?? onViewDetails,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with service info and status
              _buildHeader(),
              
              // Provider info (if assigned)
              if (booking.providerName != null) _buildProviderInfo(),
              
              // Schedule and address info
              _buildScheduleInfo(),
              
              // Provider Services Chips (Enhanced Feature)
              if (booking.providerServices != null && booking.providerServices!.isNotEmpty)
                _buildProviderServices(),

              // Instructions (if any)
              if (booking.instructions != null && booking.instructions!.isNotEmpty)
                _buildInstructions(),
              
              // Action buttons
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  /// Build the header section with service info and status
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          // Service icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              booking.serviceIconData,
              color: AppColors.textOnPrimary,
              size: 24,
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Service info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.serviceName,
                  style: AppTextStyles.h5.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  booking.serviceDescription ?? 'No description available',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Status chip
          _buildStatusChip(),
        ],
      ),
    );
  }

  /// Build status chip
  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: booking.statusColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        booking.statusText,
        style: AppTextStyles.labelSmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  /// Build provider information section
  Widget _buildProviderInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.5),
        border: Border(
          bottom: BorderSide(
            color: AppColors.border.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          // Provider photo
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: booking.providerPhoto != null
                ? ClipOval(
                    child: Image.network(
                      booking.providerPhoto!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildProviderAvatar();
                      },
                    ),
                  )
                : _buildProviderAvatar(),
          ),
          
          const SizedBox(width: 12),
          
          // Provider details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      booking.providerName!,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (booking.providerRating != null) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.star,
                        size: 16,
                        color: Colors.amber[600],
                      ),
                      const SizedBox(width: 2),
                      Text(
                        booking.providerRating!.toStringAsFixed(1),
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _buildProviderMatchLabel(booking),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Call button
          if (booking.providerPhone != null)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.phone,
                  size: 18,
                  color: AppColors.primary,
                  ),
                onPressed: onCall ?? () {
                  // TODO: Implement phone call functionality
                },
              ),
            ),
        ],
      ),
    );
  }

  String _buildProviderMatchLabel(Booking booking) {
    final String strategy = switch (booking.providerMatchStrategy) {
      'preferred' => 'Preferred provider',
      'auto' => 'Auto-matched provider',
      String value => value[0].toUpperCase() + value.substring(1),
      null => 'Service Provider',
    };

    if (booking.providerMatchedServiceKey == null ||
        booking.providerMatchedServiceKey!.isEmpty) {
      return strategy;
    }

    final String key = booking.providerMatchedServiceKey!
        .replaceAll('-', ' ')
        .split(' ')
        .map((word) => word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
        .join(' ');

    return '$strategy • $key';
  }

  /// Build provider avatar fallback
  Widget _buildProviderAvatar() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        color: AppColors.primary,
        size: 20,
      ),
    );
  }

  /// Build schedule and address information
  Widget _buildScheduleInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Date and time
          _buildInfoRow(
            icon: Icons.schedule,
            label: 'Schedule',
            value: '${booking.formattedDate} • ${booking.timeSlot}',
            iconColor: AppColors.primary,
          ),
          
          const SizedBox(height: 12),
          
          // Address
          _buildInfoRow(
            icon: Icons.location_on,
            label: 'Address',
            value: booking.address,
            iconColor: Colors.orange[600]!,
          ),
          
          const SizedBox(height: 12),
          
          // Price
          _buildInfoRow(
            icon: Icons.payments,
            label: 'Amount',
            value: booking.formattedAmount,
            iconColor: Colors.green[600]!,
            isPrice: true,
          ),
        ],
      ),
    );
  }

  /// Build provider services chips
  Widget _buildProviderServices() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: booking.providerServices!
            .take(6)
            .map(
              (service) => Chip(
                label: Text(service),
                labelStyle: AppTextStyles.labelSmall,
                visualDensity: VisualDensity.compact,
                backgroundColor: AppColors.background,
                side: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
              ),
            )
            .toList(),
      ),
    );
  }

  /// Build individual info row
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    bool isPrice = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 16,
            color: iconColor,
          ),
        ),
        
        const SizedBox(width: 12),
        
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: isPrice ? FontWeight.bold : FontWeight.w500,
                  color: isPrice ? iconColor : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build instructions section
  Widget _buildInstructions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.note_alt,
            size: 16,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Instructions',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  booking.instructions!,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build action buttons based on booking status
  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.border.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: _buildActionBody(),
    );
  }

  Widget _buildActionBody() {
    switch (booking.status) {
      case BookingStatus.pending:
        return _buildInfoAction(
          icon: Icons.lock_clock,
          title: 'Awaiting payment',
          subtitle: 'Complete the payment to confirm your booking. You can retry from the My Bookings screen.',
        );
      case BookingStatus.paymentProcessing:
        return _buildInfoAction(
          icon: Icons.timelapse,
          title: 'Payment processing',
          subtitle: 'We received your payment and are waiting for confirmation. We’ll update the status shortly.',
        );
      case BookingStatus.paymentFailed:
        return _buildInfoAction(
          icon: Icons.error_outline,
          title: 'Payment failed',
          subtitle: 'The payment could not be completed. Tap Rebook to try again once you have a moment.',
          trailing: OutlinedButton(
            onPressed: onRebook,
            child: Text('Rebook', style: AppTextStyles.buttonSmall),
          ),
        );
      case BookingStatus.confirmed:
      case BookingStatus.inProgress:
      case BookingStatus.rescheduled:
        return _buildUpcomingActions();
      case BookingStatus.completed:
      case BookingStatus.cancelled:
        return _buildPastActions();
    }
  }

  Widget _buildInfoAction({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing,
        ],
      ],
    );
  }

  /// Build action buttons for upcoming bookings
  Widget _buildUpcomingActions() {
    return Row(
      children: [
        // View Details button
        Expanded(
          child: OutlinedButton(
            onPressed: onViewDetails,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Details',
              style: AppTextStyles.buttonSmall,
            ),
          ),
        ),
        
        const SizedBox(width: 12),
        
        // Reschedule button
        Expanded(
          child: OutlinedButton(
            onPressed: onReschedule,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.orange[600],
              side: BorderSide(color: Colors.orange[600]!),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Reschedule',
              style: AppTextStyles.buttonSmall,
            ),
          ),
        ),
        
        const SizedBox(width: 12),
        
        // Chat button
        Expanded(
          child: ElevatedButton(
            onPressed: onChat,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.chat, size: 16),
                const SizedBox(width: 4),
                Text(
                  'Chat',
                  style: AppTextStyles.buttonSmall.copyWith(
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Build action buttons for past bookings
  Widget _buildPastActions() {
    return Row(
      children: [
        // View Details button
        Expanded(
          child: OutlinedButton(
            onPressed: onViewDetails,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Details',
              style: AppTextStyles.buttonSmall,
            ),
          ),
        ),
        
        if (booking.status == BookingStatus.completed) ...[
          const SizedBox(width: 12),
          
          // Rate button
          Expanded(
            child: OutlinedButton(
              onPressed: onRate,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.amber[600],
                side: BorderSide(color: Colors.amber[600]!),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Rate',
                    style: AppTextStyles.buttonSmall,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Rebook button
          Expanded(
            child: ElevatedButton(
              onPressed: onRebook,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Rebook',
                style: AppTextStyles.buttonSmall.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}