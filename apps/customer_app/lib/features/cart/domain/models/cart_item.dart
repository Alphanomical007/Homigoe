import '../../../services/domain/models/sub_service.dart';

/// Item in the shopping cart
class CartItem {
  final SubService service;
  final int quantity;

  const CartItem({
    required this.service,
    this.quantity = 1,
  });

  double get totalPrice => service.price * quantity;
  
  int get totalDuration => service.durationMinutes * quantity;

  CartItem copyWith({
    SubService? service,
    int? quantity,
  }) {
    return CartItem(
      service: service ?? this.service,
      quantity: quantity ?? this.quantity,
    );
  }
}
