import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../../../shared/theme/design_tokens.dart';
import '../../domain/models/provider_job.dart';

/// Presents a new job alert as a modern Material dialog.
Future<String?> showJobAlert({
  required BuildContext context,
  required ProviderJob job,
  Duration? autoRejectDuration,
  Future<void> Function()? onAccept,
  Future<void> Function()? onReject,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return _JobAlertDialog(
        job: job,
        autoRejectDuration: autoRejectDuration,
        onAccept: () async {
          Navigator.of(dialogContext).pop('accepted');
          if (onAccept != null) {
            await onAccept();
          }
        },
        onReject: () async {
          Navigator.of(dialogContext).pop('rejected');
          if (onReject != null) {
            await onReject();
          }
        },
      );
    },
  );
}

class _JobAlertDialog extends StatefulWidget {
  const _JobAlertDialog({
    required this.job,
    this.autoRejectDuration,
    this.onAccept,
    this.onReject,
  });

  final ProviderJob job;
  final Duration? autoRejectDuration;
  final Future<void> Function()? onAccept;
  final Future<void> Function()? onReject;

  @override
  State<_JobAlertDialog> createState() => _JobAlertDialogState();
}

class _JobAlertDialogState extends State<_JobAlertDialog> with SingleTickerProviderStateMixin {
  Timer? _timer;
  int? _remainingSeconds;
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    if (widget.autoRejectDuration != null) {
      _remainingSeconds = widget.autoRejectDuration!.inSeconds;
      
      _progressController = AnimationController(
        vsync: this,
        duration: widget.autoRejectDuration,
      )..forward();

      _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        if (!mounted) return;
        setState(() {
          final int next = (_remainingSeconds ?? 0) - 1;
          _remainingSeconds = next > 0 ? next : 0;
        });
        if (_remainingSeconds == 0) {
          _handleReject(autoTriggered: true);
        }
      });
    } else {
      _progressController = AnimationController(vsync: this);
    }
    HomigoeHaptics.lightImpact();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressController.dispose();
    super.dispose();
  }

  void _handleAccept() async {
    _timer?.cancel();
    await HomigoeHaptics.selectionChanged();
    await widget.onAccept?.call();
  }

  void _handleReject({bool autoTriggered = false}) async {
    _timer?.cancel();
    if (!autoTriggered) {
      await HomigoeHaptics.selectionChanged();
    }
    await widget.onReject?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ProviderJob job = widget.job;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 8,
      backgroundColor: DesignTokens.surface,
      insetPadding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Timer Progress Bar
          if (widget.autoRejectDuration != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: AnimatedBuilder(
                animation: _progressController,
                builder: (context, _) {
                  return LinearProgressIndicator(
                    value: _progressController.value,
                    backgroundColor: DesignTokens.surfaceMuted,
                    valueColor: AlwaysStoppedAnimation<Color>(DesignTokens.primary),
                    minHeight: 4,
                  );
                },
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'New Job Request',
                        style: DesignTokens.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: DesignTokens.textHigh,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: DesignTokens.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'NEW',
                        style: DesignTokens.labelSmall.copyWith(
                          color: DesignTokens.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Service Name & Time
                Text(
                  job.serviceName,
                  style: DesignTokens.headlineSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: DesignTokens.textHigh,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time_filled, size: 16, color: DesignTokens.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      '${job.formattedDate} • ${job.timeSlot}',
                      style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Details Grid
                Container(
                  decoration: BoxDecoration(
                    color: DesignTokens.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: DesignTokens.borderSubtle),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                       if (job.providerMatchStrategy != null) ...[
                        _AlertRow(
                          icon: Icons.auto_awesome,
                          label: 'Match Type',
                          detail: _formatMatchLabel(job),
                          color: DesignTokens.primary,
                        ),
                        const Divider(height: 24),
                      ],
                      _AlertRow(
                        icon: Icons.person,
                        label: 'Customer',
                        detail: job.customerName,
                      ),
                      const SizedBox(height: 16),
                      _AlertRow(
                        icon: Icons.location_on,
                        label: 'Location',
                        detail: job.address,
                      ),
                      const Divider(height: 24),
                      _AlertRow(
                        icon: Icons.currency_rupee, // Changed to Rupee
                        label: 'Estimated Earnings',
                        detail: job.formattedPrice,
                        color: DesignTokens.success,
                        isBold: true,
                      ),
                      if (job.instructions != null && job.instructions!.isNotEmpty) ...[
                         const Divider(height: 24),
                        _AlertRow(
                          icon: Icons.notes,
                          label: 'Notes',
                          detail: job.instructions!,
                        ),
                      ],
                    ],
                  ),
                ),

                if (_remainingSeconds != null) ...[
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Auto-declining in $_remainingSeconds seconds',
                      style: DesignTokens.bodySmall.copyWith(
                        color: DesignTokens.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _handleReject(autoTriggered: false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: DesignTokens.error),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          foregroundColor: DesignTokens.error,
                        ),
                        child: const Text('Decline'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _handleAccept,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: DesignTokens.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: const Text('Accept Job', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatMatchLabel(ProviderJob job) {
  final String strategy = switch (job.providerMatchStrategy) {
    'preferred' => 'Preferred Choice',
    'auto' => 'Auto-Matched',
    String value => value,
    null => 'Assigned',
  };

  if (job.providerMatchedServiceKey == null || job.providerMatchedServiceKey!.isEmpty) {
    return strategy;
  }

  final String friendlyKey = job.providerMatchedServiceKey!
      .split(RegExp(r'[-_\s]+'))
      .where((segment) => segment.isNotEmpty)
      .map((segment) => segment[0].toUpperCase() + segment.substring(1))
      .join(' ');

  return '$strategy • $friendlyKey';
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.icon,
    required this.label,
    required this.detail,
    this.color,
    this.isBold = false,
  });

  final IconData icon;
  final String label;
  final String detail;
  final Color? color;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (color ?? DesignTokens.textMuted).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: color ?? DesignTokens.textMuted),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: DesignTokens.bodySmall.copyWith(
                  color: DesignTokens.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: DesignTokens.bodyMedium.copyWith(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: isBold ? DesignTokens.textHigh : DesignTokens.textMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
