// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_provider.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ServiceProviderImpl _$$ServiceProviderImplFromJson(
        Map<String, dynamic> json) =>
    _$ServiceProviderImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      photoUrl: json['photoUrl'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      isAvailable: json['isAvailable'] as bool? ?? false,
      description: json['description'] as String?,
      services: (json['services'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      isVerified: json['isVerified'] as bool? ?? false,
      joinedAt: const DateTimeConverter().fromJson(json['joinedAt']),
    );

Map<String, dynamic> _$$ServiceProviderImplToJson(
        _$ServiceProviderImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category': instance.category,
      'photoUrl': instance.photoUrl,
      'rating': instance.rating,
      'reviewCount': instance.reviewCount,
      'isAvailable': instance.isAvailable,
      'description': instance.description,
      'services': instance.services,
      'isVerified': instance.isVerified,
      'joinedAt': const DateTimeConverter().toJson(instance.joinedAt),
    };
