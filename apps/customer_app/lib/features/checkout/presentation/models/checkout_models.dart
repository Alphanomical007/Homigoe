/// Models for checkout flow
class CheckoutItem {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String? imageUrl;
  final double subtotal;

  const CheckoutItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.imageUrl,
    required this.subtotal,
  });

  CheckoutItem copyWith({
    String? id,
    String? name,
    double? price,
    int? quantity,
    String? imageUrl,
    double? subtotal,
  }) {
    return CheckoutItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      subtotal: subtotal ?? this.subtotal,
    );
  }
}

/// Result of checkout process
class CheckoutResult {
  final bool success;
  final String? bookingId;
  final String? transactionId;
  final String? errorMessage;
  final List<CheckoutItem>? items;
  final String? addressLabel;
  final String? addressLine;
  final String? scheduledSlot;
  final String? paymentMethodLabel;
  final double? subtotal;
  final double? gst;
  final double? platformFee;
  final double? discount;
  final double? total;
  final DateTime? createdAt;

  const CheckoutResult({
    required this.success,
    this.bookingId,
    this.transactionId,
    this.errorMessage,
    this.items,
    this.addressLabel,
    this.addressLine,
    this.scheduledSlot,
    this.paymentMethodLabel,
    this.subtotal,
    this.gst,
    this.platformFee,
    this.discount,
    this.total,
    this.createdAt,
  });

  factory CheckoutResult.success({
    required String bookingId,
    String? transactionId,
    List<CheckoutItem>? items,
    String? addressLabel,
    String? addressLine,
    String? scheduledSlot,
    String? paymentMethodLabel,
    double? subtotal,
    double? gst,
    double? platformFee,
    double? discount,
    double? total,
  }) {
    return CheckoutResult(
      success: true,
      bookingId: bookingId,
      transactionId: transactionId,
      items: items,
      addressLabel: addressLabel,
      addressLine: addressLine,
      scheduledSlot: scheduledSlot,
      paymentMethodLabel: paymentMethodLabel,
      subtotal: subtotal,
      gst: gst,
      platformFee: platformFee,
      discount: discount,
      total: total,
      createdAt: DateTime.now(),
    );
  }

  factory CheckoutResult.failure(String errorMessage) {
    return CheckoutResult(
      success: false,
      errorMessage: errorMessage,
    );
  }

  /// Convert to transaction model (placeholder method)
  Map<String, dynamic> toTransaction() {
    return {
      'success': success,
      'bookingId': bookingId,
      'transactionId': transactionId,
      'errorMessage': errorMessage,
      'subtotal': subtotal,
      'total': total,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
