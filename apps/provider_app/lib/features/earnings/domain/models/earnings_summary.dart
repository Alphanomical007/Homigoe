/// Daily earnings summary
class DailyEarnings {
  final DateTime date;
  final double amount;
  final int jobsCompleted;
  final double averageJobValue;

  const DailyEarnings({
    required this.date,
    required this.amount,
    required this.jobsCompleted,
    required this.averageJobValue,
  });

  /// Get formatted date string
  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final day = date.day;
    final month = months[date.month - 1];
    final year = date.year;
    
    return '$day $month $year';
  }

  /// Get formatted amount
  String get formattedAmount => '₹${amount.toStringAsFixed(0)}';

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'amount': amount,
      'jobsCompleted': jobsCompleted,
      'averageJobValue': averageJobValue,
    };
  }

  /// Create from JSON
  factory DailyEarnings.fromJson(Map<String, dynamic> json) {
    return DailyEarnings(
      date: DateTime.parse(json['date']),
      amount: (json['amount'] ?? 0.0).toDouble(),
      jobsCompleted: json['jobsCompleted'] ?? 0,
      averageJobValue: (json['averageJobValue'] ?? 0.0).toDouble(),
    );
  }
}

/// Provider earnings summary
class EarningsSummary {
  final double todayEarnings;
  final double weekEarnings;
  final double monthEarnings;
  final int todayJobs;
  final int weekJobs;
  final int monthJobs;
  final List<DailyEarnings> recentEarnings;

  const EarningsSummary({
    required this.todayEarnings,
    required this.weekEarnings,
    required this.monthEarnings,
    required this.todayJobs,
    required this.weekJobs,
    required this.monthJobs,
    required this.recentEarnings,
  });

  /// Get formatted today's earnings
  String get formattedTodayEarnings => '₹${todayEarnings.toStringAsFixed(0)}';

  /// Get formatted week earnings
  String get formattedWeekEarnings => '₹${weekEarnings.toStringAsFixed(0)}';

  /// Get formatted month earnings
  String get formattedMonthEarnings => '₹${monthEarnings.toStringAsFixed(0)}';

  /// Calculate average earning per job today
  double get averageEarningToday {
    if (todayJobs == 0) return 0.0;
    return todayEarnings / todayJobs;
  }

  /// Get formatted average earning today
  String get formattedAverageEarningToday => '₹${averageEarningToday.toStringAsFixed(0)}';

  /// Create copy with updated values
  EarningsSummary copyWith({
    double? todayEarnings,
    double? weekEarnings,
    double? monthEarnings,
    int? todayJobs,
    int? weekJobs,
    int? monthJobs,
    List<DailyEarnings>? recentEarnings,
  }) {
    return EarningsSummary(
      todayEarnings: todayEarnings ?? this.todayEarnings,
      weekEarnings: weekEarnings ?? this.weekEarnings,
      monthEarnings: monthEarnings ?? this.monthEarnings,
      todayJobs: todayJobs ?? this.todayJobs,
      weekJobs: weekJobs ?? this.weekJobs,
      monthJobs: monthJobs ?? this.monthJobs,
      recentEarnings: recentEarnings ?? this.recentEarnings,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'todayEarnings': todayEarnings,
      'weekEarnings': weekEarnings,
      'monthEarnings': monthEarnings,
      'todayJobs': todayJobs,
      'weekJobs': weekJobs,
      'monthJobs': monthJobs,
      'recentEarnings': recentEarnings.map((e) => e.toJson()).toList(),
    };
  }

  /// Create from JSON
  factory EarningsSummary.fromJson(Map<String, dynamic> json) {
    return EarningsSummary(
      todayEarnings: (json['todayEarnings'] ?? 0.0).toDouble(),
      weekEarnings: (json['weekEarnings'] ?? 0.0).toDouble(),
      monthEarnings: (json['monthEarnings'] ?? 0.0).toDouble(),
      todayJobs: json['todayJobs'] ?? 0,
      weekJobs: json['weekJobs'] ?? 0,
      monthJobs: json['monthJobs'] ?? 0,
      recentEarnings: (json['recentEarnings'] as List<dynamic>?)
          ?.map((e) => DailyEarnings.fromJson(e))
          .toList() ?? [],
    );
  }
}

/// Demo earnings summary for testing
EarningsSummary get demoEarningsSummary => EarningsSummary(
  todayEarnings: 1200.0,
  weekEarnings: 8500.0,
  monthEarnings: 35000.0,
  todayJobs: 3,
  weekJobs: 21,
  monthJobs: 87,
  recentEarnings: [
    DailyEarnings(
      date: DateTime.now(),
      amount: 1200.0,
      jobsCompleted: 3,
      averageJobValue: 400.0,
    ),
    DailyEarnings(
      date: DateTime.now().subtract(const Duration(days: 1)),
      amount: 800.0,
      jobsCompleted: 2,
      averageJobValue: 400.0,
    ),
    DailyEarnings(
      date: DateTime.now().subtract(const Duration(days: 2)),
      amount: 1500.0,
      jobsCompleted: 4,
      averageJobValue: 375.0,
    ),
  ],
);
