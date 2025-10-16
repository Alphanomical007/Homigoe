import '../models/transaction.dart';
import '../models/payment_request.dart';

/// Abstract repository for payment operations
/// Handles both Razorpay and Stripe payment processing
abstract class PaymentRepository {
  /// Initiate a payment for a booking
  /// Returns PaymentResponse with transaction details and payment gateway response
  Future<PaymentResponse> initiatePayment(PaymentRequest request);

  /// Verify a completed payment from webhook or callback
  /// Used for server-side verification of payment success
  Future<bool> verifyPayment(PaymentVerification verification);

  /// Get transaction history for a user
  /// Returns list of transactions ordered by most recent first
  Future<List<Transaction>> getTransactionHistory(String userId, {int limit = 50});

  /// Get a specific transaction by ID
  Future<Transaction?> getTransaction(String transactionId);

  /// Cancel or refund a transaction
  /// Note: Refunds may be limited based on payment gateway policies
  Future<bool> cancelTransaction(String transactionId, String reason);

  /// Check if payment gateway is available
  /// Useful for fallback logic or offline mode
  Future<bool> isPaymentGatewayAvailable(PaymentMethod method);

  /// Get payment gateway configuration (sanitized, no secrets)
  Future<Map<String, dynamic>> getPaymentConfig(PaymentMethod method);
}

/// Request wrapper for payment gateway responses
abstract class IPaymentGatewayAdapter {
  /// Initialize the payment gateway with configuration
  Future<void> initialize();

  /// Process a payment request
  Future<PaymentResponse> processPayment(PaymentRequest request);

  /// Verify a payment after completion
  Future<bool> verifyPayment(PaymentVerification verification);

  /// Refund a payment
  Future<bool> refundPayment(String paymentGatewayId, double amount);

  /// Get payment status from gateway
  Future<TransactionStatus> getPaymentStatus(String paymentGatewayId);
}
