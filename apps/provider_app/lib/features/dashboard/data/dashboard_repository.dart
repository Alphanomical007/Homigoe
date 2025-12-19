import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/models/dashboard_stats.dart';
import '../domain/models/job_request.dart';

/// Abstraction layer for reading dashboard-centric provider data from Firestore.
class DashboardRepository {
  DashboardRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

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

  /// Listen to the provider's active job queue ordered by schedule.
  Stream<List<JobRequest>> watchJobQueue(String providerId) async* {
    if (providerId.isEmpty) {
      yield const <JobRequest>[];
      return;
    }

    await for (final QuerySnapshot<Map<String, dynamic>> snapshot
        in _firestore
            .collection('bookings')
            .where('providerId', isEqualTo: providerId)
            .snapshots()) {
      try {
        yield _mapToJobs(snapshot.docs);
      } catch (error, stackTrace) {
        debugPrint('DashboardRepository.watchJobQueue: $error\n$stackTrace');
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

    final DateTime now = DateTime.now();
    final DateTime startOfToday = DateTime(now.year, now.month, now.day);
    final DateTime endOfToday = startOfToday.add(const Duration(days: 1));
    final DateTime startOfWeek = startOfToday.subtract(const Duration(days: 6));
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

    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in docs) {
      final Map<String, dynamic> data = doc.data();
      final String status = (data['status'] as String? ?? '').toLowerCase();
      if (status != 'completed') {
        continue;
      }

      final DateTime completedAt = _parseTimestamp(
        data['completedAt'] ?? data['scheduledDate'] ?? data['updatedAt'],
        fallback: startOfToday,
      );
      final double total = _parsePrice(data['pricing']);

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
      responseRate: 0.95, // Mocked for now
    );
  }

  List<JobRequest> _mapToJobs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final DateTime now = DateTime.now();
    final List<JobRequest> jobs = <JobRequest>[];

    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in docs) {
      final Map<String, dynamic> data = doc.data();
      final String statusRaw = (data['status'] as String? ?? '').toLowerCase();
      if (!_isQueueStatus(statusRaw)) {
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
          amount: _parsePrice(data['pricing']),
          status: _mapJobStatus(statusRaw),
          customerPhone: data['customerPhone'] as String?,
          serviceDescription:
              data['serviceDescription'] as String? ?? data['service']?['description'] as String?,
          instructions: data['instructions'] as String? ??
              data['specialInstructions'] as String?,
          currency:
              (data['pricing']?['currency'] as String?)?.toUpperCase() ?? 'USD',
        ),
      );
    }

    jobs.sort((JobRequest a, JobRequest b) => a.scheduledAt.compareTo(b.scheduledAt));
    return jobs.take(10).toList(growable: false);
  }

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

  bool _isQueueStatus(String status) {
    final String normalised = status.replaceAll('_', '');
    return normalised == 'pending' ||
        normalised == 'confirmed' ||
        normalised == 'accepted' ||
        normalised == 'inprogress';
  }

  JobStatus _mapJobStatus(String status) {
    final String normalised = status.replaceAll('_', '');
    switch (normalised) {
      case 'pending':
        return JobStatus.pending;
      case 'confirmed':
      case 'accepted':
        return JobStatus.accepted;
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
