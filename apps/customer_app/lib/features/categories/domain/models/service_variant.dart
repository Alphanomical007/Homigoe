/// Represents a pricing or configuration option for a service.
class ServiceVariant {
  final String id;
  final String name;
  final String? description;
  final double price;
  final int? durationMinutes;
  final bool isDefault;
  final int sortOrder;

  const ServiceVariant({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.durationMinutes,
    this.isDefault = false,
    this.sortOrder = 0,
  });

  /// Returns a copy with new values.
  ServiceVariant copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    int? durationMinutes,
    bool? isDefault,
    int? sortOrder,
  }) {
    return ServiceVariant(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isDefault: isDefault ?? this.isDefault,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  String toString() =>
      'ServiceVariant(id: $id, name: $name, price: $price, isDefault: $isDefault)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ServiceVariant &&
        other.id == id &&
        other.name == name &&
        other.price == price &&
        other.description == description &&
        other.durationMinutes == durationMinutes &&
        other.isDefault == isDefault &&
        other.sortOrder == sortOrder;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        description,
        price,
        durationMinutes,
        isDefault,
        sortOrder,
      );
}
