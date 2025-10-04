import 'cart_item.dart';

/// Shopping cart model
class Cart {
  final List<CartItem> items;

  const Cart({this.items = const []});

  bool get isEmpty => items.isEmpty;
  
  bool get isNotEmpty => items.isNotEmpty;
  
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  
  int get totalDuration => items.fold(0, (sum, item) => sum + item.totalDuration);
  
  // Calculate tax (18% GST in India)
  double get tax => subtotal * 0.18;
  
  // Platform fee (₹50 flat)
  double get platformFee => 50.0;
  
  double get total => subtotal + tax + platformFee;

  /// Check if a service is already in cart
  bool containsService(String serviceId) {
    return items.any((item) => item.service.id == serviceId);
  }

  /// Get cart item by service ID
  CartItem? getItem(String serviceId) {
    try {
      return items.firstWhere((item) => item.service.id == serviceId);
    } catch (e) {
      return null;
    }
  }

  Cart copyWith({List<CartItem>? items}) {
    return Cart(items: items ?? this.items);
  }
}
