import '../../../services/domain/models/sub_service.dart';
import 'service_variant.dart';

/// Represents an actual bookable service under a sub-category.
class Service {
  final String id;
  final String subCategoryId;
  final String name;
  final String description;
  final String imageUrl;
  final List<String> images;
  final double basePrice;
  final int durationMinutes;
  final double rating;
  final int reviewCount;
  final bool isPopular;
  final bool isNew;
  final bool isRemote;
  final List<String> includes;
  final List<String> badges;
  final List<ServiceVariant> variants;
  final int sortOrder;

  const Service({
    required this.id,
    required this.subCategoryId,
    required this.name,
    required this.description,
    required this.imageUrl,
    this.images = const [],
    required this.basePrice,
    required this.durationMinutes,
    this.rating = 0,
    this.reviewCount = 0,
    this.isPopular = false,
    this.isNew = false,
    this.isRemote = false,
    this.includes = const [],
    this.badges = const [],
    this.variants = const [],
    this.sortOrder = 0,
  });

  /// Returns valid images for the gallery. Falls back to default [imageUrl] if empty.
  List<String> get galleryImages =>
      images.isNotEmpty ? images : [imageUrl];

  bool get hasVariants => variants.isNotEmpty;

  ServiceVariant? get defaultVariant {
    if (variants.isEmpty) return null;
    return variants.firstWhere(
      (variant) => variant.isDefault,
      orElse: () => variants.first,
    );
  }

  String get formattedRating {
    if (reviewCount <= 0 || rating <= 0) {
      return 'New';
    }
    return '${rating.toStringAsFixed(1)}★ ($reviewCount)';
  }

  String get formattedPrice => '₹${basePrice.toStringAsFixed(0)}';

  String get formattedDuration {
    if (durationMinutes < 60) {
      return '$durationMinutes min';
    }
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    if (minutes == 0) return '$hours hr';
    return '$hours hr $minutes min';
  }

  /// Returns a display price for the provided [variant].
  String priceLabelFor(ServiceVariant? variant) {
    final price = variant?.price ?? basePrice;
    return '₹${price.toStringAsFixed(0)}';
  }

  /// Creates a cart-compatible [SubService].
  SubService toSubService({ServiceVariant? variant, String? overrideId}) {
    final targetVariant = variant ?? defaultVariant;
    final cartId = overrideId ?? _cartItemIdForVariant(targetVariant);
    final price = targetVariant?.price ?? basePrice;
    final duration = targetVariant?.durationMinutes ?? durationMinutes;

    return SubService(
      id: cartId,
      parentServiceId: subCategoryId,
      name: targetVariant == null ? name : '$name • ${targetVariant.name}',
      description: description,
      price: price,
      durationMinutes: duration,
      imageUrl: imageUrl,
      isPopular: isPopular,
    );
  }

  /// Generates a stable cart item ID for a [variant].
  String _cartItemIdForVariant(ServiceVariant? variant) {
    if (variant == null) return id;
    return '$id::${variant.id}';
  }

  Service copyWith({
    String? id,
    String? subCategoryId,
    String? name,
    String? description,
    String? imageUrl,
    List<String>? images,
    double? basePrice,
    int? durationMinutes,
    double? rating,
    int? reviewCount,
    bool? isPopular,
    bool? isNew,
    bool? isRemote,
    List<String>? includes,
    List<String>? badges,
    List<ServiceVariant>? variants,
    int? sortOrder,
  }) {
    return Service(
      id: id ?? this.id,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      basePrice: basePrice ?? this.basePrice,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isPopular: isPopular ?? this.isPopular,
      isNew: isNew ?? this.isNew,
      isRemote: isRemote ?? this.isRemote,
      includes: includes ?? this.includes,
      badges: badges ?? this.badges,
      variants: variants ?? this.variants,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
