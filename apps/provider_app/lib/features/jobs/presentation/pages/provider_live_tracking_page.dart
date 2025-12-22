import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../data/services/job_firestore_service.dart';
import '../../domain/models/provider_job.dart';
import '../../../chat/domain/models/chat_message.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../location/presentation/providers/location_provider.dart';

class ProviderLiveTrackingPage extends ConsumerStatefulWidget {
  final String jobId;

  const ProviderLiveTrackingPage({
    super.key,
    required this.jobId,
  });

  @override
  ConsumerState<ProviderLiveTrackingPage> createState() => _ProviderLiveTrackingPageState();
}

class _ProviderLiveTrackingPageState extends ConsumerState<ProviderLiveTrackingPage> {
  final MapController _mapController = MapController();
  bool _mapReady = false;
  bool _hasCentered = false;
  bool _isCompleting = false;
  bool _isStarting = false;
  StreamSubscription<ProviderJob?>? _subscription;
  ProviderJob? _job;

  final JobFirestoreService _jobService = JobFirestoreService();

  @override
  void initState() {
    super.initState();
    _subscription = _jobService.watchJobById(widget.jobId).listen((job) {
      if (!mounted) return;
      setState(() {
        _job = job;
      });

      if (job != null && job.status == JobStatus.completed) {
        ref.read(locationProvider.notifier).stopTracking();
      }
    });

    // Ensure tracking is running while on this screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationProvider.notifier).startTracking();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _centerMap(latlong.LatLng center, {double zoom = 15}) {
    if (!_mapReady) return;
    try {
      _mapController.move(center, zoom);
      _hasCentered = true;
    } catch (_) {
      // ignore
    }
  }

  int? _estimateEtaMinutes({required double distanceMeters, required double? speedMps}) {
    if (!distanceMeters.isFinite || distanceMeters <= 0) return null;

    // If GPS speed is unavailable or unreliable, use a conservative fallback.
    final double? validSpeed = (speedMps != null && speedMps.isFinite && speedMps > 1.0) ? speedMps : null;
    final double usedSpeedMps = validSpeed ?? 6.0;

    final int minutes = (distanceMeters / usedSpeedMps / 60).ceil().clamp(1, 180);
    return minutes;
  }

  String _statusMessageForTracking({
    required ProviderJob job,
    required double? distanceMeters,
    required int? etaMinutes,
  }) {
    if (job.status == JobStatus.inProgress) {
      return 'Work in progress';
    }

    if (job.status == JobStatus.confirmed || job.status == JobStatus.enRoute) {
      final String etaText = etaMinutes == null ? '' : ' • ETA $etaMinutes min';
      return 'Provider coming$etaText';
    }

    return job.statusText;
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        elevation: 0,
        title: Text(
          'Live Tracking',
          style: DesignTokens.headlineSmall.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Chat',
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: job == null ? null : () => _openChat(job),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DesignTokens.surface,
            border: Border(
              top: BorderSide(color: DesignTokens.borderSubtle.withValues(alpha: 0.3)),
            ),
          ),
          child: job == null ? const SizedBox(height: 52) : _buildBottomBar(job),
        ),
      ),
      body: job == null
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(context, job),
    );
  }

  Widget _buildBottomBar(ProviderJob job) {
    final locationState = ref.watch(locationProvider);
    final providerPosition = locationState.lastPosition;

    latlong.LatLng customerLatLng = const latlong.LatLng(22.5726, 88.3639);
    final hasCustomerCoords = job.latitude != null && job.longitude != null;
    if (hasCustomerCoords) {
      customerLatLng = latlong.LatLng(job.latitude!, job.longitude!);
    }

    latlong.LatLng? providerLatLng;
    if (providerPosition != null) {
      providerLatLng = latlong.LatLng(providerPosition.latitude, providerPosition.longitude);
    }

    final double? distanceMeters = (providerLatLng != null && hasCustomerCoords)
      ? const latlong.Distance().as(latlong.LengthUnit.Meter, providerLatLng, customerLatLng)
      : null;

    const double startRadiusMeters = 120;
    final bool isNearCustomer = (distanceMeters != null) && distanceMeters <= startRadiusMeters;

    if (job.status == JobStatus.confirmed || job.status == JobStatus.enRoute) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reach customer location to start',
            style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          if (distanceMeters != null)
            Text(
              'Distance: ${distanceMeters.toStringAsFixed(0)} m',
              style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMedium),
            )
          else
            Text(
              'Waiting for location…',
              style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMedium),
            ),
          const SizedBox(height: 12),
          _SlideToAction(
            labelEnabled: 'SLIDE TO START JOB',
            labelDisabled: 'MOVE CLOSER TO START',
            enabled: isNearCustomer && !_isStarting,
            loading: _isStarting,
            onCompleted: _promptOtpAndStartJob,
          ),
        ],
      );
    }

    return PrimaryButton(
      label: 'Mark Job as Complete',
      loading: _isCompleting,
      onPressed: job.status == JobStatus.inProgress ? _completeJob : null,
    );
  }

  Widget _buildBody(BuildContext context, ProviderJob job) {
    final locationState = ref.watch(locationProvider);
    final providerPosition = locationState.lastPosition;

    latlong.LatLng customerLatLng = const latlong.LatLng(22.5726, 88.3639);
    final hasCustomerCoords = job.latitude != null && job.longitude != null;
    if (hasCustomerCoords) {
      customerLatLng = latlong.LatLng(job.latitude!, job.longitude!);
    }

    latlong.LatLng? providerLatLng;
    if (providerPosition != null) {
      providerLatLng = latlong.LatLng(providerPosition.latitude, providerPosition.longitude);
    }

    final double? distanceMeters = (providerLatLng != null && hasCustomerCoords)
      ? const latlong.Distance().as(latlong.LengthUnit.Meter, providerLatLng, customerLatLng)
      : null;
    const double startRadiusMeters = 120;
    final bool isNearCustomer = (distanceMeters != null) && distanceMeters <= startRadiusMeters;

    final int? etaMinutes = distanceMeters == null
        ? null
        : _estimateEtaMinutes(distanceMeters: distanceMeters, speedMps: providerPosition?.speed);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_hasCentered) return;
      if (providerLatLng != null) {
        _centerMap(providerLatLng);
      } else {
        _centerMap(customerLatLng);
      }
    });

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: DesignTokens.surface,
            border: Border(
              bottom: BorderSide(color: DesignTokens.borderSubtle.withValues(alpha: 0.3)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.serviceName,
                      style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: job.statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: job.statusColor.withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      job.statusText,
                      style: DesignTokens.labelSmall.copyWith(
                        color: job.statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _statusMessageForTracking(
                  job: job,
                  distanceMeters: distanceMeters,
                  etaMinutes: etaMinutes,
                ),
                style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMedium),
              ),
              if (locationState.error != null && (locationState.error ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Location: ${locationState.error}',
                  style: DesignTokens.bodySmall.copyWith(color: DesignTokens.error),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: customerLatLng,
                  initialZoom: 15.0,
                  onMapReady: () {
                    if (_mapReady) return;
                    _mapReady = true;
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.homigoe.provider',
                  ),
                  if (providerLatLng != null)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [providerLatLng, customerLatLng],
                          color: DesignTokens.primary,
                          strokeWidth: 4,
                        ),
                      ],
                    ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: customerLatLng,
                        width: 60,
                        height: 60,
                        child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                      ),
                      if (providerLatLng != null)
                        Marker(
                          point: providerLatLng,
                          width: 56,
                          height: 56,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4),
                              ],
                            ),
                            child: const Icon(Icons.directions_car, color: Colors.blue, size: 28),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if ((job.status == JobStatus.confirmed || job.status == JobStatus.enRoute) && distanceMeters != null)
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: DesignTokens.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: (isNearCustomer ? DesignTokens.success : DesignTokens.borderSubtle)
                            .withValues(alpha: 0.35),
                      ),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isNearCustomer ? Icons.check_circle : Icons.radio_button_unchecked,
                          size: 18,
                          color: isNearCustomer ? DesignTokens.success : DesignTokens.textMedium,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isNearCustomer
                                ? 'Reached? You are at the customer location.'
                                : 'Reached? ${distanceMeters.toStringAsFixed(0)} m away',
                            style: DesignTokens.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: DesignTokens.textHigh,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _promptOtpAndStartJob() async {
    final job = _job;
    if (job == null) return;

    final String? providerId = FirebaseAuth.instance.currentUser?.uid;
    if (providerId == null || providerId.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in again to start this job.')),
      );
      return;
    }

    final TextEditingController controller = TextEditingController();
    try {
      final String? otp = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          return AlertDialog(
            title: const Text('Enter Start OTP'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ask the customer for the Start OTP shown in their tracking screen.'),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Start OTP',
                    hintText: '4-digit code',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(null),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(controller.text),
                child: const Text('Start Job'),
              ),
            ],
          );
        },
      );

      final String enteredOtp = (otp ?? '').trim();
      if (enteredOtp.isEmpty) return;

      if (!RegExp(r'^\d{4}$').hasMatch(enteredOtp)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter the 4-digit Start OTP.')),
        );
        return;
      }

      setState(() => _isStarting = true);
      await _jobService.startJobWithOtp(
        jobId: job.id,
        providerId: providerId,
        otp: enteredOtp,
      );

      if (!mounted) return;
      setState(() => _isStarting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job started successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isStarting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      controller.dispose();
    }
  }

  void _openChat(ProviderJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatPage(
          args: ChatPageArgs(
            jobId: job.id,
            jobTitle: job.serviceName,
            otherUserId: job.customerId,
            otherUserName: job.customerName,
            otherUserRole: ChatParticipantRole.customer,
            currentUserRole: ChatParticipantRole.provider,
            otherUserAvatar: job.customerPhoto,
            otherUserPhone: job.customerPhone,
            serviceIcon: job.serviceIconData,
          ),
        ),
      ),
    );
  }

  Future<void> _completeJob() async {
    if (_job == null) return;
    setState(() => _isCompleting = true);
    try {
      await _jobService.updateJobStatus(_job!.id, JobStatus.completed);
      if (mounted) {
        setState(() => _isCompleting = false);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job marked as completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCompleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error completing job: $e')),
      );
    }
  }
}

class _SlideToAction extends StatefulWidget {
  final String labelEnabled;
  final String labelDisabled;
  final bool enabled;
  final bool loading;
  final Future<void> Function() onCompleted;

  const _SlideToAction({
    required this.labelEnabled,
    required this.labelDisabled,
    required this.enabled,
    required this.loading,
    required this.onCompleted,
  });

  @override
  State<_SlideToAction> createState() => _SlideToActionState();
}

class _SlideToActionState extends State<_SlideToAction> {
  double _dragValue = 0.0;
  bool _isSubmitting = false;

  static const double _maxWidth = 320.0;
  static const double _handleSize = 56.0;

  @override
  void didUpdateWidget(covariant _SlideToAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && oldWidget.enabled) {
      // If it becomes disabled (e.g., moved away), reset the slider.
      setState(() => _dragValue = 0.0);
    }
    if (widget.loading && !oldWidget.loading) {
      // When entering loading, freeze handle at end.
      setState(() => _dragValue = 1.0);
    }
    if (!widget.loading && oldWidget.loading) {
      // When leaving loading, reset.
      setState(() => _dragValue = 0.0);
    }
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!widget.enabled || widget.loading || _isSubmitting) return;
    final double delta = details.primaryDelta! / (_maxWidth - _handleSize);
    setState(() {
      _dragValue = (_dragValue + delta).clamp(0.0, 1.0);
    });
  }

  Future<void> _onDragEnd(DragEndDetails details) async {
    if (!widget.enabled || widget.loading || _isSubmitting) return;

    if (_dragValue < 0.9) {
      setState(() => _dragValue = 0.0);
      return;
    }

    setState(() {
      _dragValue = 1.0;
      _isSubmitting = true;
    });
    try {
      await widget.onCompleted();
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _dragValue = 0.0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.enabled && !widget.loading && !_isSubmitting;
    final Color activeColor = DesignTokens.primary;

    return SizedBox(
      width: double.infinity,
      child: Center(
        child: Container(
          width: _maxWidth,
          height: 64,
          decoration: BoxDecoration(
            color: enabled ? activeColor.withValues(alpha: 0.10) : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: enabled ? activeColor.withValues(alpha: 0.55) : Colors.grey.shade400,
              width: 1,
            ),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Center(
                child: Text(
                  enabled ? widget.labelEnabled : widget.labelDisabled,
                  style: DesignTokens.labelLarge.copyWith(
                    color: enabled ? activeColor : Colors.grey.shade600,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              if (widget.loading || _isSubmitting)
                const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              Positioned(
                left: _dragValue * (_maxWidth - _handleSize - 8),
                child: GestureDetector(
                  onHorizontalDragUpdate: _onDragUpdate,
                  onHorizontalDragEnd: _onDragEnd,
                  child: Container(
                    width: _handleSize,
                    height: _handleSize,
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: enabled ? activeColor : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.20),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Icon(
                      Icons.chevron_right,
                      color: enabled ? Colors.white : Colors.grey.shade700,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
