import 'dart:async';

import 'package:flutter/cupertino.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/provider_job.dart';

/// Presents a new job alert as a native iOS-style modal dialog.
Future<String?> showJobAlert({
  required BuildContext context,
  required ProviderJob job,
  Duration? autoRejectDuration,
  Future<void> Function()? onAccept,
  Future<void> Function()? onReject,
}) {
  return showCupertinoDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return _CupertinoJobAlertDialog(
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

class _CupertinoJobAlertDialog extends StatefulWidget {
  const _CupertinoJobAlertDialog({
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
  State<_CupertinoJobAlertDialog> createState() => _CupertinoJobAlertDialogState();
}

class _CupertinoJobAlertDialogState extends State<_CupertinoJobAlertDialog> {
  Timer? _timer;
  int? _remainingSeconds;

  @override
  void initState() {
    super.initState();
    if (widget.autoRejectDuration != null) {
      _remainingSeconds = widget.autoRejectDuration!.inSeconds;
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
    }
    HomigoeHaptics.lightImpact();
  }

  @override
  void dispose() {
    _timer?.cancel();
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
    final CupertinoTextThemeData textTheme = CupertinoTheme.of(context).textTheme;
    final TextStyle secondary = textTheme.textStyle.copyWith(color: CupertinoColors.secondaryLabel, fontSize: 15);

    return CupertinoAlertDialog(
      title: const Text('New job request'),
      content: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(job.serviceName, style: textTheme.textStyle.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('${job.formattedDate} • ${job.timeSlot}', style: secondary),
            const SizedBox(height: 12),
            if (job.providerMatchStrategy != null)
              _AlertRow(
                icon: CupertinoIcons.sparkles,
                label: 'Match Type',
                detail: _formatMatchLabel(job),
              ),
            if (job.providerMatchStrategy != null)
              const SizedBox(height: 8),
            _AlertRow(
              icon: CupertinoIcons.person_crop_circle,
              label: job.customerName,
              detail: job.customerPhone,
            ),
            const SizedBox(height: 8),
            _AlertRow(
              icon: CupertinoIcons.map_pin_ellipse,
              label: 'Location',
              detail: job.address,
            ),
            const SizedBox(height: 8),
            _AlertRow(
              icon: CupertinoIcons.money_dollar,
              label: 'Quoted Price',
              detail: job.formattedPrice,
            ),
            if (job.instructions != null && job.instructions!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              _AlertRow(
                icon: CupertinoIcons.bubble_left,
                label: 'Notes',
                detail: job.instructions!,
              ),
            ],
            if (_remainingSeconds != null) ...<Widget>[
              const SizedBox(height: 14),
              Text(
                'Auto-declines in $_remainingSeconds s',
                style: secondary.copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
      actions: <CupertinoDialogAction>[
        CupertinoDialogAction(
          onPressed: () => _handleReject(autoTriggered: false),
          child: const Text('Decline'),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: _handleAccept,
          child: const Text('View Details'),
        ),
      ],
    );
  }
}

String _formatMatchLabel(ProviderJob job) {
  final String strategy = switch (job.providerMatchStrategy) {
    'preferred' => 'Preferred customer choice',
    'auto' => 'Auto-matched by system',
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
  });

  final IconData icon;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final CupertinoTextThemeData textTheme = CupertinoTheme.of(context).textTheme;
    final TextStyle secondary = textTheme.textStyle.copyWith(color: CupertinoColors.secondaryLabel, fontSize: 14);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: CupertinoColors.activeBlue),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: textTheme.textStyle.copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(detail, style: secondary),
            ],
          ),
        ),
      ],
    );
  }
}
