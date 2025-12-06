// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ServiceProvider _$ServiceProviderFromJson(Map<String, dynamic> json) {
  return _ServiceProvider.fromJson(json);
}

/// @nodoc
mixin _$ServiceProvider {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  String? get photoUrl => throw _privateConstructorUsedError;
  double get rating => throw _privateConstructorUsedError;
  int get reviewCount => throw _privateConstructorUsedError;
  bool get isAvailable => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  List<String>? get services => throw _privateConstructorUsedError;
  bool get isVerified => throw _privateConstructorUsedError;
  @DateTimeConverter()
  DateTime? get joinedAt => throw _privateConstructorUsedError;

  /// Serializes this ServiceProvider to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ServiceProvider
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ServiceProviderCopyWith<ServiceProvider> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ServiceProviderCopyWith<$Res> {
  factory $ServiceProviderCopyWith(
          ServiceProvider value, $Res Function(ServiceProvider) then) =
      _$ServiceProviderCopyWithImpl<$Res, ServiceProvider>;
  @useResult
  $Res call(
      {String id,
      String name,
      String category,
      String? photoUrl,
      double rating,
      int reviewCount,
      bool isAvailable,
      String? description,
      List<String>? services,
      bool isVerified,
      @DateTimeConverter() DateTime? joinedAt});
}

/// @nodoc
class _$ServiceProviderCopyWithImpl<$Res, $Val extends ServiceProvider>
    implements $ServiceProviderCopyWith<$Res> {
  _$ServiceProviderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ServiceProvider
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? category = null,
    Object? photoUrl = freezed,
    Object? rating = null,
    Object? reviewCount = null,
    Object? isAvailable = null,
    Object? description = freezed,
    Object? services = freezed,
    Object? isVerified = null,
    Object? joinedAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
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
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      services: freezed == services
          ? _value.services
          : services // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      isVerified: null == isVerified
          ? _value.isVerified
          : isVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      joinedAt: freezed == joinedAt
          ? _value.joinedAt
          : joinedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ServiceProviderImplCopyWith<$Res>
    implements $ServiceProviderCopyWith<$Res> {
  factory _$$ServiceProviderImplCopyWith(_$ServiceProviderImpl value,
          $Res Function(_$ServiceProviderImpl) then) =
      __$$ServiceProviderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String category,
      String? photoUrl,
      double rating,
      int reviewCount,
      bool isAvailable,
      String? description,
      List<String>? services,
      bool isVerified,
      @DateTimeConverter() DateTime? joinedAt});
}

/// @nodoc
class __$$ServiceProviderImplCopyWithImpl<$Res>
    extends _$ServiceProviderCopyWithImpl<$Res, _$ServiceProviderImpl>
    implements _$$ServiceProviderImplCopyWith<$Res> {
  __$$ServiceProviderImplCopyWithImpl(
      _$ServiceProviderImpl _value, $Res Function(_$ServiceProviderImpl) _then)
      : super(_value, _then);

  /// Create a copy of ServiceProvider
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? category = null,
    Object? photoUrl = freezed,
    Object? rating = null,
    Object? reviewCount = null,
    Object? isAvailable = null,
    Object? description = freezed,
    Object? services = freezed,
    Object? isVerified = null,
    Object? joinedAt = freezed,
  }) {
    return _then(_$ServiceProviderImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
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
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      services: freezed == services
          ? _value._services
          : services // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      isVerified: null == isVerified
          ? _value.isVerified
          : isVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      joinedAt: freezed == joinedAt
          ? _value.joinedAt
          : joinedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ServiceProviderImpl implements _ServiceProvider {
  const _$ServiceProviderImpl(
      {required this.id,
      required this.name,
      required this.category,
      this.photoUrl,
      this.rating = 0.0,
      this.reviewCount = 0,
      this.isAvailable = false,
      this.description,
      final List<String>? services,
      this.isVerified = false,
      @DateTimeConverter() this.joinedAt})
      : _services = services;

  factory _$ServiceProviderImpl.fromJson(Map<String, dynamic> json) =>
      _$$ServiceProviderImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String category;
  @override
  final String? photoUrl;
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
  final String? description;
  final List<String>? _services;
  @override
  List<String>? get services {
    final value = _services;
    if (value == null) return null;
    if (_services is EqualUnmodifiableListView) return _services;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  @JsonKey()
  final bool isVerified;
  @override
  @DateTimeConverter()
  final DateTime? joinedAt;

  @override
  String toString() {
    return 'ServiceProvider(id: $id, name: $name, category: $category, photoUrl: $photoUrl, rating: $rating, reviewCount: $reviewCount, isAvailable: $isAvailable, description: $description, services: $services, isVerified: $isVerified, joinedAt: $joinedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServiceProviderImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality().equals(other._services, _services) &&
            (identical(other.isVerified, isVerified) ||
                other.isVerified == isVerified) &&
            (identical(other.joinedAt, joinedAt) ||
                other.joinedAt == joinedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      category,
      photoUrl,
      rating,
      reviewCount,
      isAvailable,
      description,
      const DeepCollectionEquality().hash(_services),
      isVerified,
      joinedAt);

  /// Create a copy of ServiceProvider
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ServiceProviderImplCopyWith<_$ServiceProviderImpl> get copyWith =>
      __$$ServiceProviderImplCopyWithImpl<_$ServiceProviderImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ServiceProviderImplToJson(
      this,
    );
  }
}

abstract class _ServiceProvider implements ServiceProvider {
  const factory _ServiceProvider(
      {required final String id,
      required final String name,
      required final String category,
      final String? photoUrl,
      final double rating,
      final int reviewCount,
      final bool isAvailable,
      final String? description,
      final List<String>? services,
      final bool isVerified,
      @DateTimeConverter() final DateTime? joinedAt}) = _$ServiceProviderImpl;

  factory _ServiceProvider.fromJson(Map<String, dynamic> json) =
      _$ServiceProviderImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get category;
  @override
  String? get photoUrl;
  @override
  double get rating;
  @override
  int get reviewCount;
  @override
  bool get isAvailable;
  @override
  String? get description;
  @override
  List<String>? get services;
  @override
  bool get isVerified;
  @override
  @DateTimeConverter()
  DateTime? get joinedAt;

  /// Create a copy of ServiceProvider
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ServiceProviderImplCopyWith<_$ServiceProviderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
