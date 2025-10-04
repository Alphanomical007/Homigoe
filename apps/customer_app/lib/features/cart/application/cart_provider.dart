import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/models/cart.dart';
import '../domain/models/cart_item.dart';
import '../../services/domain/models/sub_service.dart';

/// Cart state notifier
class CartNotifier extends StateNotifier<Cart> {
  CartNotifier() : super(const Cart());

  /// Add item to cart
  void addItem(SubService service, {int quantity = 1}) {
    final items = List<CartItem>.from(state.items);
    
    // Check if item already exists
    final existingIndex = items.indexWhere((item) => item.service.id == service.id);
    
    if (existingIndex >= 0) {
      // Update quantity
      items[existingIndex] = items[existingIndex].copyWith(
        quantity: items[existingIndex].quantity + quantity,
      );
    } else {
      // Add new item
      items.add(CartItem(service: service, quantity: quantity));
    }
    
    state = Cart(items: items);
  }

  /// Remove item from cart
  void removeItem(String serviceId) {
    final items = state.items.where((item) => item.service.id != serviceId).toList();
    state = Cart(items: items);
  }

  /// Update item quantity
  void updateQuantity(String serviceId, int quantity) {
    if (quantity <= 0) {
      removeItem(serviceId);
      return;
    }
    
    final items = state.items.map((item) {
      if (item.service.id == serviceId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();
    
    state = Cart(items: items);
  }

  /// Increment item quantity
  void incrementQuantity(String serviceId) {
    final item = state.getItem(serviceId);
    if (item != null) {
      updateQuantity(serviceId, item.quantity + 1);
    }
  }

  /// Decrement item quantity
  void decrementQuantity(String serviceId) {
    final item = state.getItem(serviceId);
    if (item != null) {
      updateQuantity(serviceId, item.quantity - 1);
    }
  }

  /// Clear cart
  void clear() {
    state = const Cart();
  }
}

/// Cart provider
final cartProvider = StateNotifierProvider<CartNotifier, Cart>((ref) {
  return CartNotifier();
});

/// Provider to check if cart has items
final cartHasItemsProvider = Provider<bool>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.isNotEmpty;
});

/// Provider for item count badge
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.itemCount;
});

/// Provider for total price
final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.total;
});
