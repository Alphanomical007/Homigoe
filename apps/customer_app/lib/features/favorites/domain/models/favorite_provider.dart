import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'favorite_provider.freezed.dart';
part 'favorite_provider.g.dart';

@freezed
class FavoriteProvider with _$FavoriteProvider {
  const factory FavoriteProvider({
    required String id,
    required String providerId,
    required String providerName,
    required String serviceCategory,
    String? providerPhoto,
    @Default(0.0) double rating,
    @Default(0) int reviewCount,
    @Default(false) bool isAvailable,
    @DateTimeConverter() required DateTime addedAt,
  }) = _FavoriteProvider;

  factory FavoriteProvider.fromJson(Map<String, dynamic> json) =>
      _$FavoriteProviderFromJson(json);

  factory FavoriteProvider.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FavoriteProvider.fromJson({
      'id': doc.id,
      ...data,
    });
  }
}

class DateTimeConverter implements JsonConverter<DateTime, Timestamp> {
  const DateTimeConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}
