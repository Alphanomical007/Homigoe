import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../../home/domain/models/provider_job.dart';

/// Service for managing job-related Firestore operations
class JobFirestoreService {
  static final JobFirestoreService _instance = JobFirestoreService._internal();
  factory JobFirestoreService() => _instance;
  JobFirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Collection reference for bookings
  CollectionReference get _bookingsCollection => _firestore.collection('bookings');

  /// Update job status in Firestore
  Future<void> updateJobStatus(String jobId, JobStatus status) async {
    try {
      final updateData = {
        'status': _statusToString(status),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add completion timestamp for completed jobs
      if (status == JobStatus.completed) {
        updateData['completedAt'] = FieldValue.serverTimestamp();
      }

      await _bookingsCollection.doc(jobId).update(updateData);

      // If job is completed, trigger customer notification
      if (status == JobStatus.completed) {
        await _triggerCustomerRatingNotification(jobId);
      }
    } catch (e) {
      throw Exception('Failed to update job status: $e');
    }
  }

  /// Get job by ID from Firestore
  Future<ProviderJob?> getJobById(String jobId) async {
    try {
      final doc = await _bookingsCollection.doc(jobId).get();
      if (doc.exists) {
        return ProviderJob.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get job: $e');
    }
  }

  /// Get all jobs for a provider
  Stream<List<ProviderJob>> getProviderJobs(String providerId) {
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .orderBy('scheduledDate', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // Ensure the document ID is included
        return ProviderJob.fromJson(data);
      }).toList();
    });
  }

  /// Get upcoming jobs for a provider
  Stream<List<ProviderJob>> getUpcomingJobs(String providerId) {
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .where('status', whereIn: ['pending', 'confirmed', 'inProgress'])
        .orderBy('scheduledDate', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return ProviderJob.fromJson(data);
      }).toList();
    });
  }

  /// Get completed jobs for a provider
  Stream<List<ProviderJob>> getCompletedJobs(String providerId) {
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .where('status', isEqualTo: 'completed')
        .orderBy('completedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return ProviderJob.fromJson(data);
      }).toList();
    });
  }

  /// Create a new job booking
  Future<String> createJob(ProviderJob job) async {
    try {
      final docRef = await _bookingsCollection.add(job.toJson());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create job: $e');
    }
  }

  /// Update job details
  Future<void> updateJob(String jobId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _bookingsCollection.doc(jobId).update(updates);
    } catch (e) {
      throw Exception('Failed to update job: $e');
    }
  }

  /// Cancel a job
  Future<void> cancelJob(String jobId, String reason) async {
    try {
      await _bookingsCollection.doc(jobId).update({
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
        'cancellationReason': reason,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to cancel job: $e');
    }
  }

  /// Trigger customer rating notification when job is completed
  Future<void> _triggerCustomerRatingNotification(String jobId) async {
    try {
      // Get job details to get customer ID
      final jobDoc = await _bookingsCollection.doc(jobId).get();
      if (!jobDoc.exists) return;

      final jobData = jobDoc.data() as Map<String, dynamic>;
      final customerId = jobData['customerId'] as String?;

      if (customerId == null) return;

      // Create a notification document for the customer
      await _firestore.collection('notifications').add({
        'userId': customerId,
        'type': 'job_completed',
        'title': 'Job Completed - Rate Your Service',
        'message': 'Your service has been completed. Please rate your experience.',
        'jobId': jobId,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
        'action': 'rate_service',
      });

      // You can also trigger push notifications here
      // using Firebase Cloud Messaging or a cloud function
    } catch (e) {
      // Log error but don't throw - notification failure shouldn't block job completion
      debugPrint('Failed to trigger customer notification: $e');
    }
  }

  /// Convert JobStatus enum to string
  String _statusToString(JobStatus status) {
    switch (status) {
      case JobStatus.pending:
        return 'pending';
      case JobStatus.confirmed:
        return 'confirmed';
      case JobStatus.inProgress:
        return 'inProgress';
      case JobStatus.completed:
        return 'completed';
      case JobStatus.cancelled:
        return 'cancelled';
    }
  }


}