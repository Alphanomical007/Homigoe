import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:action_helpers/action_helpers.dart'; 
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/buttons/secondary_button.dart';
import '../../../home/domain/models/provider_job.dart';
import '../widgets/job_completion_dialog.dart';
import '../../data/services/job_firestore_service.dart';
import '../../../chat/domain/models/chat_message.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import 'package:provider_app/features/location/presentation/providers/location_provider.dart';

/// Active job details screen with mark as complete functionality
class ActiveJobDetailsScreen extends ConsumerStatefulWidget {
  final ProviderJob job;

  const ActiveJobDetailsScreen({
    super.key,
    required this.job,
  });

  @override
  ConsumerState<ActiveJobDetailsScreen> createState() => _ActiveJobDetailsScreenState();
}

class _ActiveJobDetailsScreenState extends ConsumerState<ActiveJobDetailsScreen> {
  bool _isUpdatingStatus = false;
  final JobFirestoreService _jobService = JobFirestoreService();
  late ProviderJob _currentJob;
  StreamSubscription<ProviderJob?>? _jobSubscription;

  @override
  void initState() {
    super.initState();
    _currentJob = widget.job;
    _subscribeToJobUpdates();
    
    // Auto-start tracking only if job is already in progress
    if (widget.job.status == JobStatus.inProgress) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
         ref.read(locationProvider.notifier).startTracking();
      });
    }
  }

  @override
  void dispose() {
    _jobSubscription?.cancel();
    // Actually, if they navigate back to list, we probably want it to keep running?
    // For Phase 5, let's keep it simple: Stop on dispose.
    // Re-reading plan: "Stop tracking when job is completed".
    // Better approach: Stop on dispose.
    
    // Using a microtask to avoid modifying provider in dispose if conceivable
    // ref.read(locationProvider.notifier).stopTracking(); 
    // Riverpod providers with autoDispose would handle this, but ours is kept alive.
    // Let's explicitly stop it.
    
    // Safety check for mounted not needed for provider reading usually, but good practice
    // ref.read... might throw if container is disposed.
    
    super.dispose();
  }

  void _subscribeToJobUpdates() {
    _jobSubscription?.cancel();
    _jobSubscription = _jobService.watchJobById(widget.job.id).listen((job) {
      if (!mounted || job == null) {
        return;
      }
      setState(() {
        _currentJob = job;
      });
      
      // Stop tracking if job is completed
      if (job.status == JobStatus.completed) {
         ref.read(locationProvider.notifier).stopTracking();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProviderJob job = _currentJob;
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        elevation: 0,
        title: Text(
          'Job Details',
          style: DesignTokens.headlineSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _handleCallCustomer,
            icon: const Icon(Icons.phone_outlined),
            tooltip: 'Call Customer',
          ),
          IconButton(
            onPressed: _handleChatWithCustomer,
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Chat with Customer',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildJobHeader(),
                    const SizedBox(height: 24),
                    _buildCustomerInfo(),
                    const SizedBox(height: 24),
                    _buildJobDetails(),
                    const SizedBox(height: 24),
                    _buildLocationInfo(),
                    if (job.instructions != null) ...[
                      const SizedBox(height: 24),
                      _buildInstructions(),
                    ],
                  ],
                ),
              ),
            ),
            // Mark as Complete Button - Fixed at bottom
            if (job.status == JobStatus.inProgress ||
                job.status == JobStatus.confirmed)
            if (job.status == JobStatus.inProgress ||
                job.status == JobStatus.confirmed)
              _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  /// Build job header with status and price
  Widget _buildJobHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _currentJob.serviceIconData,
                  color: DesignTokens.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentJob.serviceName,
                      style: DesignTokens.headlineSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currentJob.serviceDescription,
                      style: DesignTokens.bodyMedium.copyWith(
                        color: DesignTokens.textMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _currentJob.statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _currentJob.statusText,
                  style: DesignTokens.labelSmall.copyWith(
                    color: _currentJob.statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                _currentJob.formattedPrice,
                style: DesignTokens.titleLarge.copyWith(
                  color: DesignTokens.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build customer information section
  Widget _buildCustomerInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer Information',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
        backgroundImage: _currentJob.customerPhoto != null
          ? NetworkImage(_currentJob.customerPhoto!)
                    : null,
        child: _currentJob.customerPhoto == null
                    ? Icon(
                        Icons.person,
                        color: DesignTokens.primary,
                        size: 28,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentJob.customerName,
                      style: DesignTokens.labelLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 16,
                          color: DesignTokens.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _currentJob.customerPhone,
                          style: DesignTokens.bodyMedium.copyWith(
                            color: DesignTokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build job timing details
  Widget _buildJobDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Job Schedule',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date',
                      style: DesignTokens.labelSmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _currentJob.formattedDate,
                      style: DesignTokens.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.access_time_outlined,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time Slot',
                      style: DesignTokens.labelSmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _currentJob.timeSlot,
                      style: DesignTokens.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build location information section
  Widget _buildLocationInfo() {
    final locationState = ref.watch(locationProvider);
    final providerPosition = locationState.lastPosition;
    final hasCoordinates = _currentJob.latitude != null && _currentJob.longitude != null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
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
                style: DesignTokens.titleLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (hasCoordinates)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.gps_fixed, size: 12, color: Colors.green),
                      const SizedBox(width: 4),
                      Text(
                        'Precise Location',
                        style: DesignTokens.labelSmall.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _currentJob.address,
                  style: DesignTokens.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (hasCoordinates) ...[
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: latlong.LatLng(
                        _currentJob.latitude!, 
                        _currentJob.longitude!,
                      ),
                      initialZoom: 13.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.homigoe.provider',
                      ),
                      // Polyline Layer (Route)
                      if (providerPosition != null)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: [
                                latlong.LatLng(providerPosition.latitude, providerPosition.longitude),
                                latlong.LatLng(_currentJob.latitude!, _currentJob.longitude!),
                              ],
                              color: DesignTokens.primary,
                              strokeWidth: 4.0,
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: [
                          // Customer Location
                          Marker(
                            point: latlong.LatLng(
                              _currentJob.latitude!, 
                              _currentJob.longitude!,
                            ),
                            width: 80,
                            height: 80,
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                          // Provider Location (Live)
                          if (providerPosition != null)
                            Marker(
                              point: latlong.LatLng(
                                providerPosition.latitude, 
                                providerPosition.longitude,
                              ),
                              width: 60,
                              height: 60,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.directions_car,
                                  color: Colors.blue,
                                  size: 30,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      color: Colors.white.withValues(alpha: 0.7),
                      child: const Text(
                        '© OpenStreetMap contributors',
                        style: TextStyle(fontSize: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          SizedBox(
            width: double.infinity,
            child: SecondaryButton(
              label: 'Navigate to Location',
              icon: Icons.navigation,
              onPressed: _handleOpenInMaps,
            ),
          ),
        ],
      ),
    );
  }

  /// Build instructions section if available
  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Special Instructions',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DesignTokens.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: DesignTokens.secondary.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              _currentJob.instructions!,
              style: DesignTokens.bodyMedium.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build the prominent "Mark as Complete" button
  /// Build action buttons (Start Job or Mark as Complete)
  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        border: Border(
          top: BorderSide(
            color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: SafeArea(
        child: _currentJob.status == JobStatus.confirmed
            ? PrimaryButton(
                label: 'Start Job',
                onPressed: _handleStartJob,
                loading: _isUpdatingStatus,
              )
            : PrimaryButton(
                label: 'Mark Job as Complete',
                onPressed: _handleMarkAsComplete,
                loading: _isUpdatingStatus,
              ),
      ),
    );
  }

  /// Handle start job action
  Future<void> _handleStartJob() async {
    // Optional: Date check warning if too early?
    // For MVP, just allow starting.
    setState(() => _isUpdatingStatus = true);

    try {
      await _jobService.updateJobStatus(
        _currentJob.id,
        JobStatus.inProgress,
      );
      
      // Start location tracking
      ref.read(locationProvider.notifier).startTracking();

      if (mounted) {
        setState(() => _isUpdatingStatus = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job started! Location tracking is active.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting job: $e')),
        );
      }
    }
  }

  /// Handle mark as complete action  /// Handle mark as complete
  Future<void> _handleMarkAsComplete() async {
    final result = await showDialog<dynamic>(
      context: context,
      builder: (ctx) => JobCompletionDialog(job: _currentJob),
    );

    if (result != null && result is JobCompletionResult) {
      final extraData = <String, dynamic>{};
      if (result.beforePhotoUrl != null) {
        extraData['beforePhotoUrl'] = result.beforePhotoUrl;
      }
      if (result.afterPhotoUrl != null) {
        extraData['afterPhotoUrl'] = result.afterPhotoUrl;
      }
      await _updateJobStatusToCompleted(extraData: extraData.isEmpty ? null : extraData);
    } else if (result == true) {
       // Fallback for backward compatibility if dialog returns boolean
       await _updateJobStatusToCompleted();
    }
  }

  /// Update job status to completed in Firestore
  Future<void> _updateJobStatusToCompleted({Map<String, dynamic>? extraData}) async {
    setState(() => _isUpdatingStatus = true);

    try {
      await _jobService.updateJobStatus(
        _currentJob.id,
        JobStatus.completed,
        extraData: extraData,
      );
      
      if (mounted) {
        Navigator.pop(context); // Return to dashboard
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job marked as completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error completing job: $e');
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  /// Handle call customer action
  Future<void> _handleCallCustomer() async {
    await ActionHelpers.makePhoneCall(context, _currentJob.customerPhone);
  }

  /// Handle chat with customer action
  void _handleChatWithCustomer() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatPage(
          args: ChatPageArgs(
            jobId: _currentJob.id,
            jobTitle: _currentJob.serviceName,
            otherUserId: _currentJob.customerId,
            otherUserName: _currentJob.customerName,
            otherUserRole: ChatParticipantRole.customer,
            currentUserRole: ChatParticipantRole.provider,
            otherUserAvatar: _currentJob.customerPhoto,
            otherUserPhone: _currentJob.customerPhone,
            serviceIcon: _currentJob.serviceIconData,
          ),
        ),
      ),
    );
  }

  /// Handle open in maps action
  Future<void> _handleOpenInMaps() async {
    if (_currentJob.latitude != null && _currentJob.longitude != null) {
      // Use coordinates for precise navigation
      final url = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${_currentJob.latitude},${_currentJob.longitude}'
      );
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to address
        if (mounted) {
          await ActionHelpers.openMap(context, _currentJob.address);
        }
      }
    } else {
      await ActionHelpers.openMap(context, _currentJob.address);
    }
  }
}
