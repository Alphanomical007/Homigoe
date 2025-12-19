import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../shared/utils/format_utils.dart';

import '../../models/booking.dart';

class BookingStatusHeader extends StatelessWidget {
  final Booking booking;

  const BookingStatusHeader({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            booking.statusColor,
            booking.statusColor.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Icon(
            _getStatusIcon(booking),
            size: 64,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          Text(
            booking.statusText,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getStatusMessage(booking),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(Booking booking) {
    switch (booking.status) {
      case BookingStatus.pending:
        return Icons.schedule;
      case BookingStatus.confirmed:
        return Icons.check_circle;
      case BookingStatus.inProgress:
        return Icons.engineering;
      case BookingStatus.completed:
        return Icons.task_alt;
      case BookingStatus.cancelled:
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusMessage(Booking booking) {
    switch (booking.status) {
      case BookingStatus.pending:
        return 'Your booking is being processed';
      case BookingStatus.confirmed:
        return 'Your booking is confirmed. Provider will arrive soon!';
      case BookingStatus.inProgress:
        return 'Service in progress';
      case BookingStatus.completed:
        return 'Service completed successfully';
      case BookingStatus.cancelled:
        return 'This booking has been cancelled';
      default:
        return booking.statusText;

    }
  }
}

class BookingQuickSummary extends StatelessWidget {
  final Booking booking;

  const BookingQuickSummary({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final metrics = [
      _BookingSummaryMetric(
        icon: Icons.event_available,
        label: 'Scheduled for',
        value: '${booking.formattedDate} · ${booking.timeSlot}'.trim(),
        accentColor: colorScheme.primary,
      ),
      _BookingSummaryMetric(
        icon: Icons.payments_outlined,
        label: 'Total amount',
        value: booking.formattedAmount,
        accentColor: colorScheme.secondary,
      ),
      _BookingSummaryMetric(
        icon: Icons.confirmation_number_outlined,
        label: 'Booking ID',
        value: _formatBookingId(booking.id),
        accentColor: colorScheme.tertiary,
      ),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 520;
          final tileWidth = isWide
              ? (constraints.maxWidth - (metrics.length - 1) * 12) /
                  metrics.length
              : constraints.maxWidth;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: metrics
                .map(
                  (metric) => SizedBox(
                    width: tileWidth,
                    child: _BookingSummaryTile(metric: metric),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }

  String _formatBookingId(String id) {
    if (id.length <= 10) {
      return '#$id';
    }
    final prefix = id.substring(0, 4);
    final suffix = id.substring(id.length - 3);
    return '#$prefix…$suffix';
  }
}

class _BookingSummaryMetric {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _BookingSummaryMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });
}

class _BookingSummaryTile extends StatelessWidget {
  final _BookingSummaryMetric metric;

  const _BookingSummaryTile({required this.metric});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: metric.accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              metric.icon,
              color: metric.accentColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  metric.value,
                  style: theme.textTheme.titleMedium?.copyWith(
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
}

class BookingStatusTimeline extends StatelessWidget {
  final Booking booking;

  const BookingStatusTimeline({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final timelineEntries = _buildTimelineEntries();
    if (timelineEntries.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress timeline',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(timelineEntries.length, (index) {
            final entry = timelineEntries[index];
            final isLast = index == timelineEntries.length - 1;
            return _BookingTimelineTile(entry: entry, isLast: isLast);
          }),
        ],
      ),
    );
  }

  List<_BookingTimelineEntry> _buildTimelineEntries() {
    final history = booking.statusHistory;
    if (history != null && history.isNotEmpty) {
      final entries = history.map((raw) {
        final statusValue = raw['status']?.toString() ?? 'updated';
        return _BookingTimelineEntry(
          label: _formatStatusLabel(statusValue),
          detail: raw['note']?.toString() ?? _statusNoteFor(statusValue),
          timestamp: _parseTimestamp(raw['timestamp']),
        );
      }).toList();

      entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return entries;
    }

    final fallback = <_BookingTimelineEntry>[
      _BookingTimelineEntry(
        label: 'Scheduled',
        detail: '${booking.formattedDate} • ${booking.timeSlot}',
        timestamp: booking.scheduledDate,
      ),
      if (booking.providerAssignedAt != null)
        _BookingTimelineEntry(
          label: 'Provider assigned',
          detail: booking.providerMatchLabel,
          timestamp: booking.providerAssignedAt!,
        ),
      _BookingTimelineEntry(
        label: booking.statusText,
        detail: _statusNoteFor(booking.status.firestoreValue),
        timestamp: DateTime.now(),
      ),
    ];

    return fallback;
  }

  String _formatStatusLabel(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty
            ? word
            : word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  String _statusNoteFor(String value) {
    final normalized = value.toLowerCase();
    if (normalized.contains('confirm')) {
      return 'Your provider is confirmed';
    }
    if (normalized.contains('progress')) {
      return 'Work is in progress';
    }
    if (normalized.contains('complete')) {
      return 'Service marked as complete';
    }
    if (normalized.contains('cancel')) {
      return 'Booking was cancelled';
    }
    if (normalized.contains('schedule')) {
      return 'Awaiting scheduling confirmation';
    }
    if (normalized.contains('payment')) {
      return 'Payment update recorded';
    }
    return 'Status update recorded';
  }

  DateTime _parseTimestamp(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    try {
      final dynamic date = value?.toDate();
      if (date is DateTime) {
        return date;
      }
    } catch (_) {
      // ignore parsing issues
    }
    return DateTime.now();
  }
}

class _BookingTimelineEntry {
  final String label;
  final String detail;
  final DateTime timestamp;

  const _BookingTimelineEntry({
    required this.label,
    required this.detail,
    required this.timestamp,
  });
}

class _BookingTimelineTile extends StatelessWidget {
  final _BookingTimelineEntry entry;
  final bool isLast;

  const _BookingTimelineTile({required this.entry, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateLabel = FormatUtils.formatTimelineDate(entry.timestamp);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 48,
                  color: colorScheme.outlineVariant,
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.detail,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  dateLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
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



class BookingOTPSection extends StatelessWidget {
  final Booking booking;

  const BookingOTPSection({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.amber.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.lock,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verification Code',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Share this with your provider to start the job',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...booking.otp!.split('').map((digit) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 40,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    digit,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                )),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _copyOTP(context, booking),
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy Code'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.amber[800],
              side: const BorderSide(color: Colors.amber),
            ),
          ),
        ],
      ),
    );
  }

  void _copyOTP(BuildContext context, Booking booking) {
    if (booking.otp != null) {
      Clipboard.setData(ClipboardData(text: booking.otp!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP copied to clipboard'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class BookingProviderCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onCall;
  final VoidCallback onChat;

  const BookingProviderCard({
    super.key,
    required this.booking,
    required this.onCall,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Provider',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: colorScheme.surfaceContainerHighest,
                backgroundImage: booking.providerPhoto != null
                    ? NetworkImage(booking.providerPhoto!)
                    : null,
                child: booking.providerPhoto == null
                    ? Icon(
                        Icons.person,
                        size: 32,
                        color: colorScheme.onSurface.withValues(alpha: 0.5),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.providerName ?? 'Service Provider',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (booking.providerRating != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 18,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            booking.providerRating!.toStringAsFixed(1),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${_getReviewCount(booking.providerRating!)} reviews)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCall,
                  icon: const Icon(Icons.phone, size: 20),
                  label: const Text('Call'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onChat,
                  icon: const Icon(Icons.chat_bubble, size: 20),
                  label: const Text('Chat'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getReviewCount(double rating) {
    return ((rating * 50).toInt());
  }
}

class BookingServiceDetails extends StatelessWidget {
  final Booking booking;

  const BookingServiceDetails({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Details',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  booking.serviceIconData,
                  color: colorScheme.primary,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (booking.serviceDescription != null)
                      Text(
                        booking.serviceDescription!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (booking.instructions != null) ...[
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Text(
              'Special Instructions',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              booking.instructions!,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class BookingScheduleDetails extends StatelessWidget {
  final Booking booking;

  const BookingScheduleDetails({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Schedule',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            context,
            icon: Icons.calendar_today,
            label: 'Date',
            value: booking.formattedDate,
            theme: theme,
            colorScheme: colorScheme,
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            context,
            icon: Icons.access_time,
            label: 'Time Slot',
            value: booking.timeSlot,
            theme: theme,
            colorScheme: colorScheme,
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
    required ThemeData theme,
    required ColorScheme colorScheme,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class BookingLocationDetails extends StatelessWidget {
  final Booking booking;
  final VoidCallback onOpenMap;

  const BookingLocationDetails({
    super.key,
    required this.booking,
    required this.onOpenMap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Service Location',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: onOpenMap,
                icon: const Icon(Icons.map, size: 18),
                label: const Text('Open Map'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on,
                color: colorScheme.error,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  booking.address,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Placeholder map preview
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.map,
                        size: 48,
                        color: colorScheme.onSurface.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Map Preview',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onOpenMap,
                      borderRadius: BorderRadius.circular(12),
                    ),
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

class BookingPaymentSummary extends StatelessWidget {
  final Booking booking;

  const BookingPaymentSummary({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Summary',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Service Charges',
                style: theme.textTheme.bodyLarge,
              ),
              Text(
                booking.formattedAmount,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Paid',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                booking.formattedAmount,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          if (booking.paymentStatus != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  'Payment ${booking.paymentStatus}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class BookingSupportCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onNeedHelp;
  final VoidCallback? onCallSupport;

  const BookingSupportCard({
    super.key,
    required this.booking,
    required this.onNeedHelp,
    this.onCallSupport,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topics = [
      'Reschedule',
      'Payment status',
      'Provider issue',
      'General question',
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.support_agent,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need anything else?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Our concierge team can help with schedule tweaks, payment clarifications, or provider concerns.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: topics
                .map(
                  (topic) => Chip(
                    label: Text(topic),
                    labelStyle: theme.textTheme.labelMedium,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onNeedHelp,
                  icon: const Icon(Icons.chat),
                  label: const Text('Chat with concierge'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCallSupport ?? onNeedHelp,
                  icon: const Icon(Icons.call),
                  label: const Text('Call support'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BookingActionButtons extends StatelessWidget {
  final Booking booking;
  final VoidCallback onReschedule;
  final VoidCallback onCancel;
  final VoidCallback? onNeedHelp;

  const BookingActionButtons({
    super.key,
    required this.booking,
    required this.onReschedule,
    required this.onCancel,
    this.onNeedHelp,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onReschedule,
              icon: const Icon(Icons.event),
              label: const Text('Reschedule Booking'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.close),
              label: const Text('Cancel Booking'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: colorScheme.error,
                side: BorderSide(color: colorScheme.error),
              ),
            ),
          ),
          if (onNeedHelp != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: onNeedHelp,
                icon: const Icon(Icons.help_outline),
                label: const Text('Need Help?'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
