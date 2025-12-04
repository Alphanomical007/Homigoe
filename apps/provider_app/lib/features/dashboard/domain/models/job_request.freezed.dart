// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

JobRequest _$JobRequestFromJson(Map<String, dynamic> json) {
  return _JobRequest.fromJson(json);
}

/// @nodoc
mixin _$JobRequest {
  String get id => throw _privateConstructorUsedError;
  String get serviceName => throw _privateConstructorUsedError;
  String get customerName => throw _privateConstructorUsedError;
  String get address => throw _privateConstructorUsedError;
  DateTime get scheduledAt => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  JobStatus get status => throw _privateConstructorUsedError;
  String? get customerPhone => throw _privateConstructorUsedError;
  String? get serviceDescription => throw _privateConstructorUsedError;
  String? get instructions => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  List<Map<String, dynamic>>? get adminLog =>
      throw _privateConstructorUsedError;
  List<Map<String, dynamic>>? get statusHistory =>
      throw _privateConstructorUsedError;

  /// Serializes this JobRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of JobRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $JobRequestCopyWith<JobRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $JobRequestCopyWith<$Res> {
  factory $JobRequestCopyWith(
    JobRequest value,
    $Res Function(JobRequest) then,
  ) = _$JobRequestCopyWithImpl<$Res, JobRequest>;
  @useResult
  $Res call({
    String id,
    String serviceName,
    String customerName,
    String address,
    DateTime scheduledAt,
    double amount,
    JobStatus status,
    String? customerPhone,
    String? serviceDescription,
    String? instructions,
    String currency,
    List<Map<String, dynamic>>? adminLog,
    List<Map<String, dynamic>>? statusHistory,
  });
}

/// @nodoc
class _$JobRequestCopyWithImpl<$Res, $Val extends JobRequest>
    implements $JobRequestCopyWith<$Res> {
  _$JobRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of JobRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? serviceName = null,
    Object? customerName = null,
    Object? address = null,
    Object? scheduledAt = null,
    Object? amount = null,
    Object? status = null,
    Object? customerPhone = freezed,
    Object? serviceDescription = freezed,
    Object? instructions = freezed,
    Object? currency = null,
    Object? adminLog = freezed,
    Object? statusHistory = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            serviceName: null == serviceName
                ? _value.serviceName
                : serviceName // ignore: cast_nullable_to_non_nullable
                      as String,
            customerName: null == customerName
                ? _value.customerName
                : customerName // ignore: cast_nullable_to_non_nullable
                      as String,
            address: null == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String,
            scheduledAt: null == scheduledAt
                ? _value.scheduledAt
                : scheduledAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as JobStatus,
            customerPhone: freezed == customerPhone
                ? _value.customerPhone
                : customerPhone // ignore: cast_nullable_to_non_nullable
                      as String?,
            serviceDescription: freezed == serviceDescription
                ? _value.serviceDescription
                : serviceDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
            instructions: freezed == instructions
                ? _value.instructions
                : instructions // ignore: cast_nullable_to_non_nullable
                      as String?,
            currency: null == currency
                ? _value.currency
                : currency // ignore: cast_nullable_to_non_nullable
                      as String,
            adminLog: freezed == adminLog
                ? _value.adminLog
                : adminLog // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>?,
            statusHistory: freezed == statusHistory
                ? _value.statusHistory
                : statusHistory // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$JobRequestImplCopyWith<$Res>
    implements $JobRequestCopyWith<$Res> {
  factory _$$JobRequestImplCopyWith(
    _$JobRequestImpl value,
    $Res Function(_$JobRequestImpl) then,
  ) = __$$JobRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String serviceName,
    String customerName,
    String address,
    DateTime scheduledAt,
    double amount,
    JobStatus status,
    String? customerPhone,
    String? serviceDescription,
    String? instructions,
    String currency,
    List<Map<String, dynamic>>? adminLog,
    List<Map<String, dynamic>>? statusHistory,
  });
}

/// @nodoc
class __$$JobRequestImplCopyWithImpl<$Res>
    extends _$JobRequestCopyWithImpl<$Res, _$JobRequestImpl>
    implements _$$JobRequestImplCopyWith<$Res> {
  __$$JobRequestImplCopyWithImpl(
    _$JobRequestImpl _value,
    $Res Function(_$JobRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of JobRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? serviceName = null,
    Object? customerName = null,
    Object? address = null,
    Object? scheduledAt = null,
    Object? amount = null,
    Object? status = null,
    Object? customerPhone = freezed,
    Object? serviceDescription = freezed,
    Object? instructions = freezed,
    Object? currency = null,
    Object? adminLog = freezed,
    Object? statusHistory = freezed,
  }) {
    return _then(
      _$JobRequestImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        serviceName: null == serviceName
            ? _value.serviceName
            : serviceName // ignore: cast_nullable_to_non_nullable
                  as String,
        customerName: null == customerName
            ? _value.customerName
            : customerName // ignore: cast_nullable_to_non_nullable
                  as String,
        address: null == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String,
        scheduledAt: null == scheduledAt
            ? _value.scheduledAt
            : scheduledAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as JobStatus,
        customerPhone: freezed == customerPhone
            ? _value.customerPhone
            : customerPhone // ignore: cast_nullable_to_non_nullable
                  as String?,
        serviceDescription: freezed == serviceDescription
            ? _value.serviceDescription
            : serviceDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        instructions: freezed == instructions
            ? _value.instructions
            : instructions // ignore: cast_nullable_to_non_nullable
                  as String?,
        currency: null == currency
            ? _value.currency
            : currency // ignore: cast_nullable_to_non_nullable
                  as String,
        adminLog: freezed == adminLog
            ? _value._adminLog
            : adminLog // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>?,
        statusHistory: freezed == statusHistory
            ? _value._statusHistory
            : statusHistory // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$JobRequestImpl implements _JobRequest {
  const _$JobRequestImpl({
    required this.id,
    required this.serviceName,
    required this.customerName,
    required this.address,
    required this.scheduledAt,
    required this.amount,
    required this.status,
    this.customerPhone,
    this.serviceDescription,
    this.instructions,
    this.currency = 'INR',
    final List<Map<String, dynamic>>? adminLog,
    final List<Map<String, dynamic>>? statusHistory,
  }) : _adminLog = adminLog,
       _statusHistory = statusHistory;

  factory _$JobRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$JobRequestImplFromJson(json);

  @override
  final String id;
  @override
  final String serviceName;
  @override
  final String customerName;
  @override
  final String address;
  @override
  final DateTime scheduledAt;
  @override
  final double amount;
  @override
  final JobStatus status;
  @override
  final String? customerPhone;
  @override
  final String? serviceDescription;
  @override
  final String? instructions;
  @override
  @JsonKey()
  final String currency;
  final List<Map<String, dynamic>>? _adminLog;
  @override
  List<Map<String, dynamic>>? get adminLog {
    final value = _adminLog;
    if (value == null) return null;
    if (_adminLog is EqualUnmodifiableListView) return _adminLog;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<Map<String, dynamic>>? _statusHistory;
  @override
  List<Map<String, dynamic>>? get statusHistory {
    final value = _statusHistory;
    if (value == null) return null;
    if (_statusHistory is EqualUnmodifiableListView) return _statusHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'JobRequest(id: $id, serviceName: $serviceName, customerName: $customerName, address: $address, scheduledAt: $scheduledAt, amount: $amount, status: $status, customerPhone: $customerPhone, serviceDescription: $serviceDescription, instructions: $instructions, currency: $currency, adminLog: $adminLog, statusHistory: $statusHistory)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$JobRequestImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.serviceName, serviceName) ||
                other.serviceName == serviceName) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.scheduledAt, scheduledAt) ||
                other.scheduledAt == scheduledAt) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.customerPhone, customerPhone) ||
                other.customerPhone == customerPhone) &&
            (identical(other.serviceDescription, serviceDescription) ||
                other.serviceDescription == serviceDescription) &&
            (identical(other.instructions, instructions) ||
                other.instructions == instructions) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            const DeepCollectionEquality().equals(other._adminLog, _adminLog) &&
            const DeepCollectionEquality().equals(
              other._statusHistory,
              _statusHistory,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    serviceName,
    customerName,
    address,
    scheduledAt,
    amount,
    status,
    customerPhone,
    serviceDescription,
    instructions,
    currency,
    const DeepCollectionEquality().hash(_adminLog),
    const DeepCollectionEquality().hash(_statusHistory),
  );

  /// Create a copy of JobRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$JobRequestImplCopyWith<_$JobRequestImpl> get copyWith =>
      __$$JobRequestImplCopyWithImpl<_$JobRequestImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$JobRequestImplToJson(this);
  }
}

abstract class _JobRequest implements JobRequest {
  const factory _JobRequest({
    required final String id,
    required final String serviceName,
    required final String customerName,
    required final String address,
    required final DateTime scheduledAt,
    required final double amount,
    required final JobStatus status,
    final String? customerPhone,
    final String? serviceDescription,
    final String? instructions,
    final String currency,
    final List<Map<String, dynamic>>? adminLog,
    final List<Map<String, dynamic>>? statusHistory,
  }) = _$JobRequestImpl;

  factory _JobRequest.fromJson(Map<String, dynamic> json) =
      _$JobRequestImpl.fromJson;

  @override
  String get id;
  @override
  String get serviceName;
  @override
  String get customerName;
  @override
  String get address;
  @override
  DateTime get scheduledAt;
  @override
  double get amount;
  @override
  JobStatus get status;
  @override
  String? get customerPhone;
  @override
  String? get serviceDescription;
  @override
  String? get instructions;
  @override
  String get currency;
  @override
  List<Map<String, dynamic>>? get adminLog;
  @override
  List<Map<String, dynamic>>? get statusHistory;

  /// Create a copy of JobRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$JobRequestImplCopyWith<_$JobRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
