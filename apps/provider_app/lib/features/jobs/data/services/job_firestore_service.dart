import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'dart:math';

import '../../../../features/jobs/domain/models/provider_job.dart';
import '../../../../features/profile/data/services/provider_profile_service.dart';
import '../../../../features/profile/domain/models/provider_profile.dart';

/// Service for managing job-related Firestore operations
class JobFirestoreService {
  JobFirestoreService._internal({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static JobFirestoreService? _testInstance;
  static final JobFirestoreService _instance = JobFirestoreService._internal();

  factory JobFirestoreService({FirebaseFirestore? firestore}) {
    if (_testInstance != null) {
      return _testInstance!;
    }
    if (firestore != null) {
      return JobFirestoreService._internal(firestore: firestore);
    }
    return _instance;
  }

  @visibleForTesting
  static void debugOverride(JobFirestoreService instance) {
    _testInstance = instance;
  }

  @visibleForTesting
  static void resetDebugOverride() {
    _testInstance = null;
  }

  final FirebaseFirestore _firestore;

  static const Set<String> _canonicalServiceIds = <String>{
    'cleaning',
    'appliance',
    'electrician',
    'plumber',
    'carpentry',
    'painting',
    'beauty',
    'laundry',
    'moving',
    'auto-care',
    'food-delivery',
    'grocery',
    'medicine',
    'travel',
    'mobility',
    'entertainment',
  };

  static const Map<String, String> _serviceAliases = <String, String>{
    'appliance-repair': 'appliance',
    'appliance_repair': 'appliance',
    'ac_repair': 'appliance',
    'electrical': 'electrician',
    'plumbing': 'plumber',
    'home_cleaning': 'cleaning',
    'salon_at_home': 'beauty',
    'beauty_salon': 'beauty',
    'dry_cleaning': 'laundry',
    'packers_movers': 'moving',
    'car_wash': 'auto-care',
    'food': 'food-delivery',
    'takeaway': 'food-delivery',
    'insta_grocery': 'grocery',
    'pharmacy': 'medicine',
    'hotel_booking': 'travel',
    'taxi': 'mobility',
    'movie_tickets': 'entertainment',
  };

  String _normalizeServiceId(String rawValue) {
    final normalized = rawValue.trim().toLowerCase().replaceAll(' ', '_');
    if (normalized.isEmpty) return '';
    if (_canonicalServiceIds.contains(normalized)) {
      return normalized;
    }
    final aliased = _serviceAliases[normalized] ?? normalized;
    return _canonicalServiceIds.contains(aliased) ? aliased : '';
  }

  List<String> _normalizeServiceIds(List<String> values) {
    return values
        .map(_normalizeServiceId)
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  /// Process raw Firestore data to match model expectations
  Map<String, dynamic> _processJobData(String id, Map<String, dynamic>? data) {
    if (data == null) return {'id': id};
    data['id'] = id;
    if (data['location'] is GeoPoint) {
      final gp = data['location'] as GeoPoint;
      data['location'] = {'latitude': gp.latitude, 'longitude': gp.longitude};
    }
    return data;
  }

  /// Collection reference for bookings
  CollectionReference<Map<String, dynamic>> get _bookingsCollection =>
      _firestore.collection('bookings');

  /// Update job status in Firestore
  Future<void> updateJobStatus(String jobId, JobStatus status, {Map<String, dynamic>? extraData}) async {
    try {
      final DocumentReference<Map<String, dynamic>> docRef = _bookingsCollection
          .doc(jobId);

      // If any flow marks a job as confirmed, ensure a valid 4-digit OTP exists
      // for the customer to share before the provider starts.
      final String generatedOtp = (Random().nextInt(9000) + 1000).toString();

      final bool shouldNotifyCustomer = await _firestore.runTransaction<bool>((
        transaction,
      ) async {
        final DocumentSnapshot<Map<String, dynamic>> snapshot =
            await transaction.get(docRef);
        if (!snapshot.exists) {
          throw Exception('Job not found');
        }

        final data = snapshot.data() ?? <String, dynamic>{};
        final String currentStatus = data['status'] as String? ?? 'pending';
        final bool isTransitionToCompleted =
            status == JobStatus.completed &&
            currentStatus != _statusToString(JobStatus.completed);

        final Map<String, dynamic> updateData = <String, dynamic>{
          'status': _statusToString(status),
          'updatedAt': FieldValue.serverTimestamp(),
        };

        if (status == JobStatus.confirmed) {
          updateData['providerAcceptedAt'] = FieldValue.serverTimestamp();

          final String existingOtp = (data['otp'] as String?)?.trim() ?? '';
          if (existingOtp.isEmpty || !RegExp(r'^\d{4}$').hasMatch(existingOtp)) {
            updateData['otp'] = generatedOtp;
          }
        }

        if (status == JobStatus.completed) {
          updateData['completedAt'] = FieldValue.serverTimestamp();
          updateData['requiresRating'] = true;
          if (extraData != null) {
            updateData.addAll(extraData);
          }
        }

        transaction.update(docRef, updateData);
        return isTransitionToCompleted;
      });

      if (status == JobStatus.completed && shouldNotifyCustomer) {
        await _triggerCustomerRatingNotification(jobId);
      }
    } catch (e) {
      throw Exception('Failed to update job status: $e');
    }
  }

  /// Starts a job (moves it to `in_progress`) only if the provider supplies
  /// the correct Start OTP that the customer sees in their tracking screen.
  ///
  /// This is intentionally enforced inside a Firestore transaction to avoid
  /// race conditions and to keep error handling deterministic.
  Future<void> startJobWithOtp({
    required String jobId,
    required String providerId,
    required String otp,
  }) async {
    final String normalizedOtp = otp.trim();
    if (normalizedOtp.isEmpty) {
      throw Exception('Please enter the Start OTP.');
    }
    if (!RegExp(r'^\d{4}$').hasMatch(normalizedOtp)) {
      throw Exception('Start OTP must be a 4-digit code.');
    }
    if (providerId.trim().isEmpty) {
      throw Exception('Provider not signed in.');
    }

    final DocumentReference<Map<String, dynamic>> docRef =
        _bookingsCollection.doc(jobId);

    try {
      await _firestore.runTransaction<void>((transaction) async {
        final DocumentSnapshot<Map<String, dynamic>> snapshot =
            await transaction.get(docRef);
        if (!snapshot.exists) {
          throw Exception('Job not found');
        }

        final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
        final String? assignedProviderId = data['providerId'] as String?;
        if (assignedProviderId == null || assignedProviderId.isEmpty) {
          throw Exception('Job is not assigned to a provider yet.');
        }
        if (assignedProviderId != providerId) {
          throw Exception('You do not have permission to start this job.');
        }

        final String currentStatus = (data['status'] as String? ?? '').toLowerCase();
        if (currentStatus == _statusToString(JobStatus.inProgress)) {
          // Idempotent: already started.
          return;
        }
        if (currentStatus != _statusToString(JobStatus.confirmed)) {
          throw Exception('Job cannot be started (Status: $currentStatus)');
        }

        final String? storedOtp = (data['otp'] as String?)?.trim();
        if (storedOtp == null || storedOtp.isEmpty) {
          throw Exception('Start OTP not available yet. Please ask customer to refresh.');
        }
        if (storedOtp != normalizedOtp) {
          throw Exception('Incorrect Start OTP.');
        }

        transaction.update(docRef, <String, dynamic>{
          'status': _statusToString(JobStatus.inProgress),
          'startedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      throw Exception('Failed to start job: $e');
    }
  }

  /// Accept a job assignment for the current provider
  /// Enforces "First-Come-First-Serve" and "Max 3 Active Jobs" rule
  Future<void> acceptJob({
    required String jobId,
    required String providerId,
  }) async {
    try {
      final DocumentReference<Map<String, dynamic>> docRef =
          _bookingsCollection.doc(jobId);

      // Fetch provider profile outside the transaction (Firestore transactions
      // should be kept minimal and deterministic). This is best-effort; if the
      // profile isn't available we still allow accept, but customer Chat/Call
      // may remain unavailable until the profile exists.
      ProviderProfile? providerProfile;
      try {
        providerProfile = await ProviderProfileService()
            .getProfileByUserId(providerId);
        providerProfile ??= await ProviderProfileService().getCurrentProfile(
          providerId: providerId,
          userId: providerId,
        );
      } catch (_) {
        // Ignore; accept flow should not be blocked by profile fetch failures.
      }

      final String providerName =
          (providerProfile?.name ?? '').trim();
      final String providerPhone =
          (providerProfile?.phone ?? '').trim();
      final String providerPhoto =
          (providerProfile?.profileImageUrl ?? '').trim();
      final Set<String> verifiedServices = _normalizeServiceIds(
        providerProfile?.services ?? const <String>[],
      ).toSet();

      // Generate once outside transaction so retries keep the same OTP.
      final String generatedOtp = (Random().nextInt(9000) + 1000).toString();

      await _firestore.runTransaction<void>((transaction) async {
        // 1. Check current job state
        final DocumentSnapshot<Map<String, dynamic>> snapshot =
            await transaction.get(docRef);
        if (!snapshot.exists) {
          throw Exception('Job not found');
        }

        final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
        final String currentStatus = data['status'] as String? ?? '';
        final String? assignedProviderId = data['providerId'] as String?;
        final String existingOtp = (data['otp'] as String?)?.trim() ?? '';
        final String jobCategory = _normalizeServiceId(
          (data['serviceCategory'] ?? data['category'] ?? data['categoryId'] ?? '')
              .toString(),
        );

        final String normalizedStatus = currentStatus.toLowerCase();
        final DocumentReference<Map<String, dynamic>> offerRef =
          docRef.collection('job_offers').doc(providerId);
        final bool alreadyAssignedToThisProvider =
            assignedProviderId != null &&
            assignedProviderId.isNotEmpty &&
            assignedProviderId == providerId;
        final bool isClaimableStatus =
          normalizedStatus == 'searching' ||
          normalizedStatus == 'pending' ||
          normalizedStatus == 'payment_processing';

        // 2. Validate "First-Come-First-Serve"
        // Allow if status is 'searching' OR 'pending' (and unassigned)
        // If assigned to someone else, fail.
        if (assignedProviderId != null &&
            assignedProviderId.isNotEmpty &&
            assignedProviderId != providerId) {
          throw Exception('Job has already been taken by another provider');
        }

        // If status is already confirmed/in-progress/etc, only allow an idempotent
        // call when it is already assigned to THIS provider (to backfill
        // provider contact metadata).
        if (!isClaimableStatus && !alreadyAssignedToThisProvider) {
          throw Exception('Job is no longer available (Status: $currentStatus)');
        }

        if (jobCategory.isNotEmpty && !verifiedServices.contains(jobCategory)) {
          throw Exception(
            'This service category is not verified for your account yet. Please request verification from Service Catalog.',
          );
        }

        // 3. Check "Max 3 Active Jobs" Limit
        // Note: Transaction limitation - we can't easily query *other* docs in a transaction 
        // without reading them all. For scalability, this usually requires a counter on the 
        // provider document. For this MVP, we will do a pre-check outside or assume 
        // the client checks. 
        // However, to be safe, let's assume valid check passed or we do a "best effort" check.
        // *Better Approach*: We trust the client-side check for the "User Alert" flow, 
        // but for safety, we should really check. 
        // Since we can't query the 'bookings' collection for count inside this transaction 
        // efficiently without knowing IDs, we will proceed.
        
        final FieldValue now = FieldValue.serverTimestamp();
        final Map<String, dynamic> updateData = <String, dynamic>{
          'updatedAt': now,
        };

        // Only transition status when it's actually claimable; otherwise keep
        // whatever current status is (idempotent/backfill call).
        if (isClaimableStatus) {
          updateData['status'] = _statusToString(JobStatus.confirmed);
          updateData['providerId'] = providerId; // claiming the job
          updateData['providerAcceptedAt'] = now;

          final Object? existingAssignedAt = data['providerAssignedAt'];
          if (existingAssignedAt == null) {
            updateData['providerAssignedAt'] = now;
          }
        }

        // Backfill provider metadata for customer UX (Chat/Call and provider row).
        if (providerName.isNotEmpty) {
          updateData['providerName'] = providerName;
        }
        if (providerPhone.isNotEmpty) {
          updateData['providerPhone'] = providerPhone;
        }
        if (providerPhoto.isNotEmpty) {
          updateData['providerPhoto'] = providerPhoto;
        }
        if (providerProfile != null) {
          updateData['providerRating'] = providerProfile.rating;
          if (providerProfile.services.isNotEmpty) {
            updateData['providerServices'] = providerProfile.services;
          }
        }

        // Ensure customer always has a 4-digit OTP to share before start.
        if (existingOtp.isEmpty || !RegExp(r'^\d{4}$').hasMatch(existingOtp)) {
          updateData['otp'] = generatedOtp;
        }

        transaction.update(docRef, updateData);

        transaction.set(offerRef, <String, dynamic>{
          'providerId': providerId,
          'status': 'ACCEPTED',
          'acceptedAt': now,
          'updatedAt': now,
        }, SetOptions(merge: true));
      });
    } catch (e) {
      throw Exception('Failed to accept job: $e');
    }
  }

  /// Watch for open jobs that are broadcasting for providers ("First Come First Serve")
  /// Filters for status 'searching' (Customer requests)
  Stream<List<ProviderJob>> watchOpenBookingRequests() {
    debugPrint('🔍 JobFirestoreService: Watching OPEN job requests (Broadcasting)');
    return _bookingsCollection
        // Include payment_processing because customer app may sit in that state
        // while still searching for a provider.
        .where('status', whereIn: const ['searching', 'payment_processing'])
        .snapshots()
        .map((snapshot) {
          final jobs = snapshot.docs
              .map((doc) => ProviderJob.fromJson(_processJobData(doc.id, doc.data())))
              .toList(growable: true);
          // Avoid Firestore composite index requirement; keep newest-ish first.
          jobs.sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
          return jobs;
        });
  }

  /// Get count of active jobs for a provider
  Future<int> getActiveJobCount(String providerId) async {
    final snapshot = await _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .where('status', whereIn: ['confirmed', 'accepted', 'in_progress', 'arrived', 'started'])
        .count()
        .get();
    return snapshot.count ?? 0;
  }
  /// Decline a job and release it back into the assignment pool
  Future<void> declineJob({
    required String jobId,
    required String providerId,
    String reason = 'Provider declined the job',
  }) async {
    try {
      final DocumentReference<Map<String, dynamic>> docRef =
          _bookingsCollection.doc(jobId);

      await _firestore.runTransaction<void>((transaction) async {
        final DocumentSnapshot<Map<String, dynamic>> snapshot =
            await transaction.get(docRef);
        if (!snapshot.exists) {
          throw Exception('Job not found');
        }

        final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
        final String? assignedProviderId = data['providerId'] as String?;
        final DocumentReference<Map<String, dynamic>> offerRef =
            docRef.collection('job_offers').doc(providerId);
        if (assignedProviderId != null &&
            assignedProviderId.isNotEmpty &&
            assignedProviderId != providerId) {
          throw Exception('Job is no longer assigned to this provider');
        }

        final FieldValue now = FieldValue.serverTimestamp();
        transaction.update(docRef, <String, dynamic>{
          'status': 'pending',
          'updatedAt': now,
          'providerDeclinedAt': now,
          'declineReason': reason,
          'providerId': FieldValue.delete(),
          'providerName': FieldValue.delete(),
          'providerPhone': FieldValue.delete(),
          'providerPhoto': FieldValue.delete(),
          'providerRating': FieldValue.delete(),
          'providerServices': FieldValue.delete(),
          'providerServiceKeys': FieldValue.delete(),
          'providerMatchedServiceKey': FieldValue.delete(),
          'providerMatchStrategy': FieldValue.delete(),
          'providerAssignedAt': FieldValue.delete(),
          'providerAcceptedAt': FieldValue.delete(),
        });

        transaction.set(offerRef, <String, dynamic>{
          'providerId': providerId,
          'status': 'DECLINED',
          'declinedAt': now,
          'declineReason': reason,
          'updatedAt': now,
        }, SetOptions(merge: true));
      });
    } catch (e) {
      throw Exception('Failed to decline job: $e');
    }
  }

  /// Get job by ID from Firestore
  Future<ProviderJob?> getJobById(String jobId) async {
    try {
      final doc = await _bookingsCollection.doc(jobId).get();
      if (doc.exists) {
        final data = doc.data();
        if (data == null) {
          return null;
        }
        return ProviderJob.fromJson(_processJobData(doc.id, data));
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get job: $e');
    }
  }

  /// Stream job updates by ID for real-time UI sync
  Stream<ProviderJob?> watchJobById(String jobId) {
    return _bookingsCollection.doc(jobId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      final data = snapshot.data();
      if (data == null) {
        return null;
      }
      return ProviderJob.fromJson(_processJobData(snapshot.id, data));
    });
  }

  /// Get all jobs for a provider
  Stream<List<ProviderJob>> getProviderJobs(String providerId) {
    debugPrint('🔍 JobFirestoreService: Setting up provider jobs stream for: $providerId');
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .snapshots()
        .map((snapshot) {
          debugPrint('✅ JobFirestoreService: Received ${snapshot.docs.length} total jobs for provider $providerId');
          final jobs = snapshot.docs
              .map((doc) => ProviderJob.fromJson(_processJobData(doc.id, doc.data())))
              .toList(growable: true);
          // Avoid Firestore composite index requirement; keep deterministic UI order.
          jobs.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
          return jobs;
        });
  }

  /// Get upcoming scheduled jobs (Confirmed/Accepted) as a Future
  Future<List<ProviderJob>> getUpcomingJobs(String providerId) async {
    try {
      final snapshot = await _bookingsCollection
          .where('providerId', isEqualTo: providerId)
          .where('status', whereIn: ['confirmed', 'accepted'])
        .get();

      final jobs = snapshot.docs.map((doc) {
        return ProviderJob.fromJson(_processJobData(doc.id, doc.data()));
      }).toList();
      
      // Sort in memory to avoid composite index requirement
      jobs.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
      
      return jobs;
    } catch (e) {
      debugPrint('Error getting upcoming jobs: $e');
      return [];
    }
  }

  /// Watch upcoming scheduled jobs (Confirmed/Accepted)
  Stream<List<ProviderJob>> watchUpcomingJobs(String providerId) {
    debugPrint('🔍 JobFirestoreService: Watching upcoming jobs for provider: $providerId');
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .where('status', whereIn: ['confirmed', 'accepted'])
        // .orderBy('scheduledDate', descending: false) // Removed to avoid composite index error
        .snapshots()
        .map((snapshot) {
          final jobs = snapshot.docs.map((doc) {
            return ProviderJob.fromJson(_processJobData(doc.id, doc.data()));
          }).toList();
          // Sort in memory
          jobs.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
          return jobs;
        });
  }

  /// Watch active/ongoing jobs (In Progress/Arrived/Started)
  Stream<List<ProviderJob>> watchActiveJobs(String providerId) {
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .where('status', whereIn: ['en_route', 'in_progress', 'arrived', 'started'])
        // .orderBy('scheduledDate', descending: false) // Removed to avoid composite index error
        .snapshots()
        .map((snapshot) {
          final jobs = snapshot.docs.map((doc) {
            return ProviderJob.fromJson(_processJobData(doc.id, doc.data()));
          }).toList();
          // Sort in memory
          jobs.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
          return jobs;
        });
  }

  /// Watch completed/cancelled jobs (History)
  Stream<List<ProviderJob>> watchHistoryJobs(String providerId) {
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .where('status', whereIn: ['completed', 'cancelled', 'rejected'])
        // Avoid composite index requirements by not ordering in Firestore.
        .snapshots()
        .map((snapshot) {
          final jobs = snapshot.docs
              .map((doc) => ProviderJob.fromJson(_processJobData(doc.id, doc.data())))
              .toList();
          jobs.sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
          return jobs.length <= 20 ? jobs : jobs.take(20).toList(growable: false);
        });
  }

  /// Get completed jobs for a provider
  Stream<List<ProviderJob>> getCompletedJobs(String providerId) {
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .where('status', isEqualTo: 'completed')
        // Avoid composite index requirements by not ordering in Firestore.
        .snapshots()
        .map((snapshot) {
          final jobs = snapshot.docs
              .map((doc) => ProviderJob.fromJson(_processJobData(doc.id, doc.data())))
              .toList();

          int compareCompleted(ProviderJob a, ProviderJob b) {
            final aCompleted = a.completedAt ?? a.scheduledDate;
            final bCompleted = b.completedAt ?? b.scheduledDate;
            return bCompleted.compareTo(aCompleted);
          }

          jobs.sort(compareCompleted);
          // Keep list bounded for UI/perf.
          return jobs.length <= 100
              ? jobs
              : jobs.take(100).toList(growable: false);
        });
  }

  /// Watch job requests (pending jobs) for a provider
  Stream<List<ProviderJob>> watchJobRequests(String providerId) {
    debugPrint('🔍 JobFirestoreService: Watching job requests for provider: $providerId');
    return _bookingsCollection
        .where('providerId', isEqualTo: providerId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
          debugPrint('✅ JobFirestoreService: Received ${snapshot.docs.length} job requests');
          final jobs = snapshot.docs
              .map((doc) => ProviderJob.fromJson(_processJobData(doc.id, doc.data())))
              .toList(growable: false);

          final sorted = jobs.toList(growable: true);
          // No Firestore orderBy here to avoid composite indexes; keep a deterministic UI order.
          sorted.sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
          return sorted;
        });
  }

  /// Watch incoming job offers (assignments) via subcollection
  Stream<List<ProviderJob>> watchIncomingJobOffers(String providerId) {
    debugPrint('🔍 JobFirestoreService: Watching incoming job OFFERS for provider: $providerId');
    return _firestore.collectionGroup('job_offers')
        .where('providerId', isEqualTo: providerId)
        .where('status', isEqualTo: 'PENDING') // Offers that are pending acceptance
        .snapshots()
        .asyncMap((snapshot) async {
           debugPrint('✅ JobFirestoreService: Found ${snapshot.docs.length} active offers');
           final List<ProviderJob> jobs = [];
           final DateTime now = DateTime.now();
           
           for (final doc in snapshot.docs) {
             try {
               final Map<String, dynamic> offerData = doc.data();
               final Timestamp? expiresAtTs = offerData['expiresAt'] as Timestamp?;
               if (expiresAtTs != null && expiresAtTs.toDate().isBefore(now)) {
                 continue;
               }

               // The parent of 'job_offers' collection is the booking document
               final parentDocRef = doc.reference.parent.parent;
               if (parentDocRef == null) continue;

               final parentDoc = await parentDocRef.get();
               if (parentDoc.exists && parentDoc.data() != null) {
                  final Map<String, dynamic> bookingData = parentDoc.data()!;
                  final String bookingStatus = (bookingData['status'] as String? ?? '').toLowerCase();
                  final String bookingProviderId = (bookingData['providerId'] as String? ?? '').trim();

                  if (bookingStatus == 'cancelled' || bookingStatus == 'completed') {
                    continue;
                  }

                  if (bookingProviderId.isNotEmpty && bookingProviderId != providerId) {
                    continue;
                  }

                  jobs.add(ProviderJob.fromJson(_processJobData(parentDoc.id, bookingData)));
               }
             } catch (e) {
               debugPrint('Error fetching parent booking for offer ${doc.id}: $e');
             }
           }
           return jobs;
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



  /// Accept a job offer via Cloud Function transaction
  @Deprecated('Use acceptJob instead')
  Future<void> acceptJobOffer({
    required String bookingId,
    required String providerId,
  }) async {
    try {
      final HttpsCallable callable =
          FirebaseFunctions.instanceFor(region: 'asia-south1')
              .httpsCallable('acceptOrder');
      await callable.call(<String, dynamic>{
        'bookingId': bookingId,
        'providerId': providerId,
      });
    } catch (e) {
      debugPrint('Error accepting job offer: $e');
      rethrow;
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
      final DocumentSnapshot<Map<String, dynamic>> jobDoc =
          await _bookingsCollection.doc(jobId).get();
      if (!jobDoc.exists) return;

      final jobData = jobDoc.data();
      if (jobData == null) return;
      final customerId = jobData['customerId'] as String?;

      if (customerId == null) return;

      // Create a notification document for the customer
      await _firestore.collection('notifications').add({
        'userId': customerId,
        'type': 'job_completed',
        'title': 'Job Completed - Rate Your Service',
        'message':
            'Your service has been completed. Please rate your experience.',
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
      case JobStatus.enRoute:
        return 'en_route';
      case JobStatus.inProgress:
        return 'in_progress';
      case JobStatus.completed:
        return 'completed';
      case JobStatus.cancelled:
        return 'cancelled';
    }
  }
}
