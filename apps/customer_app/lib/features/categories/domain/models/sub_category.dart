import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a sub-category within a main category
/// For example: "Women's Salon" under "Personal Care"
class SubCategory {
  final String id;
  final String mainCategoryId;
  final String name;
  final String description;
  final String imageUrl;
  final int sortOrder;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SubCategory({
    required this.id,
    required this.mainCategoryId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.sortOrder,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  /// Create from Firestore document
  factory SubCategory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SubCategory(
      id: doc.id,
      mainCategoryId: data['mainCategoryId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      sortOrder: data['sortOrder'] ?? 0,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'mainCategoryId': mainCategoryId,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  SubCategory copyWith({
    String? id,
    String? mainCategoryId,
    String? name,
    String? description,
    String? imageUrl,
    int? sortOrder,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SubCategory(
      id: id ?? this.id,
      mainCategoryId: mainCategoryId ?? this.mainCategoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubCategory &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'SubCategory(id: $id, name: $name, mainCategoryId: $mainCategoryId)';
}

/// Demo data for sub-categories
class SubCategoryData {
  static const List<SubCategory> demoSubCategories = [
    // Home Services Sub-categories
    SubCategory(
      id: 'cleaning',
      mainCategoryId: 'home_services',
      name: 'Cleaning',
      description: 'Deep cleaning and housekeeping',
      imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=400',
      sortOrder: 1,
    ),
    SubCategory(
      id: 'ac_services',
      mainCategoryId: 'home_services',
      name: 'AC Services',
      description: 'AC installation, repair, and maintenance',
      imageUrl: 'https://images.unsplash.com/photo-1607400201889-565b1ee75f8e?w=400',
      sortOrder: 2,
    ),
    SubCategory(
      id: 'plumbing',
      mainCategoryId: 'home_services',
      name: 'Plumbing',
      description: 'Pipe repairs, installations, and maintenance',
      imageUrl: 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=400',
      sortOrder: 3,
    ),
    SubCategory(
      id: 'electrical',
      mainCategoryId: 'home_services',
      name: 'Electrical',
      description: 'Wiring, fixtures, and electrical repairs',
      imageUrl: 'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=400',
      sortOrder: 4,
    ),
    SubCategory(
      id: 'painting',
      mainCategoryId: 'home_services',
      name: 'Painting',
      description: 'Interior and exterior painting services',
      imageUrl: 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?w=400',
      sortOrder: 5,
    ),
    SubCategory(
      id: 'carpentry',
      mainCategoryId: 'home_services',
      name: 'Carpentry',
      description: 'Furniture repair and custom woodwork',
      imageUrl: 'https://images.unsplash.com/photo-1617458227469-fa19d7d86e86?w=400',
      sortOrder: 6,
    ),

    // Personal Care Sub-categories
    SubCategory(
      id: 'womens_salon',
      mainCategoryId: 'personal_care',
      name: "Women's Salon",
      description: 'Hair, makeup, and beauty services',
      imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=400',
      sortOrder: 1,
    ),
    SubCategory(
      id: 'mens_salon',
      mainCategoryId: 'personal_care',
      name: "Men's Salon",
      description: 'Haircut, beard, and grooming',
      imageUrl: 'https://images.unsplash.com/photo-1621605815971-fbc98d665033?w=400',
      sortOrder: 2,
    ),
    SubCategory(
      id: 'spa',
      mainCategoryId: 'personal_care',
      name: 'Spa & Massage',
      description: 'Relaxation and therapeutic treatments',
      imageUrl: 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=400',
      sortOrder: 3,
    ),

    // Car Wash Sub-categories
    SubCategory(
      id: 'exterior_wash',
      mainCategoryId: 'car_wash',
      name: 'Exterior Wash',
      description: 'Professional car exterior cleaning',
      imageUrl: 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?w=400',
      sortOrder: 1,
    ),
    SubCategory(
      id: 'interior_detailing',
      mainCategoryId: 'car_wash',
      name: 'Interior Detailing',
      description: 'Deep cleaning of car interiors',
      imageUrl: 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=400',
      sortOrder: 2,
    ),
    SubCategory(
      id: 'full_service',
      mainCategoryId: 'car_wash',
      name: 'Full Service',
      description: 'Complete car wash and detailing',
      imageUrl: 'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f?w=400',
      sortOrder: 3,
    ),

    // Delivery & Moving Sub-categories
    SubCategory(
      id: 'package_delivery',
      mainCategoryId: 'delivery',
      name: 'Package Delivery',
      description: 'Same-day and scheduled deliveries',
      imageUrl: 'https://images.unsplash.com/photo-1566576721346-d4a3b4eaeb55?w=400',
      sortOrder: 1,
    ),
    SubCategory(
      id: 'home_shifting',
      mainCategoryId: 'delivery',
      name: 'Home Shifting',
      description: 'Professional relocation services',
      imageUrl: 'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=400',
      sortOrder: 2,
    ),

    // Installation & Repair Sub-categories
    SubCategory(
      id: 'appliance_installation',
      mainCategoryId: 'installation',
      name: 'Appliance Installation',
      description: 'Install washing machines, fridges, etc.',
      imageUrl: 'https://images.unsplash.com/photo-1581092160562-40aa08e78837?w=400',
      sortOrder: 1,
    ),
    SubCategory(
      id: 'tv_mounting',
      mainCategoryId: 'installation',
      name: 'TV & Electronics',
      description: 'TV mounting and setup services',
      imageUrl: 'https://images.unsplash.com/photo-1593784991095-a205069470b6?w=400',
      sortOrder: 2,
    ),
  ];

  /// Get sub-categories for a specific main category
  static List<SubCategory> getForMainCategory(String mainCategoryId) {
    return demoSubCategories
        .where((subCat) => subCat.mainCategoryId == mainCategoryId)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }
}
