import 'package:flutter/material.dart';
import '../../models/booking.dart';

/// Enhanced booking card with provider info and action buttons
class EnhancedBookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onReschedule;
  final VoidCallback? onNeedHelp;
  final VoidCallback? onRate;

  const EnhancedBookingCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.onCall,
    this.onChat,
    this.onReschedule,
    this.onNeedHelp,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isUpcoming = booking.isUpcoming;
    final hasProvider = booking.providerId != null;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Service name, icon, status
              Row(
                children: [
                  // Service icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      booking.serviceIconData,
                      color: colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Service name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.serviceName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (booking.serviceDescription != null)
                          Text(
                            booking.serviceDescription!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: booking.statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: booking.statusColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      booking.statusText,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: booking.statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
              
              // Provider info (if assigned)
              if (hasProvider) ...[
                Row(
                  children: [
                    // Provider photo
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      backgroundImage: booking.providerPhoto != null
                          ? NetworkImage(booking.providerPhoto!)
                          : null,
                      child: booking.providerPhoto == null
                          ? Icon(
                              Icons.person,
                              color: colorScheme.onSurface.withValues(alpha: 0.5),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    
                    // Provider name and rating
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.providerName ?? 'Service Provider',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (booking.providerMatchedServiceKey != null ||
                              booking.providerMatchStrategy != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                _buildProviderMatchLabel(booking),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                          if (booking.providerRating != null)
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 14,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  booking.providerRating!.toStringAsFixed(1),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    
                    // Quick actions (call and chat)
                    if (onCall != null)
                      IconButton(
                        onPressed: onCall,
                        icon: Icon(
                          Icons.phone,
                          color: colorScheme.primary,
                        ),
                        tooltip: 'Call Provider',
                        visualDensity: VisualDensity.compact,
                      ),
                    if (onChat != null)
                      IconButton(
                        onPressed: onChat,
                        icon: Icon(
                          Icons.chat_bubble_outline,
                          color: colorScheme.primary,
                        ),
                        tooltip: 'Chat',
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
              ],
              
              // Date, time, and location
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    booking.formattedDate,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    booking.timeSlot,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      booking.address,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
              if (hasProvider && booking.providerServices != null && booking.providerServices!.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: booking.providerServices!
                      .take(6)
                      .map(
                        (service) => Chip(
                          label: Text(service),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
              ],
              
              // Action buttons row
              Row(
                children: [
                  // Price
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Amount',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          booking.formattedAmount,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Actions based on status
                  if (isUpcoming && onReschedule != null)
                    TextButton.icon(
                      onPressed: onReschedule,
                      icon: const Icon(Icons.event, size: 18),
                      label: const Text('Reschedule'),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.primary,
                      ),
                    ),
                  if (onNeedHelp != null)
                    TextButton.icon(
                      onPressed: onNeedHelp,
                      icon: const Icon(Icons.help_outline, size: 18),
                      label: const Text('Help'),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.secondary,
                      ),
                    ),
                  if (!isUpcoming && 
                      booking.status == BookingStatus.completed && 
                      onRate != null)
                    FilledButton.icon(
                      onPressed: onRate,
                      icon: const Icon(Icons.star_outline, size: 18),
                      label: const Text('Rate'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black87,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildProviderMatchLabel(Booking booking) {
    final String strategy = switch (booking.providerMatchStrategy) {
      'preferred' => 'Preferred provider',
      'auto' => 'Auto-matched provider',
      String value => value[0].toUpperCase() + value.substring(1),
      null => 'Assigned provider',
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
}
