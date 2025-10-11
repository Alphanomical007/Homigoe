/// Represents a variant of a service
/// For example: 1BHK, 2BHK, 3BHK for home cleaning
/// Or: Sedan, SUV, Hatchback for car wash
class ServiceVariant {
  final String id;
  final String name;
  final double price;
  final String? description;
  final int sortOrder;

  const ServiceVariant({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.sortOrder = 0,
  });

  /// Create from Firestore map
  factory ServiceVariant.fromFirestore(Map<String, dynamic> data) {
    return ServiceVariant(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      description: data['description'],
      sortOrder: data['sortOrder'] ?? 0,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'sortOrder': sortOrder,
    };
  }

  ServiceVariant copyWith({
    String? id,
    String? name,
    double? price,
    String? description,
    int? sortOrder,
  }) {
    return ServiceVariant(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceVariant &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'ServiceVariant(id: $id, name: $name, price: \$$price)';
}
