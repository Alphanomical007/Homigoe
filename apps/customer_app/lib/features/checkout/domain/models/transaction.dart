/// Transaction model representing a payment transaction in the system
class Transaction {
  final String id;
  final String userId;
  final String bookingId;
  final double amount;
  final String currency;
  final TransactionStatus status;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? paymentGatewayId; // Razorpay order ID or Stripe payment intent ID
  final String? paymentGatewayResponse; // Full gateway response for debugging
  final String? failureReason;
  final String? receiptUrl;
  final Map<String, dynamic>? metadata;

  Transaction({
    required this.id,
    required this.userId,
    required this.bookingId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
    this.completedAt,
    this.paymentGatewayId,
    this.paymentGatewayResponse,
    this.failureReason,
    this.receiptUrl,
    this.metadata,
  });

  /// Create a copy of this Transaction with optional field overrides
  Transaction copyWith({
    String? id,
    String? userId,
    String? bookingId,
    double? amount,
    String? currency,
    TransactionStatus? status,
    PaymentMethod? paymentMethod,
    DateTime? createdAt,
    DateTime? completedAt,
    String? paymentGatewayId,
    String? paymentGatewayResponse,
    String? failureReason,
    String? receiptUrl,
    Map<String, dynamic>? metadata,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bookingId: bookingId ?? this.bookingId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      paymentGatewayId: paymentGatewayId ?? this.paymentGatewayId,
      paymentGatewayResponse: paymentGatewayResponse ?? this.paymentGatewayResponse,
      failureReason: failureReason ?? this.failureReason,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Convert Transaction to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'bookingId': bookingId,
      'amount': amount,
      'currency': currency,
      'status': status.toString().split('.').last,
      'paymentMethod': paymentMethod.toString().split('.').last,
      'createdAt': createdAt,
      'completedAt': completedAt,
      'paymentGatewayId': paymentGatewayId,
      'paymentGatewayResponse': paymentGatewayResponse,
      'failureReason': failureReason,
      'receiptUrl': receiptUrl,
      'metadata': metadata,
    };
  }

  /// Create Transaction from Firestore document
  factory Transaction.fromFirestore(Map<String, dynamic> data) {
    return Transaction(
      id: data['id'] as String,
      userId: data['userId'] as String,
      bookingId: data['bookingId'] as String,
      amount: (data['amount'] as num).toDouble(),
      currency: data['currency'] as String? ?? 'INR',
      status: TransactionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['status'],
        orElse: () => TransactionStatus.pending,
      ),
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.toString().split('.').last == data['paymentMethod'],
        orElse: () => PaymentMethod.razorpay,
      ),
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      completedAt: (data['completedAt'] as dynamic)?.toDate(),
      paymentGatewayId: data['paymentGatewayId'] as String?,
      paymentGatewayResponse: data['paymentGatewayResponse'] as String?,
      failureReason: data['failureReason'] as String?,
      receiptUrl: data['receiptUrl'] as String?,
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Transaction &&
        other.id == id &&
        other.userId == userId &&
        other.bookingId == bookingId &&
        other.amount == amount &&
        other.currency == currency &&
        other.status == status &&
        other.paymentMethod == paymentMethod &&
        other.createdAt == createdAt &&
        other.completedAt == completedAt &&
        other.paymentGatewayId == paymentGatewayId &&
        other.paymentGatewayResponse == paymentGatewayResponse &&
        other.failureReason == failureReason &&
        other.receiptUrl == receiptUrl;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      userId,
      bookingId,
      amount,
      currency,
      status,
      paymentMethod,
      createdAt,
      completedAt,
      paymentGatewayId,
      paymentGatewayResponse,
      failureReason,
      receiptUrl,
    ]);
  }

  @override
  String toString() {
    return 'Transaction(id: $id, userId: $userId, bookingId: $bookingId, amount: $amount, status: $status, paymentMethod: $paymentMethod)';
  }
}

/// Payment status enum representing the state of a transaction
enum TransactionStatus {
  pending,      // Payment initiated, awaiting completion
  processing,   // Payment is being processed by gateway
  completed,    // Payment successful
  failed,       // Payment failed
  cancelled,    // Payment cancelled by user
  refunded,     // Payment refunded
  verifying,    // Waiting for payment verification
}

/// Payment method enum for supported payment processors
enum PaymentMethod {
  razorpay,  // Razorpay payment gateway (for India + international)
  stripe,    // Stripe payment gateway (for international)
}

/// Payment currency enum for supported currencies
enum PaymentCurrency {
  inr,   // Indian Rupee
  usd,   // US Dollar
  eur,   // Euro
  gbp,   // British Pound
  aud,   // Australian Dollar
}

extension PaymentCurrencyCode on PaymentCurrency {
  String get code {
    switch (this) {
      case PaymentCurrency.inr:
        return 'INR';
      case PaymentCurrency.usd:
        return 'USD';
      case PaymentCurrency.eur:
        return 'EUR';
      case PaymentCurrency.gbp:
        return 'GBP';
      case PaymentCurrency.aud:
        return 'AUD';
    }
  }
}
