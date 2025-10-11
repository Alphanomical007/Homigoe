import 'package:cloud_firestore/cloud_firestore.dart';
import 'service_variant.dart';

/// Represents an individual service within a sub-category
/// For example: "Full House Deep Cleaning" under "Cleaning"
class Service {
  final String id;
  final String subCategoryId;
  final String name;
  final String description;
  final double basePrice;
  final int durationMinutes;
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final List<ServiceVariant> variants;
  final int sortOrder;
  final bool isActive;
  final bool isPopular;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Service({
    required this.id,
    required this.subCategoryId,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.durationMinutes,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.variants,
    required this.sortOrder,
    this.isActive = true,
    this.isPopular = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Create from Firestore document
  factory Service.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Service(
      id: doc.id,
      subCategoryId: data['subCategoryId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      basePrice: (data['basePrice'] ?? 0).toDouble(),
      durationMinutes: data['durationMinutes'] ?? 0,
      rating: (data['rating'] ?? 0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      variants: (data['variants'] as List<dynamic>? ?? [])
          .map((v) => ServiceVariant.fromFirestore(v as Map<String, dynamic>))
          .toList(),
      sortOrder: data['sortOrder'] ?? 0,
      isActive: data['isActive'] ?? true,
      isPopular: data['isPopular'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'subCategoryId': subCategoryId,
      'name': name,
      'description': description,
      'basePrice': basePrice,
      'durationMinutes': durationMinutes,
      'rating': rating,
      'reviewCount': reviewCount,
      'imageUrl': imageUrl,
      'variants': variants.map((v) => v.toFirestore()).toList(),
      'sortOrder': sortOrder,
      'isActive': isActive,
      'isPopular': isPopular,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Get formatted duration string
  String get formattedDuration {
    if (durationMinutes < 60) {
      return '$durationMinutes mins';
    }
    final hours = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    if (mins == 0) {
      return '$hours ${hours == 1 ? 'hour' : 'hours'}';
    }
    return '$hours ${hours == 1 ? 'hour' : 'hours'} $mins mins';
  }

  /// Get formatted price string
  String get formattedBasePrice => '\$${basePrice.toStringAsFixed(2)}';

  /// Get formatted rating
  String get formattedRating => rating.toStringAsFixed(1);

  Service copyWith({
    String? id,
    String? subCategoryId,
    String? name,
    String? description,
    double? basePrice,
    int? durationMinutes,
    double? rating,
    int? reviewCount,
    String? imageUrl,
    List<ServiceVariant>? variants,
    int? sortOrder,
    bool? isActive,
    bool? isPopular,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Service(
      id: id ?? this.id,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      imageUrl: imageUrl ?? this.imageUrl,
      variants: variants ?? this.variants,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      isPopular: isPopular ?? this.isPopular,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Service &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Service(id: $id, name: $name, subCategoryId: $subCategoryId)';
}
