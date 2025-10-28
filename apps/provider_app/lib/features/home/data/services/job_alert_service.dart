import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:provider_app/features/jobs/data/services/job_firestore_service.dart';

import '../../domain/models/provider_job.dart';
import '../../presentation/widgets/job_alert_bottom_sheet.dart' as alert;
import '../../../../shared/notifications/push_notification_service.dart';

/// Service to manage job alerts and notifications for providers.
class JobAlertService {
  JobAlertService._internal();

  static final JobAlertService _instance = JobAlertService._internal();
  factory JobAlertService() => _instance;

  final StreamController<ProviderJob> _jobAlertController = StreamController<ProviderJob>.broadcast();
  final List<ProviderJob> _pendingJobs = <ProviderJob>[];
  final Set<String> _seenJobIds = <String>{};
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final JobFirestoreService _jobFirestoreService = JobFirestoreService();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _jobSubscription;

  BuildContext? _currentContext;
  bool _isShowingAlert = false;
  bool _hasSeededInitialSnapshot = false;
  String? _activeProviderId;

  /// Stream of incoming job alerts for listeners.
  Stream<ProviderJob> get jobAlerts => _jobAlertController.stream;

  /// Initialize the alert service for the logged-in provider.
  Future<void> initialize({required BuildContext context, required String providerId}) async {
    _currentContext = context;

    if (providerId.isEmpty) {
      debugPrint('JobAlertService: providerId missing, skipping subscription');
      return;
    }

    if (_activeProviderId != providerId) {
      await _jobSubscription?.cancel();
      _jobSubscription = null;
      _activeProviderId = providerId;
      _seenJobIds.clear();
      _pendingJobs.clear();
      _hasSeededInitialSnapshot = false;
    }

    PushNotificationService.instance.updateActiveProvider(providerId);

    _jobSubscription ??= _firestore
        .collection('bookings')
        .where('providerId', isEqualTo: providerId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .listen(_handleSnapshot, onError: (Object error, StackTrace stack) {
      debugPrint('JobAlertService: Firestore stream error - $error');
      debugPrintStack(stackTrace: stack);
    });
  }

  /// Release resources when the service is not needed.
  void dispose() {
    _jobSubscription?.cancel();
    _jobSubscription = null;
    _currentContext = null;
    _pendingJobs.clear();
    _isShowingAlert = false;
    _hasSeededInitialSnapshot = false;
  }

  void detachContext() {
    _currentContext = null;
  }

  Future<void> showNewJobAlert(ProviderJob job) async {
    final BuildContext? context = _currentContext;
    if (context == null) {
      debugPrint('JobAlertService: Context not initialized');
      return;
    }

    _pendingJobs.add(job);
    _jobAlertController.add(job);

    if (_isShowingAlert) {
      return;
    }

    await _displayJobAlert(job);
  }

  Future<void> _displayJobAlert(ProviderJob job) async {
    final BuildContext? context = _currentContext;
    if (context == null || _isShowingAlert) {
      return;
    }

    _isShowingAlert = true;

    try {
      final String? result = await alert.showJobAlert(
        context: context,
        job: job,
        autoRejectDuration: const Duration(seconds: 30),
        onAccept: () => _handleJobAccepted(job),
        onReject: () => _handleJobRejected(job),
      );

      if (result == 'accepted') {
        debugPrint('Job accepted via result: ${job.id}');
      } else {
        debugPrint('Job rejected via result: ${job.id}');
      }
    } catch (error, stackTrace) {
      debugPrint('JobAlertService: Error showing job alert - $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isShowingAlert = false;
      _pendingJobs.remove(job);

      if (_pendingJobs.isNotEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        await _displayJobAlert(_pendingJobs.first);
      }
    }
  }

  void _handleSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    if (!_hasSeededInitialSnapshot) {
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
        final ProviderJob? job = _mapDocToJob(doc);
        if (job != null) {
          _seenJobIds.add(job.id);
        }
      }
      _hasSeededInitialSnapshot = true;
      return;
    }

    for (final DocumentChange<Map<String, dynamic>> change in snapshot.docChanges) {
      final ProviderJob? job = _mapDocToJob(change.doc);
      if (job == null) {
        continue;
      }

      switch (change.type) {
        case DocumentChangeType.added:
          if (_seenJobIds.add(job.id)) {
            unawaited(showNewJobAlert(job));
          }
          break;
        case DocumentChangeType.modified:
          if (job.status != JobStatus.pending) {
            _pendingJobs.removeWhere((ProviderJob existing) => existing.id == job.id);
            _seenJobIds.remove(job.id);
          }
          break;
        case DocumentChangeType.removed:
          _pendingJobs.removeWhere((ProviderJob existing) => existing.id == job.id);
          _seenJobIds.remove(job.id);
          break;
      }
    }
  }

  ProviderJob? _mapDocToJob(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic>? data = doc.data();
    if (data == null) {
      return null;
    }
    final Map<String, dynamic> payload = Map<String, dynamic>.from(data);
    payload['id'] = doc.id;
    try {
      return ProviderJob.fromJson(payload);
    } catch (error, stackTrace) {
      debugPrint('JobAlertService: Failed to parse job ${doc.id} - $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  Future<void> _handleJobAccepted(ProviderJob job) async {
    debugPrint('Job accepted: ${job.id}');
    try {
      await _jobFirestoreService.updateJobStatus(job.id, JobStatus.confirmed);
    } catch (error, stackTrace) {
      debugPrint('JobAlertService: Failed to confirm job ${job.id} - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _handleJobRejected(ProviderJob job) async {
    debugPrint('Job rejected: ${job.id}');
    try {
      await _jobFirestoreService.updateJobStatus(job.id, JobStatus.cancelled);
    } catch (error, stackTrace) {
      debugPrint('JobAlertService: Failed to reject job ${job.id} - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void clearPendingJobs() => _pendingJobs.clear();

  int get pendingJobsCount => _pendingJobs.length;

  bool get isShowingAlert => _isShowingAlert;
}

extension JobAlertServiceExtension on BuildContext {
  JobAlertService get jobAlertService => JobAlertService();
}