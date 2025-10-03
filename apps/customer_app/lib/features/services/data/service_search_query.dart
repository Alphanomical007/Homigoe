import 'package:cloud_firestore/cloud_firestore.dart';

/// Immutable query description for Firestore-backed service search.
class ServiceSearchQuery {
  const ServiceSearchQuery({
    this.text = '',
    this.minPrice,
    this.maxPrice,
    this.ratingBand,
    this.center,
    this.radiusKm,
  });

  final String text;
  final double? minPrice;
  final double? maxPrice;
  final String? ratingBand;
  final GeoPoint? center;
  final double? radiusKm;

  bool get hasText => text.trim().isNotEmpty;

  bool get hasPriceFilter => minPrice != null || maxPrice != null;

  bool get hasRatingFilter => ratingBand != null && ratingBand!.isNotEmpty;

  bool get hasLocationFilter => center != null && (radiusKm ?? 0) > 0;

  List<String> get tokenizedText {
    final lower = text.trim().toLowerCase();
    if (lower.isEmpty) return const <String>[];
    final parts = lower.split(RegExp(r'\s+')).where((token) => token.isNotEmpty).toList();
    if (parts.isEmpty) return <String>[lower];
    return parts;
  }

  ServiceSearchQuery copyWith({
    String? text,
    double? minPrice,
    double? maxPrice,
    String? ratingBand,
    GeoPoint? center,
    double? radiusKm,
  }) {
    return ServiceSearchQuery(
      text: text ?? this.text,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      ratingBand: ratingBand ?? this.ratingBand,
      center: center ?? this.center,
      radiusKm: radiusKm ?? this.radiusKm,
    );
  }
}
