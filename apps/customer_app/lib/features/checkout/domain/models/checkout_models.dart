class CheckoutItem {
  final String id;
  final String name;
  final double subtotal;
  final String? serviceCategory;

  CheckoutItem({
    required this.id,
    required this.name,
    required this.subtotal,
    this.price = 0,
    this.quantity = 1,
    this.imageUrl,
    this.serviceCategory,
  });

  final double price;
  final int quantity;
  final String? imageUrl;
}

class CheckoutResult {
  final bool success;
  final String bookingId;
  final String transactionId;
  final List<CheckoutItem> items;
  final String? addressLabel;
  final String? addressLine;
  final String? scheduledSlot;
  final String? paymentMethodLabel;
  final double subtotal;
  final double gst;
  final double platformFee;
  final double discount;
  final double total;
  final DateTime createdAt;

  CheckoutResult({
    required this.success,
    required this.bookingId,
    required this.transactionId,
    required this.items,
    this.addressLabel,
    this.addressLine,
    this.scheduledSlot,
    this.paymentMethodLabel,
    required this.subtotal,
    required this.gst,
    required this.platformFee,
    required this.discount,
    required this.total,
    required this.createdAt,
  });
}

class TimeSlot {
  final String id;
  final String label;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  const TimeSlot({
    required this.id,
    required this.label,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });
}
