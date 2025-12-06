// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

FavoriteProvider _$FavoriteProviderFromJson(Map<String, dynamic> json) {
  return _FavoriteProvider.fromJson(json);
}

/// @nodoc
mixin _$FavoriteProvider {
  String get id => throw _privateConstructorUsedError;
  String get providerId => throw _privateConstructorUsedError;
  String get providerName => throw _privateConstructorUsedError;
  String get serviceCategory => throw _privateConstructorUsedError;
  String? get providerPhoto => throw _privateConstructorUsedError;
  double get rating => throw _privateConstructorUsedError;
  int get reviewCount => throw _privateConstructorUsedError;
  bool get isAvailable => throw _privateConstructorUsedError;
  @DateTimeConverter()
  DateTime get addedAt => throw _privateConstructorUsedError;

  /// Serializes this FavoriteProvider to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FavoriteProviderCopyWith<FavoriteProvider> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FavoriteProviderCopyWith<$Res> {
  factory $FavoriteProviderCopyWith(
          FavoriteProvider value, $Res Function(FavoriteProvider) then) =
      _$FavoriteProviderCopyWithImpl<$Res, FavoriteProvider>;
  @useResult
  $Res call(
      {String id,
      String providerId,
      String providerName,
      String serviceCategory,
      String? providerPhoto,
      double rating,
      int reviewCount,
      bool isAvailable,
      @DateTimeConverter() DateTime addedAt});
}

/// @nodoc
class _$FavoriteProviderCopyWithImpl<$Res, $Val extends FavoriteProvider>
    implements $FavoriteProviderCopyWith<$Res> {
  _$FavoriteProviderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? providerName = null,
    Object? serviceCategory = null,
    Object? providerPhoto = freezed,
    Object? rating = null,
    Object? reviewCount = null,
    Object? isAvailable = null,
    Object? addedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      providerId: null == providerId
          ? _value.providerId
          : providerId // ignore: cast_nullable_to_non_nullable
              as String,
      providerName: null == providerName
          ? _value.providerName
          : providerName // ignore: cast_nullable_to_non_nullable
              as String,
      serviceCategory: null == serviceCategory
          ? _value.serviceCategory
          : serviceCategory // ignore: cast_nullable_to_non_nullable
              as String,
      providerPhoto: freezed == providerPhoto
          ? _value.providerPhoto
          : providerPhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      rating: null == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      reviewCount: null == reviewCount
          ? _value.reviewCount
          : reviewCount // ignore: cast_nullable_to_non_nullable
              as int,
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      addedAt: null == addedAt
          ? _value.addedAt
          : addedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$FavoriteProviderImplCopyWith<$Res>
    implements $FavoriteProviderCopyWith<$Res> {
  factory _$$FavoriteProviderImplCopyWith(_$FavoriteProviderImpl value,
          $Res Function(_$FavoriteProviderImpl) then) =
      __$$FavoriteProviderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String providerId,
      String providerName,
      String serviceCategory,
      String? providerPhoto,
      double rating,
      int reviewCount,
      bool isAvailable,
      @DateTimeConverter() DateTime addedAt});
}

/// @nodoc
class __$$FavoriteProviderImplCopyWithImpl<$Res>
    extends _$FavoriteProviderCopyWithImpl<$Res, _$FavoriteProviderImpl>
    implements _$$FavoriteProviderImplCopyWith<$Res> {
  __$$FavoriteProviderImplCopyWithImpl(_$FavoriteProviderImpl _value,
      $Res Function(_$FavoriteProviderImpl) _then)
      : super(_value, _then);

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? providerId = null,
    Object? providerName = null,
    Object? serviceCategory = null,
    Object? providerPhoto = freezed,
    Object? rating = null,
    Object? reviewCount = null,
    Object? isAvailable = null,
    Object? addedAt = null,
  }) {
    return _then(_$FavoriteProviderImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      providerId: null == providerId
          ? _value.providerId
          : providerId // ignore: cast_nullable_to_non_nullable
              as String,
      providerName: null == providerName
          ? _value.providerName
          : providerName // ignore: cast_nullable_to_non_nullable
              as String,
      serviceCategory: null == serviceCategory
          ? _value.serviceCategory
          : serviceCategory // ignore: cast_nullable_to_non_nullable
              as String,
      providerPhoto: freezed == providerPhoto
          ? _value.providerPhoto
          : providerPhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      rating: null == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      reviewCount: null == reviewCount
          ? _value.reviewCount
          : reviewCount // ignore: cast_nullable_to_non_nullable
              as int,
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      addedAt: null == addedAt
          ? _value.addedAt
          : addedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$FavoriteProviderImpl implements _FavoriteProvider {
  const _$FavoriteProviderImpl(
      {required this.id,
      required this.providerId,
      required this.providerName,
      required this.serviceCategory,
      this.providerPhoto,
      this.rating = 0.0,
      this.reviewCount = 0,
      this.isAvailable = false,
      @DateTimeConverter() required this.addedAt});

  factory _$FavoriteProviderImpl.fromJson(Map<String, dynamic> json) =>
      _$$FavoriteProviderImplFromJson(json);

  @override
  final String id;
  @override
  final String providerId;
  @override
  final String providerName;
  @override
  final String serviceCategory;
  @override
  final String? providerPhoto;
  @override
  @JsonKey()
  final double rating;
  @override
  @JsonKey()
  final int reviewCount;
  @override
  @JsonKey()
  final bool isAvailable;
  @override
  @DateTimeConverter()
  final DateTime addedAt;

  @override
  String toString() {
    return 'FavoriteProvider(id: $id, providerId: $providerId, providerName: $providerName, serviceCategory: $serviceCategory, providerPhoto: $providerPhoto, rating: $rating, reviewCount: $reviewCount, isAvailable: $isAvailable, addedAt: $addedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FavoriteProviderImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.providerName, providerName) ||
                other.providerName == providerName) &&
            (identical(other.serviceCategory, serviceCategory) ||
                other.serviceCategory == serviceCategory) &&
            (identical(other.providerPhoto, providerPhoto) ||
                other.providerPhoto == providerPhoto) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable) &&
            (identical(other.addedAt, addedAt) || other.addedAt == addedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      providerId,
      providerName,
      serviceCategory,
      providerPhoto,
      rating,
      reviewCount,
      isAvailable,
      addedAt);

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FavoriteProviderImplCopyWith<_$FavoriteProviderImpl> get copyWith =>
      __$$FavoriteProviderImplCopyWithImpl<_$FavoriteProviderImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FavoriteProviderImplToJson(
      this,
    );
  }
}

abstract class _FavoriteProvider implements FavoriteProvider {
  const factory _FavoriteProvider(
          {required final String id,
          required final String providerId,
          required final String providerName,
          required final String serviceCategory,
          final String? providerPhoto,
          final double rating,
          final int reviewCount,
          final bool isAvailable,
          @DateTimeConverter() required final DateTime addedAt}) =
      _$FavoriteProviderImpl;

  factory _FavoriteProvider.fromJson(Map<String, dynamic> json) =
      _$FavoriteProviderImpl.fromJson;

  @override
  String get id;
  @override
  String get providerId;
  @override
  String get providerName;
  @override
  String get serviceCategory;
  @override
  String? get providerPhoto;
  @override
  double get rating;
  @override
  int get reviewCount;
  @override
  bool get isAvailable;
  @override
  @DateTimeConverter()
  DateTime get addedAt;

  /// Create a copy of FavoriteProvider
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FavoriteProviderImplCopyWith<_$FavoriteProviderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
