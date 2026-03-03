import 'package:cloud_firestore/cloud_firestore.dart';

enum SearchSortBy {
  relevance,
  nearest,
  rating,
  priceLow,
  priceHigh,
}

extension SearchSortByValue on SearchSortBy {
  String get value {
    switch (this) {
      case SearchSortBy.nearest:
        return 'nearest';
      case SearchSortBy.rating:
        return 'rating';
      case SearchSortBy.priceLow:
        return 'price_low';
      case SearchSortBy.priceHigh:
        return 'price_high';
      case SearchSortBy.relevance:
        return 'relevance';
    }
  }
}

SearchSortBy searchSortByFromValue(String? value) {
  switch ((value ?? '').trim().toLowerCase()) {
    case 'nearest':
      return SearchSortBy.nearest;
    case 'rating':
      return SearchSortBy.rating;
    case 'price_low':
      return SearchSortBy.priceLow;
    case 'price_high':
      return SearchSortBy.priceHigh;
    case 'relevance':
    default:
      return SearchSortBy.relevance;
  }
}

/// Immutable query description for Firestore-backed service search.
class ServiceSearchQuery {
  const ServiceSearchQuery({
    this.text = '',
    this.area = '',
    this.minPrice,
    this.maxPrice,
    this.ratingBand,
    this.center,
    this.radiusKm,
    this.availableToday = false,
    this.sortBy = SearchSortBy.relevance,
    this.preferredProviderId,
  });

  // ... (existing properties)

  // ... (existing getters)

  bool get hasFilter =>
      hasPriceFilter ||
      hasRatingFilter ||
      hasLocationFilter ||
      hasArea ||
      availableToday;

  // ... (existing methods)

  ServiceSearchQuery copyWith({
    String? text,
    String? area,
    double? minPrice,
    double? maxPrice,
    String? ratingBand,
    GeoPoint? center,
    double? radiusKm,
    bool? availableToday,
    SearchSortBy? sortBy,
    String? preferredProviderId,
  }) {
    return ServiceSearchQuery(
      text: text ?? this.text,
      area: area ?? this.area,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      ratingBand: ratingBand ?? this.ratingBand,
      center: center ?? this.center,
      radiusKm: radiusKm ?? this.radiusKm,
      availableToday: availableToday ?? this.availableToday,
      sortBy: sortBy ?? this.sortBy,
      preferredProviderId: preferredProviderId ?? this.preferredProviderId,
    );
  }

  final String text;
  final String area;
  final double? minPrice;
  final double? maxPrice;
  final String? ratingBand;
  final GeoPoint? center;
  final double? radiusKm;
  final bool availableToday;
  final SearchSortBy sortBy;
  final String? preferredProviderId;

  bool get hasText => text.trim().isNotEmpty;

  bool get hasArea => area.trim().isNotEmpty;

  bool get hasPriceFilter => minPrice != null || maxPrice != null;

  bool get hasRatingFilter => ratingBand != null && ratingBand!.isNotEmpty;

  bool get hasLocationFilter => center != null && (radiusKm ?? 0) > 0;

  bool get hasPreferredProvider =>
      preferredProviderId != null && preferredProviderId!.trim().isNotEmpty;

  List<String> get tokenizedText {
    final lower = text.trim().toLowerCase();
    if (lower.isEmpty) return const <String>[];
    final parts = lower.split(RegExp(r'\s+')).where((token) => token.isNotEmpty).toList();
    if (parts.isEmpty) return <String>[lower];
    return parts;
  }

  List<String> get tokenizedArea {
    final lower = area.trim().toLowerCase();
    if (lower.isEmpty) return const <String>[];
    final parts = lower.split(RegExp(r'\s+')).where((token) => token.isNotEmpty).toList();
    if (parts.isEmpty) return <String>[lower];
    return parts;
  }

  List<String> get searchTokens {
    final merged = <String>{};
    merged.addAll(tokenizedText);
    merged.addAll(tokenizedArea);
    return merged.toList(growable: false);
  }
}
