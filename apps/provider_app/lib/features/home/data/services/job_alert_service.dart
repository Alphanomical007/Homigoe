import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/models/provider_job.dart';
import '../../presentation/widgets/job_alert_bottom_sheet.dart' as alert;

/// Service to manage job alerts and notifications for providers
class JobAlertService {
  static final JobAlertService _instance = JobAlertService._internal();
  factory JobAlertService() => _instance;
  JobAlertService._internal();

  final StreamController<ProviderJob> _jobAlertController = StreamController<ProviderJob>.broadcast();
  final List<ProviderJob> _pendingJobs = [];
  
  BuildContext? _currentContext;
  bool _isShowingAlert = false;

  /// Stream of incoming job alerts
  Stream<ProviderJob> get jobAlerts => _jobAlertController.stream;

  /// Initialize the service with the current context
  void initialize(BuildContext context) {
    _currentContext = context;
  }

  /// Dispose of resources
  void dispose() {
    _jobAlertController.close();
  }

  /// Show a new job alert
  Future<void> showNewJobAlert(ProviderJob job) async {
    if (_currentContext == null) {
      debugPrint('JobAlertService: Context not initialized');
      return;
    }

    // Add to pending jobs
    _pendingJobs.add(job);
    
    // Emit the job alert event
    _jobAlertController.add(job);

    // Show the alert if not already showing one
    if (!_isShowingAlert) {
      await _displayJobAlert(job);
    }
  }

  /// Display the job alert bottom sheet
  Future<void> _displayJobAlert(ProviderJob job) async {
    if (_currentContext == null || _isShowingAlert) return;

    _isShowingAlert = true;

    try {
      final result = await alert.showJobAlert(
        context: _currentContext!,
        job: job,
        autoRejectDuration: const Duration(seconds: 30),
        onAccept: () => _handleJobAccepted(job),
        onReject: () => _handleJobRejected(job),
      );

      // Handle the result
      if (result == 'accepted') {
        // Job already handled in onAccept callback
        debugPrint('Job accepted via result: ${job.id}');
      } else {
        // Job already handled in onReject callback
        debugPrint('Job rejected via result: ${job.id}');
      }
    } catch (e) {
      debugPrint('Error showing job alert: $e');
    } finally {
      _isShowingAlert = false;
      _pendingJobs.remove(job);
      
      // Show next pending job if any
      if (_pendingJobs.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 500));
        await _displayJobAlert(_pendingJobs.first);
      }
    }
  }

  /// Handle job acceptance
  void _handleJobAccepted(ProviderJob job) {
    debugPrint('Job accepted: ${job.id}');
    // TODO: Implement job acceptance logic
    // - Update job status to accepted
    // - Notify backend
    // - Add to provider's schedule
    // - Send confirmation to customer
  }

  /// Handle job rejection
  void _handleJobRejected(ProviderJob job) {
    debugPrint('Job rejected: ${job.id}');
    // TODO: Implement job rejection logic
    // - Update job status to rejected
    // - Notify backend
    // - Offer job to next available provider
    // - Log rejection reason
  }

  /// Simulate receiving a new job (for demo purposes)
  void simulateNewJob() {
    final demoJob = ProviderJob(
      id: 'job_${DateTime.now().millisecondsSinceEpoch}',
      customerId: 'customer_demo',
      customerName: 'Sarah Johnson',
      customerPhone: '+91 98765 43210',
      customerPhoto: 'https://i.pravatar.cc/150?img=5',
      serviceName: 'AC Repair',
      serviceDescription: 'AC not cooling properly, needs inspection and repair',
      serviceIcon: 'ac',
      scheduledDate: DateTime.now().add(const Duration(hours: 2)),
      timeSlot: '2:00 PM - 3:00 PM',
      address: '123, MG Road, Brigade Gateway, Bangalore, Karnataka 560025',
      price: 1200.0,
      status: JobStatus.pending,
      instructions: 'Please call before arriving. Parking available in basement.',
      createdAt: DateTime.now(),
    );

    showNewJobAlert(demoJob);
  }

  /// Clear all pending jobs
  void clearPendingJobs() {
    _pendingJobs.clear();
  }

  /// Get count of pending jobs
  int get pendingJobsCount => _pendingJobs.length;

  /// Check if currently showing an alert
  bool get isShowingAlert => _isShowingAlert;
}

/// Extension to easily access JobAlertService
extension JobAlertServiceExtension on BuildContext {
  JobAlertService get jobAlertService => JobAlertService();
}