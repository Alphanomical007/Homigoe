// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_provider.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FavoriteProviderImpl _$$FavoriteProviderImplFromJson(
        Map<String, dynamic> json) =>
    _$FavoriteProviderImpl(
      id: json['id'] as String,
      providerId: json['providerId'] as String,
      providerName: json['providerName'] as String,
      serviceCategory: json['serviceCategory'] as String,
      providerPhoto: json['providerPhoto'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      isAvailable: json['isAvailable'] as bool? ?? false,
      addedAt: const DateTimeConverter().fromJson(json['addedAt'] as Timestamp),
    );

Map<String, dynamic> _$$FavoriteProviderImplToJson(
        _$FavoriteProviderImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'providerId': instance.providerId,
      'providerName': instance.providerName,
      'serviceCategory': instance.serviceCategory,
      'providerPhoto': instance.providerPhoto,
      'rating': instance.rating,
      'reviewCount': instance.reviewCount,
      'isAvailable': instance.isAvailable,
      'addedAt': const DateTimeConverter().toJson(instance.addedAt),
    };
