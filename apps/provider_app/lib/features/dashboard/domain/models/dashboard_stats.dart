import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_stats.freezed.dart';
part 'dashboard_stats.g.dart';

/// Statistics for the provider dashboard
@freezed
class DashboardStats with _$DashboardStats {
  const factory DashboardStats({
    required double weeklyEarnings,
    required double weeklyGrowth,
    required List<double> dailyEarnings,
    required double earningsToday,
    required double monthlyEarnings,
    required double allTimeEarnings,
    required int jobsCompleted,
    required double currentRating,
    required double earningsTrend,
    required double jobsTrend,
    required int jobsCompletedToday,
    required double responseRate,
  }) = _DashboardStats;

  factory DashboardStats.fromJson(Map<String, dynamic> json) =>
      _$DashboardStatsFromJson(json);

  /// Empty stats for initial state
  factory DashboardStats.empty() => const DashboardStats(
        weeklyEarnings: 0,
        weeklyGrowth: 0,
        dailyEarnings: [0, 0, 0, 0, 0, 0, 0],
        earningsToday: 0,
    monthlyEarnings: 0,
    allTimeEarnings: 0,
        jobsCompleted: 0,
        currentRating: 0,
        earningsTrend: 0,
        jobsTrend: 0,
        jobsCompletedToday: 0,
        responseRate: 0,
      );
}
