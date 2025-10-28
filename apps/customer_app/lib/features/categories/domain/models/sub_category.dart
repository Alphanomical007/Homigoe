import 'service.dart';

/// Represents a second-level category underneath a main category.
class SubCategory {
  final String id;
  final String parentCategoryId;
  final String name;
  final String description;
  final String imageUrl;
  final int displayOrder;
  final bool isActive;
  final List<String> highlights;
  final List<Service> services;

  const SubCategory({
    required this.id,
    required this.parentCategoryId,
    required this.name,
    required this.description,
    required this.imageUrl,
    this.displayOrder = 0,
    this.isActive = true,
    this.highlights = const [],
    this.services = const [],
  });

  bool get hasServices => services.isNotEmpty;

  Service? findServiceById(String serviceId) {
    try {
      return services.firstWhere((service) => service.id == serviceId);
    } catch (_) {
      return null;
    }
  }

  SubCategory copyWith({
    String? id,
    String? parentCategoryId,
    String? name,
    String? description,
    String? imageUrl,
    int? displayOrder,
    bool? isActive,
    List<String>? highlights,
    List<Service>? services,
  }) {
    return SubCategory(
      id: id ?? this.id,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      highlights: highlights ?? this.highlights,
      services: services ?? this.services,
    );
  }
}
