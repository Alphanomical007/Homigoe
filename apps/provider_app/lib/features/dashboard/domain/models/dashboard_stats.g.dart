// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DashboardStatsImpl _$$DashboardStatsImplFromJson(Map<String, dynamic> json) =>
    _$DashboardStatsImpl(
      weeklyEarnings: (json['weeklyEarnings'] as num).toDouble(),
      weeklyGrowth: (json['weeklyGrowth'] as num).toDouble(),
      dailyEarnings: (json['dailyEarnings'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      earningsToday: (json['earningsToday'] as num).toDouble(),
      monthlyEarnings: (json['monthlyEarnings'] as num).toDouble(),
      allTimeEarnings: (json['allTimeEarnings'] as num).toDouble(),
      jobsCompleted: (json['jobsCompleted'] as num).toInt(),
      currentRating: (json['currentRating'] as num).toDouble(),
      earningsTrend: (json['earningsTrend'] as num).toDouble(),
      jobsTrend: (json['jobsTrend'] as num).toDouble(),
      jobsCompletedToday: (json['jobsCompletedToday'] as num).toInt(),
      responseRate: (json['responseRate'] as num).toDouble(),
    );

Map<String, dynamic> _$$DashboardStatsImplToJson(
        _$DashboardStatsImpl instance) =>
    <String, dynamic>{
      'weeklyEarnings': instance.weeklyEarnings,
      'weeklyGrowth': instance.weeklyGrowth,
      'dailyEarnings': instance.dailyEarnings,
      'earningsToday': instance.earningsToday,
      'monthlyEarnings': instance.monthlyEarnings,
      'allTimeEarnings': instance.allTimeEarnings,
      'jobsCompleted': instance.jobsCompleted,
      'currentRating': instance.currentRating,
      'earningsTrend': instance.earningsTrend,
      'jobsTrend': instance.jobsTrend,
      'jobsCompletedToday': instance.jobsCompletedToday,
      'responseRate': instance.responseRate,
    };
