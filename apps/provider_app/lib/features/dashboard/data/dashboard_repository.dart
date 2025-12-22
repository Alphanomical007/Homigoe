import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/models/completed_earning_entry.dart';
import '../domain/models/dashboard_stats.dart';
import '../domain/models/job_request.dart';
import '../domain/models/provider_incentive.dart';
import '../domain/models/provider_rate_card.dart';

/// Abstraction layer for reading dashboard-centric provider data from Firestore.
class DashboardRepository {
  DashboardRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Read active incentives. This is intentionally global (not provider-scoped)
  /// until we introduce city/category/provider targeting.
  Stream<List<ProviderIncentive>> watchActiveIncentives() async* {
    await for (final QuerySnapshot<Map<String, dynamic>> snapshot in _firestore
        .collection('provider_incentives')
        .where('isActive', isEqualTo: true)
        .snapshots()) {
      try {
        final List<ProviderIncentive> incentives = snapshot.docs
            .map((doc) => ProviderIncentive.fromDoc(doc))
            .toList(growable: false);

        final List<ProviderIncentive> sorted = incentives.toList(growable: true)
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        yield List<ProviderIncentive>.unmodifiable(sorted);
      } catch (error, stackTrace) {
        debugPrint('DashboardRepository.watchActiveIncentives: $error\n$stackTrace');
        yield const <ProviderIncentive>[];
      }
    }
  }

  /// Read the current rate card configuration.
  Stream<ProviderRateCard?> watchRateCard() async* {
    await for (final DocumentSnapshot<Map<String, dynamic>> snapshot in _firestore
        .collection('provider_rate_cards')
        .doc('current')
        .snapshots()) {
      try {
        if (!snapshot.exists) {
          yield null;
          continue;
        }
        yield ProviderRateCard.fromDoc(snapshot);
      } catch (error, stackTrace) {
        debugPrint('DashboardRepository.watchRateCard: $error\n$stackTrace');
        yield null;
      }
    }
  }

  /// Listen to aggregate statistics for a provider in near real-time.
  Stream<DashboardStats> watchDashboardStats(String providerId) async* {
    if (providerId.isEmpty) {
      yield DashboardStats.empty();
      return;
    }

    await for (final QuerySnapshot<Map<String, dynamic>> snapshot
        in _firestore
            .collection('bookings')
            .where('providerId', isEqualTo: providerId)
            .snapshots()) {
      try {
        yield _mapToStats(snapshot.docs);
      } catch (error, stackTrace) {
        debugPrint(
          'DashboardRepository.watchDashboardStats: $error\n$stackTrace',
        );
        yield DashboardStats.empty();
      }
    }
  }

  /// Streams completed booking earnings entries for a provider.
  ///
  /// This intentionally reuses the same bookings query as dashboard stats and
  /// filters in memory to avoid introducing new composite index requirements.
  Stream<List<CompletedEarningEntry>> watchCompletedEarnings(
    String providerId,
  ) async* {
    if (providerId.isEmpty) {
      yield const <CompletedEarningEntry>[];
      return;
    }

    await for (final QuerySnapshot<Map<String, dynamic>> snapshot in _firestore
        .collection('bookings')
        .where('providerId', isEqualTo: providerId)
        .snapshots()) {
      try {
        final DateTime now = DateTime.now();
        final List<CompletedEarningEntry> entries = <CompletedEarningEntry>[];

        for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
          final Map<String, dynamic> data = doc.data();
          final String status = (data['status'] as String? ?? '').toLowerCase();
          if (status != 'completed') {
            continue;
          }

          final DateTime completedAt = _parseTimestamp(
            data['completedAt'] ?? data['scheduledDate'] ?? data['updatedAt'],
            fallback: now,
          );
          final double amount = _parsePrice(_pricingSource(data));
          final int durationMinutes = _inferWorkDurationMinutes(
            data,
            completedAt: completedAt,
          );

          entries.add(
            CompletedEarningEntry(
              completedAt: completedAt,
              amount: amount,
              durationMinutes: durationMinutes,
            ),
          );
        }

        yield List<CompletedEarningEntry>.unmodifiable(entries);
      } catch (error, stackTrace) {
        debugPrint('DashboardRepository.watchCompletedEarnings: $error\n$stackTrace');
        yield const <CompletedEarningEntry>[];
      }
    }
  }

  /// Listen to the provider's active job queue (IN_PROGRESS only).
  Stream<List<JobRequest>> watchActiveJobs(String providerId) async* {
    if (providerId.isEmpty) {
      yield const <JobRequest>[];
      return;
    }

    await for (final QuerySnapshot<Map<String, dynamic>> snapshot
        in _firestore
            .collection('bookings')
            .where('providerId', isEqualTo: providerId)
            // Ideally we should filter by status in Firestore to save bandwidth,
            // but the existing pattern fetches all. We'll stick to memory filter for now
            // to avoid index creation requirements if not essential yet.
            // Actually, adding .where('status', isEqualTo: 'in_progress') would be better
            // but let's just filter for now to minimize risk.
            .snapshots()) {
      try {
        yield _mapToActiveJobs(snapshot.docs);
      } catch (error, stackTrace) {
        debugPrint('DashboardRepository.watchActiveJobs: $error\n$stackTrace');
        yield const <JobRequest>[];
      }
    }
  }

  DashboardStats _mapToStats(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) {
      return DashboardStats.empty();
    }

    // ... (rest of stats mapping logic is fine, it uses completed)
    // I need to make sure I don't delete _mapToStats start.
    // The replace tool requires me to match content.
    // I will replace watchJobQueue and _mapToJobs usage.

    final DateTime now = DateTime.now();
    final DateTime startOfToday = DateTime(now.year, now.month, now.day);
    final DateTime endOfToday = startOfToday.add(const Duration(days: 1));
    final DateTime startOfWeek = startOfToday.subtract(
      Duration(days: startOfToday.weekday - DateTime.monday),
    );
    final DateTime startOfPreviousWeek = startOfWeek.subtract(const Duration(days: 7));
    final DateTime startOfMonth = startOfToday.subtract(const Duration(days: 29));

    final List<double> dailyTotals = List<double>.filled(7, 0);
    double weeklyTotal = 0;
    double previousWeeklyTotal = 0;
    double monthlyTotal = 0;
    double allTimeTotal = 0;
    double todayTotal = 0;
    int todayJobs = 0;
    int weeklyJobs = 0;
    int previousWeeklyJobs = 0;
    int completedJobs = 0;
    double ratingAccumulator = 0;
    int ratingCount = 0;

    int totalRequests = 0;
    int respondedRequests = 0;

    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in docs) {
      final Map<String, dynamic> data = doc.data();
      final String status = (data['status'] as String? ?? '').toLowerCase();

      // Response-rate is computed across all bookings for the provider.
      // Treat clearly "unresponded" states as pending; everything else is a response.
      totalRequests++;
      final String statusKey = status.replaceAll('_', '').replaceAll(' ', '');
      final bool isPending = statusKey.isEmpty ||
          statusKey == 'pending' ||
          statusKey == 'requested' ||
          statusKey == 'open' ||
          statusKey == 'new';
      if (!isPending) {
        respondedRequests++;
      }

      if (status != 'completed') {
        continue;
      }

      final DateTime completedAt = _parseTimestamp(
        data['completedAt'] ?? data['scheduledDate'] ?? data['updatedAt'],
        fallback: startOfToday,
      );
      final double total = _parsePrice(_pricingSource(data));

      allTimeTotal += total;
      completedJobs++;

      if (_withinRange(completedAt, startOfToday, endOfToday)) {
        todayTotal += total;
        todayJobs++;
      }

      if (!_isBefore(completedAt, startOfWeek)) {
        weeklyTotal += total;
        weeklyJobs++;
        final int dayIndex = completedAt.difference(startOfWeek).inDays;
        if (dayIndex >= 0 && dayIndex < dailyTotals.length) {
          dailyTotals[dayIndex] += total;
        }
      } else if (!_isBefore(completedAt, startOfPreviousWeek) &&
          completedAt.isBefore(startOfWeek)) {
        previousWeeklyTotal += total;
        previousWeeklyJobs++;
      }

      if (!_isBefore(completedAt, startOfMonth)) {
        monthlyTotal += total;
      }

      final double? rating = _readRating(data);
      if (rating != null) {
        ratingAccumulator += rating;
        ratingCount++;
      }
    }

    final double weeklyGrowth = _growthPercent(weeklyTotal, previousWeeklyTotal);
    final double jobGrowth = _growthPercent(
      weeklyJobs.toDouble(),
      previousWeeklyJobs.toDouble(),
    );

    final double responseRate = totalRequests == 0
        ? 0
        : (respondedRequests / totalRequests).clamp(0.0, 1.0);

    return DashboardStats(
      weeklyEarnings: weeklyTotal,
      weeklyGrowth: weeklyGrowth,
      dailyEarnings: List<double>.unmodifiable(dailyTotals),
      earningsToday: todayTotal,
      monthlyEarnings: monthlyTotal,
      allTimeEarnings: allTimeTotal,
      jobsCompleted: completedJobs,
      currentRating:
          ratingCount > 0 ? ratingAccumulator / ratingCount : 0.0,
      earningsTrend: weeklyGrowth,
      jobsTrend: jobGrowth,
      jobsCompletedToday: todayJobs,
      responseRate: responseRate,
    );
  }

  List<JobRequest> _mapToActiveJobs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final DateTime now = DateTime.now();
    final List<JobRequest> jobs = <JobRequest>[];

    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in docs) {
      final Map<String, dynamic> data = doc.data();
      final String statusRaw = (data['status'] as String? ?? '').toLowerCase();
      if (!_isActiveStatus(statusRaw)) {
        continue;
      }

      final DateTime scheduledAt = _parseTimestamp(
        data['scheduledDate'] ?? data['scheduledAt'] ?? data['createdAt'],
        fallback: now,
      );

      jobs.add(
        JobRequest(
          id: doc.id,
          serviceName:
              data['serviceName'] as String? ?? data['service']?['name'] as String? ?? 'Service',
          customerName: data['customerName'] as String? ?? 'Customer',
          address: _formatAddress(data['address']),
          scheduledAt: scheduledAt,
          amount: _parsePrice(_pricingSource(data)),
          status: _mapJobStatus(statusRaw),
          customerPhone: data['customerPhone'] as String?,
          serviceDescription:
              data['serviceDescription'] as String? ?? data['service']?['description'] as String?,
          instructions: data['instructions'] as String? ??
              data['specialInstructions'] as String?,
          currency:
              (data['pricing']?['currency'] as String?)?.toUpperCase() ?? 'USD',
          customerId: data['customerId'] as String? ?? data['userId'] as String? ?? 'Unknown',
          serviceId: data['serviceId'] as String? ?? data['service']?['id'] as String?,
          serviceIcon: data['serviceIcon'] as String? ?? 
              data['icon'] as String? ?? 
              data['service']?['icon'] as String?,
          latitude: (data['latitude'] as num?)?.toDouble() ?? 
              (data['address'] is Map ? (data['address']['latitude'] as num?)?.toDouble() : null),
          longitude: (data['longitude'] as num?)?.toDouble() ?? 
              (data['address'] is Map ? (data['address']['longitude'] as num?)?.toDouble() : null),
        ),
      );
    }

    jobs.sort((JobRequest a, JobRequest b) => a.scheduledAt.compareTo(b.scheduledAt));
    return jobs.take(10).toList(growable: false);
  }

  // ... (helpers)

  DateTime _parseTimestamp(
    dynamic value, {
    required DateTime fallback,
  }) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? fallback;
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    return fallback;
  }

  dynamic _pricingSource(Map<String, dynamic> data) {
    // Backends vary: sometimes `pricing` is a map, sometimes it's a flat `price`.
    // Prefer richer structures first.
    return data['pricing'] ??
        data['price'] ??
        data['amount'] ??
        data['totalAmount'] ??
        data['total'] ??
        data['totalPrice'] ??
        data['servicePrice'];
  }

  double _parsePrice(dynamic pricing) {
    if (pricing is Map<String, dynamic>) {
      final dynamic total = pricing['total'] ??
          pricing['totalWithTax'] ??
          pricing['subtotal'] ??
          pricing['amount'] ??
          pricing['price'];
      return _parseNumeric(total);
    }
    return _parseNumeric(pricing);
  }

  double _parseNumeric(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? 0;
    }
    return 0;
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }

  int _inferWorkDurationMinutes(
    Map<String, dynamic> data, {
    required DateTime completedAt,
  }) {
    // Prefer explicit job timing if present.
    final dynamic startedRaw = data['startedAt'] ??
        data['jobStartedAt'] ??
        data['startAt'] ??
        data['startTime'];
    if (startedRaw != null) {
      final DateTime startedAt = _parseTimestamp(
        startedRaw,
        fallback: completedAt,
      );
      final int minutes = completedAt.difference(startedAt).inMinutes;
      if (minutes > 0 && minutes <= 24 * 60) {
        return minutes;
      }
    }

    // Fall back to estimated/service duration fields.
    final List<dynamic> candidates = <dynamic>[
      data['durationMinutes'],
      data['estimatedDurationMinutes'],
      data['serviceDurationMinutes'],
      (data['service'] is Map ? (data['service']['durationMinutes']) : null),
      (data['service'] is Map
          ? (data['service']['estimatedDurationMinutes'])
          : null),
      (data['serviceOffering'] is Map
          ? (data['serviceOffering']['durationMinutes'])
          : null),
    ];

    for (final dynamic raw in candidates) {
      final int minutes = _parseInt(raw);
      if (minutes > 0 && minutes <= 24 * 60) {
        return minutes;
      }
    }

    return 0;
  }

  double? _readRating(Map<String, dynamic> data) {
    final dynamic direct = data['rating'];
    if (direct != null) {
      final double parsed = _parseNumeric(direct);
      if (parsed > 0) {
        return parsed;
      }
    }
    final dynamic review = data['review'];
    if (review is Map<String, dynamic>) {
      final dynamic rating = review['rating'];
      final double parsed = _parseNumeric(rating);
      if (parsed > 0) {
        return parsed;
      }
    }
    return null;
  }

  bool _isActiveStatus(String status) {
    final String normalised = status.replaceAll('_', '').toLowerCase();
    return normalised == 'inprogress' || 
           normalised == 'active' || 
           normalised == 'started' ||
           normalised == 'onway' ||
           normalised == 'confirmed'; // Confirmed jobs are also technically active until started
  }

  JobStatus _mapJobStatus(String status) {
    final String normalised = status.replaceAll('_', '').toLowerCase();
    switch (normalised) {
      case 'pending':
        return JobStatus.pending;
      case 'confirmed':
      case 'accepted':
        return JobStatus.confirmed; // Use confirmed status if available, else accepted
      case 'onway':
      case 'started':
      case 'active':
      case 'inprogress':
        return JobStatus.inProgress;
      case 'completed':
        return JobStatus.completed;
      case 'cancelled':
      case 'canceled':
        return JobStatus.cancelled;
      default:
        return JobStatus.pending;
    }
  }

  String _formatAddress(dynamic raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
    if (raw is Map<String, dynamic>) {
      final List<String> segments = <String>[];
      for (final String key in <String>['street', 'city', 'state', 'zipCode', 'country']) {
        final dynamic value = raw[key];
        if (value is String && value.trim().isNotEmpty) {
          segments.add(value.trim());
        }
      }
      if (segments.isNotEmpty) {
        return segments.join(', ');
      }
    }
    return '—';
  }

  bool _withinRange(DateTime value, DateTime startInclusive, DateTime endExclusive) {
    return !value.isBefore(startInclusive) && value.isBefore(endExclusive);
  }

  bool _isBefore(DateTime value, DateTime anchor) => value.isBefore(anchor);

  double _growthPercent(double current, double previous) {
    if (previous <= 0) {
      return current > 0 ? 100 : 0;
    }
    return ((current - previous) / previous) * 100;
  }
}
