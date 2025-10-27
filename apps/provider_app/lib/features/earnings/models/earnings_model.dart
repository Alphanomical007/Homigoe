/// Provider earnings and statistics models
/// 
/// This file contains data models for tracking provider earnings,
/// statistics, and financial information
class EarningsModel {
  final String providerId;
  final double totalEarnings;
  final double thisMonthEarnings;
  final double thisWeekEarnings;
  final double todayEarnings;
  final double pendingAmount;
  final double withdrawnAmount;
  final int totalJobs;
  final int completedJobs;
  final int cancelledJobs;
  final double averageRating;
  final int totalReviews;
  final DateTime lastUpdated;
  final List<MonthlyEarning> monthlyBreakdown;
  final List<ServiceEarning> serviceBreakdown;
  final PaymentInfo paymentInfo;

  EarningsModel({
    required this.providerId,
    required this.totalEarnings,
    required this.thisMonthEarnings,
    required this.thisWeekEarnings,
    required this.todayEarnings,
    required this.pendingAmount,
    required this.withdrawnAmount,
    required this.totalJobs,
    required this.completedJobs,
    required this.cancelledJobs,
    required this.averageRating,
    required this.totalReviews,
    required this.lastUpdated,
    required this.monthlyBreakdown,
    required this.serviceBreakdown,
    required this.paymentInfo,
  });

  /// Create EarningsModel from Firestore document
  factory EarningsModel.fromMap(Map<String, dynamic> map) {
    return EarningsModel(
      providerId: map['providerId'] ?? '',
      totalEarnings: (map['totalEarnings'] ?? 0).toDouble(),
      thisMonthEarnings: (map['thisMonthEarnings'] ?? 0).toDouble(),
      thisWeekEarnings: (map['thisWeekEarnings'] ?? 0).toDouble(),
      todayEarnings: (map['todayEarnings'] ?? 0).toDouble(),
      pendingAmount: (map['pendingAmount'] ?? 0).toDouble(),
      withdrawnAmount: (map['withdrawnAmount'] ?? 0).toDouble(),
      totalJobs: map['totalJobs'] ?? 0,
      completedJobs: map['completedJobs'] ?? 0,
      cancelledJobs: map['cancelledJobs'] ?? 0,
      averageRating: (map['averageRating'] ?? 0.0).toDouble(),
      totalReviews: map['totalReviews'] ?? 0,
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(
        map['lastUpdated']?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      ),
      monthlyBreakdown: (map['monthlyBreakdown'] as List<dynamic>? ?? [])
          .map((item) => MonthlyEarning.fromMap(item))
          .toList(),
      serviceBreakdown: (map['serviceBreakdown'] as List<dynamic>? ?? [])
          .map((item) => ServiceEarning.fromMap(item))
          .toList(),
      paymentInfo: PaymentInfo.fromMap(map['paymentInfo'] ?? {}),
    );
  }

  /// Convert EarningsModel to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'providerId': providerId,
      'totalEarnings': totalEarnings,
      'thisMonthEarnings': thisMonthEarnings,
      'thisWeekEarnings': thisWeekEarnings,
      'todayEarnings': todayEarnings,
      'pendingAmount': pendingAmount,
      'withdrawnAmount': withdrawnAmount,
      'totalJobs': totalJobs,
      'completedJobs': completedJobs,
      'cancelledJobs': cancelledJobs,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'lastUpdated': lastUpdated,
      'monthlyBreakdown': monthlyBreakdown.map((item) => item.toMap()).toList(),
      'serviceBreakdown': serviceBreakdown.map((item) => item.toMap()).toList(),
      'paymentInfo': paymentInfo.toMap(),
    };
  }

  /// Get completion rate as percentage
  double get completionRate {
    if (totalJobs == 0) return 0.0;
    return (completedJobs / totalJobs) * 100;
  }

  /// Get cancellation rate as percentage
  double get cancellationRate {
    if (totalJobs == 0) return 0.0;
    return (cancelledJobs / totalJobs) * 100;
  }

  /// Get formatted total earnings
  String get formattedTotalEarnings => '₹${totalEarnings.toStringAsFixed(2)}';

  /// Get formatted pending amount
  String get formattedPendingAmount => '₹${pendingAmount.toStringAsFixed(2)}';

  /// Get formatted this month earnings
  String get formattedMonthlyEarnings => '₹${thisMonthEarnings.toStringAsFixed(2)}';

  /// Copy with method for updating specific fields
  EarningsModel copyWith({
    String? providerId,
    double? totalEarnings,
    double? thisMonthEarnings,
    double? thisWeekEarnings,
    double? todayEarnings,
    double? pendingAmount,
    double? withdrawnAmount,
    int? totalJobs,
    int? completedJobs,
    int? cancelledJobs,
    double? averageRating,
    int? totalReviews,
    DateTime? lastUpdated,
    List<MonthlyEarning>? monthlyBreakdown,
    List<ServiceEarning>? serviceBreakdown,
    PaymentInfo? paymentInfo,
  }) {
    return EarningsModel(
      providerId: providerId ?? this.providerId,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      thisMonthEarnings: thisMonthEarnings ?? this.thisMonthEarnings,
      thisWeekEarnings: thisWeekEarnings ?? this.thisWeekEarnings,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      pendingAmount: pendingAmount ?? this.pendingAmount,
      withdrawnAmount: withdrawnAmount ?? this.withdrawnAmount,
      totalJobs: totalJobs ?? this.totalJobs,
      completedJobs: completedJobs ?? this.completedJobs,
      cancelledJobs: cancelledJobs ?? this.cancelledJobs,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      monthlyBreakdown: monthlyBreakdown ?? this.monthlyBreakdown,
      serviceBreakdown: serviceBreakdown ?? this.serviceBreakdown,
      paymentInfo: paymentInfo ?? this.paymentInfo,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EarningsModel &&
          runtimeType == other.runtimeType &&
          providerId == other.providerId &&
          totalEarnings == other.totalEarnings &&
          thisMonthEarnings == other.thisMonthEarnings &&
          pendingAmount == other.pendingAmount;

  @override
  int get hashCode =>
      providerId.hashCode ^
      totalEarnings.hashCode ^
      thisMonthEarnings.hashCode ^
      pendingAmount.hashCode;
}

/// Monthly earning breakdown model
class MonthlyEarning {
  final int year;
  final int month;
  final double amount;
  final int jobsCompleted;
  final double averageEarningPerJob;

  MonthlyEarning({
    required this.year,
    required this.month,
    required this.amount,
    required this.jobsCompleted,
    required this.averageEarningPerJob,
  });

  factory MonthlyEarning.fromMap(Map<String, dynamic> map) {
    return MonthlyEarning(
      year: map['year'] ?? DateTime.now().year,
      month: map['month'] ?? DateTime.now().month,
      amount: (map['amount'] ?? 0).toDouble(),
      jobsCompleted: map['jobsCompleted'] ?? 0,
      averageEarningPerJob: (map['averageEarningPerJob'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'year': year,
      'month': month,
      'amount': amount,
      'jobsCompleted': jobsCompleted,
      'averageEarningPerJob': averageEarningPerJob,
    };
  }

  /// Get month name
  String get monthName {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  /// Get formatted amount
  String get formattedAmount => '₹${amount.toStringAsFixed(0)}';
}

/// Service-wise earning breakdown model
class ServiceEarning {
  final String serviceId;
  final String serviceName;
  final double totalEarnings;
  final int jobsCompleted;
  final double averageRating;
  final double averageEarningPerJob;

  ServiceEarning({
    required this.serviceId,
    required this.serviceName,
    required this.totalEarnings,
    required this.jobsCompleted,
    required this.averageRating,
    required this.averageEarningPerJob,
  });

  factory ServiceEarning.fromMap(Map<String, dynamic> map) {
    return ServiceEarning(
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? '',
      totalEarnings: (map['totalEarnings'] ?? 0).toDouble(),
      jobsCompleted: map['jobsCompleted'] ?? 0,
      averageRating: (map['averageRating'] ?? 0.0).toDouble(),
      averageEarningPerJob: (map['averageEarningPerJob'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serviceId': serviceId,
      'serviceName': serviceName,
      'totalEarnings': totalEarnings,
      'jobsCompleted': jobsCompleted,
      'averageRating': averageRating,
      'averageEarningPerJob': averageEarningPerJob,
    };
  }

  /// Get formatted earnings
  String get formattedEarnings => '₹${totalEarnings.toStringAsFixed(2)}';
}

/// Payment information model
class PaymentInfo {
  final String bankAccountNumber;
  final String ifscCode;
  final String accountHolderName;
  final String upiId;
  final bool isVerified;
  final DateTime lastWithdrawal;
  final double minimumWithdrawAmount;

  PaymentInfo({
    required this.bankAccountNumber,
    required this.ifscCode,
    required this.accountHolderName,
    required this.upiId,
    required this.isVerified,
    required this.lastWithdrawal,
    required this.minimumWithdrawAmount,
  });

  factory PaymentInfo.fromMap(Map<String, dynamic> map) {
    return PaymentInfo(
      bankAccountNumber: map['bankAccountNumber'] ?? '',
      ifscCode: map['ifscCode'] ?? '',
      accountHolderName: map['accountHolderName'] ?? '',
      upiId: map['upiId'] ?? '',
      isVerified: map['isVerified'] ?? false,
      lastWithdrawal: DateTime.fromMillisecondsSinceEpoch(
        map['lastWithdrawal']?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      ),
      minimumWithdrawAmount: (map['minimumWithdrawAmount'] ?? 100.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bankAccountNumber': bankAccountNumber,
      'ifscCode': ifscCode,
      'accountHolderName': accountHolderName,
      'upiId': upiId,
      'isVerified': isVerified,
      'lastWithdrawal': lastWithdrawal,
      'minimumWithdrawAmount': minimumWithdrawAmount,
    };
  }

  /// Get masked account number
  String get maskedAccountNumber {
    if (bankAccountNumber.length < 4) return bankAccountNumber;
    return '*' * (bankAccountNumber.length - 4) + bankAccountNumber.substring(bankAccountNumber.length - 4);
  }
}

/// Withdrawal request model
class WithdrawalRequest {
  final String id;
  final String providerId;
  final double amount;
  final WithdrawalStatus status;
  final DateTime requestDate;
  final DateTime? processedDate;
  final String? transactionId;
  final String? notes;
  final PaymentMethod paymentMethod;

  WithdrawalRequest({
    required this.id,
    required this.providerId,
    required this.amount,
    required this.status,
    required this.requestDate,
    this.processedDate,
    this.transactionId,
    this.notes,
    required this.paymentMethod,
  });

  factory WithdrawalRequest.fromMap(Map<String, dynamic> map) {
    return WithdrawalRequest(
      id: map['id'] ?? '',
      providerId: map['providerId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      status: WithdrawalStatus.values.firstWhere(
        (e) => e.toString() == 'WithdrawalStatus.${map['status']}',
        orElse: () => WithdrawalStatus.pending,
      ),
      requestDate: DateTime.fromMillisecondsSinceEpoch(
        map['requestDate']?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      ),
      processedDate: map['processedDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['processedDate'].millisecondsSinceEpoch)
          : null,
      transactionId: map['transactionId'],
      notes: map['notes'],
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.toString() == 'PaymentMethod.${map['paymentMethod']}',
        orElse: () => PaymentMethod.bank,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'providerId': providerId,
      'amount': amount,
      'status': status.toString().split('.').last,
      'requestDate': requestDate,
      'processedDate': processedDate,
      'transactionId': transactionId,
      'notes': notes,
      'paymentMethod': paymentMethod.toString().split('.').last,
    };
  }

  /// Get formatted amount
  String get formattedAmount => '₹${amount.toStringAsFixed(2)}';
}

/// Withdrawal status enumeration
enum WithdrawalStatus {
  pending,
  processing,
  completed,
  failed,
  cancelled,
}

/// Payment method enumeration
enum PaymentMethod {
  bank,
  upi,
}

/// Extension for withdrawal status
extension WithdrawalStatusExtension on WithdrawalStatus {
  String get displayName {
    switch (this) {
      case WithdrawalStatus.pending:
        return 'Pending';
      case WithdrawalStatus.processing:
        return 'Processing';
      case WithdrawalStatus.completed:
        return 'Completed';
      case WithdrawalStatus.failed:
        return 'Failed';
      case WithdrawalStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isCompleted => this == WithdrawalStatus.completed;
  bool get isPending => this == WithdrawalStatus.pending;
  bool get isFailed => this == WithdrawalStatus.failed;
}
