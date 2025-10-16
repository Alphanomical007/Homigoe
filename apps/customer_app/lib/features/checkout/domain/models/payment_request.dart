import 'transaction.dart';

/// Payment request model used for initiating a payment
class PaymentRequest {
  final String bookingId;
  final double amount;
  final String currency;
  final PaymentMethod paymentMethod;
  final String description;
  final String? orderId;
  final Map<String, dynamic>? customerInfo;
  final Map<String, dynamic>? metadata;

  PaymentRequest({
    required this.bookingId,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.description,
    this.orderId,
    this.customerInfo,
    this.metadata,
  });

  /// Create a copy with optional field overrides
  PaymentRequest copyWith({
    String? bookingId,
    double? amount,
    String? currency,
    PaymentMethod? paymentMethod,
    String? description,
    String? orderId,
    Map<String, dynamic>? customerInfo,
    Map<String, dynamic>? metadata,
  }) {
    return PaymentRequest(
      bookingId: bookingId ?? this.bookingId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      orderId: orderId ?? this.orderId,
      customerInfo: customerInfo ?? this.customerInfo,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentRequest &&
        other.bookingId == bookingId &&
        other.amount == amount &&
        other.currency == currency &&
        other.paymentMethod == paymentMethod &&
        other.description == description;
  }

  @override
  int get hashCode {
    return Object.hash(bookingId, amount, currency, paymentMethod, description);
  }

  @override
  String toString() {
    return 'PaymentRequest(bookingId: $bookingId, amount: $amount, paymentMethod: $paymentMethod)';
  }
}

/// Payment response model returned after payment processing
class PaymentResponse {
  final bool success;
  final String transactionId;
  final String? paymentGatewayId;
  final TransactionStatus status;
  final String? message;
  final Map<String, dynamic>? rawResponse;
  final String? receiptUrl;

  PaymentResponse({
    required this.success,
    required this.transactionId,
    this.paymentGatewayId,
    required this.status,
    this.message,
    this.rawResponse,
    this.receiptUrl,
  });

  @override
  String toString() {
    return 'PaymentResponse(success: $success, transactionId: $transactionId, status: $status)';
  }
}

/// Payment verification model for verifying completed payments
class PaymentVerification {
  final String paymentGatewayId;
  final String signature;
  final Map<String, dynamic>? additionalData;

  PaymentVerification({
    required this.paymentGatewayId,
    required this.signature,
    this.additionalData,
  });

  /// For Razorpay: paymentGatewayId = orderId, signature = razorpay_signature
  /// For Stripe: paymentGatewayId = paymentIntentId, signature = not applicable (webhook validates)
}
