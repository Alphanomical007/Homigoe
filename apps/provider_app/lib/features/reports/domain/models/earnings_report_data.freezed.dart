// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'earnings_report_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$EarningsReportData {
  String get providerName => throw _privateConstructorUsedError;
  DateTime get periodStart => throw _privateConstructorUsedError;
  DateTime get periodEnd => throw _privateConstructorUsedError;
  double get totalEarnings => throw _privateConstructorUsedError;
  int get completedJobs => throw _privateConstructorUsedError;
  List<DailyEarning> get dailyEarnings => throw _privateConstructorUsedError;
  List<ReportTransaction> get transactions =>
      throw _privateConstructorUsedError;

  /// Create a copy of EarningsReportData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EarningsReportDataCopyWith<EarningsReportData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EarningsReportDataCopyWith<$Res> {
  factory $EarningsReportDataCopyWith(
    EarningsReportData value,
    $Res Function(EarningsReportData) then,
  ) = _$EarningsReportDataCopyWithImpl<$Res, EarningsReportData>;
  @useResult
  $Res call({
    String providerName,
    DateTime periodStart,
    DateTime periodEnd,
    double totalEarnings,
    int completedJobs,
    List<DailyEarning> dailyEarnings,
    List<ReportTransaction> transactions,
  });
}

/// @nodoc
class _$EarningsReportDataCopyWithImpl<$Res, $Val extends EarningsReportData>
    implements $EarningsReportDataCopyWith<$Res> {
  _$EarningsReportDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EarningsReportData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? providerName = null,
    Object? periodStart = null,
    Object? periodEnd = null,
    Object? totalEarnings = null,
    Object? completedJobs = null,
    Object? dailyEarnings = null,
    Object? transactions = null,
  }) {
    return _then(
      _value.copyWith(
            providerName: null == providerName
                ? _value.providerName
                : providerName // ignore: cast_nullable_to_non_nullable
                      as String,
            periodStart: null == periodStart
                ? _value.periodStart
                : periodStart // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            periodEnd: null == periodEnd
                ? _value.periodEnd
                : periodEnd // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            totalEarnings: null == totalEarnings
                ? _value.totalEarnings
                : totalEarnings // ignore: cast_nullable_to_non_nullable
                      as double,
            completedJobs: null == completedJobs
                ? _value.completedJobs
                : completedJobs // ignore: cast_nullable_to_non_nullable
                      as int,
            dailyEarnings: null == dailyEarnings
                ? _value.dailyEarnings
                : dailyEarnings // ignore: cast_nullable_to_non_nullable
                      as List<DailyEarning>,
            transactions: null == transactions
                ? _value.transactions
                : transactions // ignore: cast_nullable_to_non_nullable
                      as List<ReportTransaction>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EarningsReportDataImplCopyWith<$Res>
    implements $EarningsReportDataCopyWith<$Res> {
  factory _$$EarningsReportDataImplCopyWith(
    _$EarningsReportDataImpl value,
    $Res Function(_$EarningsReportDataImpl) then,
  ) = __$$EarningsReportDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String providerName,
    DateTime periodStart,
    DateTime periodEnd,
    double totalEarnings,
    int completedJobs,
    List<DailyEarning> dailyEarnings,
    List<ReportTransaction> transactions,
  });
}

/// @nodoc
class __$$EarningsReportDataImplCopyWithImpl<$Res>
    extends _$EarningsReportDataCopyWithImpl<$Res, _$EarningsReportDataImpl>
    implements _$$EarningsReportDataImplCopyWith<$Res> {
  __$$EarningsReportDataImplCopyWithImpl(
    _$EarningsReportDataImpl _value,
    $Res Function(_$EarningsReportDataImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of EarningsReportData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? providerName = null,
    Object? periodStart = null,
    Object? periodEnd = null,
    Object? totalEarnings = null,
    Object? completedJobs = null,
    Object? dailyEarnings = null,
    Object? transactions = null,
  }) {
    return _then(
      _$EarningsReportDataImpl(
        providerName: null == providerName
            ? _value.providerName
            : providerName // ignore: cast_nullable_to_non_nullable
                  as String,
        periodStart: null == periodStart
            ? _value.periodStart
            : periodStart // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        periodEnd: null == periodEnd
            ? _value.periodEnd
            : periodEnd // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        totalEarnings: null == totalEarnings
            ? _value.totalEarnings
            : totalEarnings // ignore: cast_nullable_to_non_nullable
                  as double,
        completedJobs: null == completedJobs
            ? _value.completedJobs
            : completedJobs // ignore: cast_nullable_to_non_nullable
                  as int,
        dailyEarnings: null == dailyEarnings
            ? _value._dailyEarnings
            : dailyEarnings // ignore: cast_nullable_to_non_nullable
                  as List<DailyEarning>,
        transactions: null == transactions
            ? _value._transactions
            : transactions // ignore: cast_nullable_to_non_nullable
                  as List<ReportTransaction>,
      ),
    );
  }
}

/// @nodoc

class _$EarningsReportDataImpl implements _EarningsReportData {
  const _$EarningsReportDataImpl({
    required this.providerName,
    required this.periodStart,
    required this.periodEnd,
    required this.totalEarnings,
    required this.completedJobs,
    required final List<DailyEarning> dailyEarnings,
    required final List<ReportTransaction> transactions,
  }) : _dailyEarnings = dailyEarnings,
       _transactions = transactions;

  @override
  final String providerName;
  @override
  final DateTime periodStart;
  @override
  final DateTime periodEnd;
  @override
  final double totalEarnings;
  @override
  final int completedJobs;
  final List<DailyEarning> _dailyEarnings;
  @override
  List<DailyEarning> get dailyEarnings {
    if (_dailyEarnings is EqualUnmodifiableListView) return _dailyEarnings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dailyEarnings);
  }

  final List<ReportTransaction> _transactions;
  @override
  List<ReportTransaction> get transactions {
    if (_transactions is EqualUnmodifiableListView) return _transactions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_transactions);
  }

  @override
  String toString() {
    return 'EarningsReportData(providerName: $providerName, periodStart: $periodStart, periodEnd: $periodEnd, totalEarnings: $totalEarnings, completedJobs: $completedJobs, dailyEarnings: $dailyEarnings, transactions: $transactions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EarningsReportDataImpl &&
            (identical(other.providerName, providerName) ||
                other.providerName == providerName) &&
            (identical(other.periodStart, periodStart) ||
                other.periodStart == periodStart) &&
            (identical(other.periodEnd, periodEnd) ||
                other.periodEnd == periodEnd) &&
            (identical(other.totalEarnings, totalEarnings) ||
                other.totalEarnings == totalEarnings) &&
            (identical(other.completedJobs, completedJobs) ||
                other.completedJobs == completedJobs) &&
            const DeepCollectionEquality().equals(
              other._dailyEarnings,
              _dailyEarnings,
            ) &&
            const DeepCollectionEquality().equals(
              other._transactions,
              _transactions,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    providerName,
    periodStart,
    periodEnd,
    totalEarnings,
    completedJobs,
    const DeepCollectionEquality().hash(_dailyEarnings),
    const DeepCollectionEquality().hash(_transactions),
  );

  /// Create a copy of EarningsReportData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EarningsReportDataImplCopyWith<_$EarningsReportDataImpl> get copyWith =>
      __$$EarningsReportDataImplCopyWithImpl<_$EarningsReportDataImpl>(
        this,
        _$identity,
      );
}

abstract class _EarningsReportData implements EarningsReportData {
  const factory _EarningsReportData({
    required final String providerName,
    required final DateTime periodStart,
    required final DateTime periodEnd,
    required final double totalEarnings,
    required final int completedJobs,
    required final List<DailyEarning> dailyEarnings,
    required final List<ReportTransaction> transactions,
  }) = _$EarningsReportDataImpl;

  @override
  String get providerName;
  @override
  DateTime get periodStart;
  @override
  DateTime get periodEnd;
  @override
  double get totalEarnings;
  @override
  int get completedJobs;
  @override
  List<DailyEarning> get dailyEarnings;
  @override
  List<ReportTransaction> get transactions;

  /// Create a copy of EarningsReportData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EarningsReportDataImplCopyWith<_$EarningsReportDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DailyEarning {
  DateTime get date => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;

  /// Create a copy of DailyEarning
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DailyEarningCopyWith<DailyEarning> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DailyEarningCopyWith<$Res> {
  factory $DailyEarningCopyWith(
    DailyEarning value,
    $Res Function(DailyEarning) then,
  ) = _$DailyEarningCopyWithImpl<$Res, DailyEarning>;
  @useResult
  $Res call({DateTime date, double amount});
}

/// @nodoc
class _$DailyEarningCopyWithImpl<$Res, $Val extends DailyEarning>
    implements $DailyEarningCopyWith<$Res> {
  _$DailyEarningCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DailyEarning
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? date = null, Object? amount = null}) {
    return _then(
      _value.copyWith(
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DailyEarningImplCopyWith<$Res>
    implements $DailyEarningCopyWith<$Res> {
  factory _$$DailyEarningImplCopyWith(
    _$DailyEarningImpl value,
    $Res Function(_$DailyEarningImpl) then,
  ) = __$$DailyEarningImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime date, double amount});
}

/// @nodoc
class __$$DailyEarningImplCopyWithImpl<$Res>
    extends _$DailyEarningCopyWithImpl<$Res, _$DailyEarningImpl>
    implements _$$DailyEarningImplCopyWith<$Res> {
  __$$DailyEarningImplCopyWithImpl(
    _$DailyEarningImpl _value,
    $Res Function(_$DailyEarningImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DailyEarning
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? date = null, Object? amount = null}) {
    return _then(
      _$DailyEarningImpl(
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc

class _$DailyEarningImpl implements _DailyEarning {
  const _$DailyEarningImpl({required this.date, required this.amount});

  @override
  final DateTime date;
  @override
  final double amount;

  @override
  String toString() {
    return 'DailyEarning(date: $date, amount: $amount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DailyEarningImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.amount, amount) || other.amount == amount));
  }

  @override
  int get hashCode => Object.hash(runtimeType, date, amount);

  /// Create a copy of DailyEarning
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DailyEarningImplCopyWith<_$DailyEarningImpl> get copyWith =>
      __$$DailyEarningImplCopyWithImpl<_$DailyEarningImpl>(this, _$identity);
}

abstract class _DailyEarning implements DailyEarning {
  const factory _DailyEarning({
    required final DateTime date,
    required final double amount,
  }) = _$DailyEarningImpl;

  @override
  DateTime get date;
  @override
  double get amount;

  /// Create a copy of DailyEarning
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DailyEarningImplCopyWith<_$DailyEarningImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ReportTransaction {
  DateTime get date => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;

  /// Create a copy of ReportTransaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReportTransactionCopyWith<ReportTransaction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReportTransactionCopyWith<$Res> {
  factory $ReportTransactionCopyWith(
    ReportTransaction value,
    $Res Function(ReportTransaction) then,
  ) = _$ReportTransactionCopyWithImpl<$Res, ReportTransaction>;
  @useResult
  $Res call({DateTime date, String description, double amount, String type});
}

/// @nodoc
class _$ReportTransactionCopyWithImpl<$Res, $Val extends ReportTransaction>
    implements $ReportTransactionCopyWith<$Res> {
  _$ReportTransactionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReportTransaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? description = null,
    Object? amount = null,
    Object? type = null,
  }) {
    return _then(
      _value.copyWith(
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ReportTransactionImplCopyWith<$Res>
    implements $ReportTransactionCopyWith<$Res> {
  factory _$$ReportTransactionImplCopyWith(
    _$ReportTransactionImpl value,
    $Res Function(_$ReportTransactionImpl) then,
  ) = __$$ReportTransactionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime date, String description, double amount, String type});
}

/// @nodoc
class __$$ReportTransactionImplCopyWithImpl<$Res>
    extends _$ReportTransactionCopyWithImpl<$Res, _$ReportTransactionImpl>
    implements _$$ReportTransactionImplCopyWith<$Res> {
  __$$ReportTransactionImplCopyWithImpl(
    _$ReportTransactionImpl _value,
    $Res Function(_$ReportTransactionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ReportTransaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? description = null,
    Object? amount = null,
    Object? type = null,
  }) {
    return _then(
      _$ReportTransactionImpl(
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$ReportTransactionImpl implements _ReportTransaction {
  const _$ReportTransactionImpl({
    required this.date,
    required this.description,
    required this.amount,
    required this.type,
  });

  @override
  final DateTime date;
  @override
  final String description;
  @override
  final double amount;
  @override
  final String type;

  @override
  String toString() {
    return 'ReportTransaction(date: $date, description: $description, amount: $amount, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReportTransactionImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.type, type) || other.type == type));
  }

  @override
  int get hashCode => Object.hash(runtimeType, date, description, amount, type);

  /// Create a copy of ReportTransaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReportTransactionImplCopyWith<_$ReportTransactionImpl> get copyWith =>
      __$$ReportTransactionImplCopyWithImpl<_$ReportTransactionImpl>(
        this,
        _$identity,
      );
}

abstract class _ReportTransaction implements ReportTransaction {
  const factory _ReportTransaction({
    required final DateTime date,
    required final String description,
    required final double amount,
    required final String type,
  }) = _$ReportTransactionImpl;

  @override
  DateTime get date;
  @override
  String get description;
  @override
  double get amount;
  @override
  String get type;

  /// Create a copy of ReportTransaction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReportTransactionImplCopyWith<_$ReportTransactionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
