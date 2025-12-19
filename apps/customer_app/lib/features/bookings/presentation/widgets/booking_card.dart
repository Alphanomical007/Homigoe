import 'package:flutter/material.dart';
import '../../models/booking.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/cards/modern_card.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onReschedule;
  final VoidCallback? onReorder;
  final VoidCallback? onNeedHelp;
  final VoidCallback? onRate;

  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
    this.onCall,
    this.onChat,
    this.onReschedule,
    this.onReorder,
    this.onNeedHelp,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BookingCardHeader(booking: booking),
          Padding(
            padding: EdgeInsets.all(DesignTokens.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BookingServiceSummary(
                  booking: booking,
                ),
                SizedBox(height: DesignTokens.spacing16),
                _BookingMetaChips(booking: booking),
                if (booking.providerId != null) ...[
                  SizedBox(height: DesignTokens.spacing16),
                  _ProviderRow(
                    booking: booking,
                    onCall: onCall,
                    onChat: onChat,
                  ),
                ],
                if (_hasActionChips) ...[
                  SizedBox(height: DesignTokens.spacing16),
                  _QuickActions(
                    onReorder: onReorder,
                    onReschedule: onReschedule,
                    onNeedHelp: onNeedHelp,
                    onRate: onRate,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool get _hasActionChips =>
      onReschedule != null || onReorder != null || onNeedHelp != null || onRate != null;
}

class _BookingCardHeader extends StatelessWidget {
  final Booking booking;

  const _BookingCardHeader({required this.booking});

  @override
  Widget build(BuildContext context) {
    final statusColor = booking.statusColor;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing16,
        vertical: DesignTokens.spacing12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withValues(alpha: 0.15),
            statusColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DesignTokens.radiusLg),
        ),
        border: Border(
          bottom: BorderSide(
            color: statusColor.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_today,
              size: 14,
              color: statusColor,
            ),
          ),
          SizedBox(width: DesignTokens.spacing12),
          Expanded(
            child: Text(
              '${booking.formattedDate} · ${booking.timeSlot}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: statusColor.withValues(alpha: 0.9),
                    letterSpacing: -0.2,
                  ),
            ),
          ),
          _StatusPill(
            label: booking.statusText,
            color: statusColor,
          ),
        ],
      ),
    );
  }
}

class _BookingServiceSummary extends StatelessWidget {
  final Booking booking;

  const _BookingServiceSummary({required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: DesignTokens.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          ),
          child: Icon(
            booking.serviceIconData,
            color: DesignTokens.primary,
            size: 28,
          ),
        ),
        SizedBox(width: DesignTokens.spacing16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.serviceName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: DesignTokens.spacing4),
              Text(
                booking.address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: DesignTokens.textMuted,
                ),
              ),
              SizedBox(height: DesignTokens.spacing8),
              Text(
                booking.formattedAmount,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: DesignTokens.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookingMetaChips extends StatelessWidget {
  final Booking booking;

  const _BookingMetaChips({required this.booking});

  @override
  Widget build(BuildContext context) {
    final metaItems = <_MetaBadge>[ 
      _MetaBadge(
        icon: Icons.confirmation_number_outlined,
        label: _formatBookingId(booking.id),
      ),
      _MetaBadge(
        icon: Icons.place_outlined,
        label: _shorten(booking.address),
      ),
      if (booking.providerMatchLabel.isNotEmpty)
        _MetaBadge(
          icon: Icons.handshake_outlined,
          label: booking.providerMatchLabel,
        ),
    ];

    return Wrap(
      spacing: DesignTokens.spacing8,
      runSpacing: DesignTokens.spacing8,
      children: metaItems
          .map((meta) => _MetaChip(icon: meta.icon, label: meta.label))
          .toList(),
    );
  }

  static String _shorten(String text) {
    if (text.length <= 40) return text;
    return '${text.substring(0, 37)}…';
  }

  static String _formatBookingId(String id) {
    if (id.length <= 10) return '#$id';
    return '#${id.substring(0, 4)}…${id.substring(id.length - 3)}';
  }
}

class _MetaBadge {
  final IconData icon;
  final String label;

  const _MetaBadge({required this.icon, required this.label});
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.7;
    final textWidth = (maxWidth - 40).clamp(80.0, maxWidth);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing12,
        vertical: DesignTokens.spacing8,
      ),
      decoration: BoxDecoration(
        color: DesignTokens.surfaceMuted,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: DesignTokens.textMuted),
            SizedBox(width: DesignTokens.spacing8),
            SizedBox(
              width: textWidth,
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: DesignTokens.textMedium,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderRow extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onCall;
  final VoidCallback? onChat;

  const _ProviderRow({
    required this.booking,
    this.onCall,
    this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = booking.providerPhoto;

    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundImage: avatar != null ? NetworkImage(avatar) : null,
          backgroundColor: DesignTokens.surfaceMuted,
          child: avatar == null
              ? Icon(Icons.person_outline, color: DesignTokens.textMuted)
              : null,
        ),
        SizedBox(width: DesignTokens.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.providerName ?? 'Service Provider',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: DesignTokens.spacing4),
              Text(
                booking.providerMatchLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: DesignTokens.textMuted,
                    ),
              ),
            ],
          ),
        ),
        if (onChat != null)
          _ProviderActionIcon(
            icon: Icons.chat_bubble_outline,
            onTap: onChat!,
          ),
        if (onCall != null)
          Padding(
            padding: EdgeInsets.only(left: DesignTokens.spacing8),
            child: _ProviderActionIcon(
              icon: Icons.phone,
              onTap: onCall!,
            ),
          ),
      ],
    );
  }
}

class _ProviderActionIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ProviderActionIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DesignTokens.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: Padding(
          padding: EdgeInsets.all(DesignTokens.spacing8),
          child: Icon(icon, size: 20, color: DesignTokens.primary),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback? onReorder;
  final VoidCallback? onReschedule;
  final VoidCallback? onNeedHelp;
  final VoidCallback? onRate;

  const _QuickActions({
    this.onReorder,
    this.onReschedule,
    this.onNeedHelp,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: DesignTokens.spacing8,
      runSpacing: DesignTokens.spacing8,
      children: [
        if (onReorder != null)
          _ActionButton(
            icon: Icons.refresh,
            label: 'Book Again',
            onTap: onReorder!,
            isPrimary: true,
          ),
        if (onReschedule != null)
          _ActionButton(
            icon: Icons.event_repeat,
            label: 'Reschedule',
            onTap: onReschedule!,
          ),
        if (onNeedHelp != null)
          _ActionButton(
            icon: Icons.help_outline,
            label: 'Need help',
            onTap: onNeedHelp!,
          ),
        if (onRate != null)
          _ActionButton(
            icon: Icons.star_border,
            label: 'Rate service',
            onTap: onRate!,
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: DesignTokens.primary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.spacing16,
            vertical: DesignTokens.spacing8,
          ),
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: DesignTokens.primary,
        side: BorderSide(color: DesignTokens.primary.withValues(alpha: 0.4)),
        padding: EdgeInsets.symmetric(
          horizontal: DesignTokens.spacing12,
          vertical: DesignTokens.spacing8,
        ),
      ),
    );
  }
}


class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing12,
        vertical: DesignTokens.spacing4,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        gradient: LinearGradient(
          colors: [
            color,
            color.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}