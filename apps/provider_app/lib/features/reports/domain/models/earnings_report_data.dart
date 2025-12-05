import 'package:freezed_annotation/freezed_annotation.dart';

part 'earnings_report_data.freezed.dart';

@freezed
class EarningsReportData with _$EarningsReportData {
  const factory EarningsReportData({
    required String providerName,
    required DateTime periodStart,
    required DateTime periodEnd,
    required double totalEarnings,
    required int completedJobs,
    required List<DailyEarning> dailyEarnings,
    required List<ReportTransaction> transactions,
  }) = _EarningsReportData;
}

@freezed
class DailyEarning with _$DailyEarning {
  const factory DailyEarning({
    required DateTime date,
    required double amount,
  }) = _DailyEarning;
}

@freezed
class ReportTransaction with _$ReportTransaction {
  const factory ReportTransaction({
    required DateTime date,
    required String description,
    required double amount,
    required String type, // 'Credit' or 'Debit'
  }) = _ReportTransaction;
}
