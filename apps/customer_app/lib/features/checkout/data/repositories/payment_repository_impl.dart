import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:customer_app/features/checkout/domain/models/transaction.dart';
import 'package:customer_app/features/checkout/domain/models/payment_request.dart';
import 'package:customer_app/features/checkout/domain/repositories/payment_repository.dart';
import 'package:flutter/foundation.dart';
import '../datasources/razorpay_adapter.dart';
import 'package:customer_app/features/checkout/data/datasources/stripe_adapter.dart';

/// Concrete implementation of PaymentRepository
/// Supports both Razorpay and Stripe payment gateways
class PaymentRepositoryImpl implements PaymentRepository {
  final FirebaseFirestore _firestore;
  final RazorpayPaymentAdapter _razorpayAdapter;
  final StripePaymentAdapter _stripeAdapter;

  PaymentRepositoryImpl({
    required FirebaseFirestore firestore,
    required RazorpayPaymentAdapter razorpayAdapter,
    required StripePaymentAdapter stripeAdapter,
  })  : _firestore = firestore,
        _razorpayAdapter = razorpayAdapter,
        _stripeAdapter = stripeAdapter;

  @override
  Future<PaymentResponse> initiatePayment(PaymentRequest request) async {
    try {
      // Delegate to appropriate adapter based on payment method
      switch (request.paymentMethod) {
        case PaymentMethod.razorpay:
          return await _razorpayAdapter.processPayment(request);
        case PaymentMethod.stripe:
          return await _stripeAdapter.processPayment(request);
      }
    } catch (e) {
      debugPrint('Error initiating payment: $e');
      rethrow;
    }
  }

  @override
  Future<bool> verifyPayment(PaymentVerification verification) async {
    try {
      // Try Razorpay verification first, then Stripe
      // In production, this should check the transaction record for the gateway type
      bool result = await _razorpayAdapter.verifyPayment(verification);
      if (!result) {
        result = await _stripeAdapter.verifyPayment(verification);
      }
      return result;
    } catch (e) {
      debugPrint('Error verifying payment: $e');
      return false;
    }
  }

  @override
  Future<List<Transaction>> getTransactionHistory(String userId, {int limit = 50}) async {
    try {
      final querySnapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => Transaction.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error fetching transaction history: $e');
      return [];
    }
  }

  @override
  Future<Transaction?> getTransaction(String transactionId) async {
    try {
      final doc = await _firestore
          .collection('transactions')
          .doc(transactionId)
          .get();

      if (!doc.exists) {
        return null;
      }

      return Transaction.fromFirestore(doc.data() as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error fetching transaction: $e');
      return null;
    }
  }

  @override
  Future<bool> cancelTransaction(String transactionId, String reason) async {
    try {
      final transaction = await getTransaction(transactionId);
      
      if (transaction == null) {
        return false;
      }

      // Only allow cancellation of pending transactions
      if (transaction.status != TransactionStatus.pending) {
        // For completed transactions, initiate refund
        if (transaction.paymentGatewayId != null && transaction.status == TransactionStatus.completed) {
          bool refundSuccess = false;
          switch (transaction.paymentMethod) {
            case PaymentMethod.razorpay:
              refundSuccess = await _razorpayAdapter.refundPayment(
                transaction.paymentGatewayId!,
                transaction.amount,
              );
              break;
            case PaymentMethod.stripe:
              refundSuccess = await _stripeAdapter.refundPayment(
                transaction.paymentGatewayId!,
                transaction.amount,
              );
              break;
          }
          
          if (refundSuccess) {
            await _firestore.collection('transactions').doc(transactionId).update({
              'status': 'refunded',
              'failureReason': reason,
            });
          }
          return refundSuccess;
        }
        return false;
      }

      // Cancel pending transaction
      await _firestore.collection('transactions').doc(transactionId).update({
        'status': 'cancelled',
        'failureReason': reason,
      });

      return true;
    } catch (e) {
      debugPrint('Error cancelling transaction: $e');
      return false;
    }
  }

  @override
  Future<bool> isPaymentGatewayAvailable(PaymentMethod method) async {
    try {
      // Check if payment gateway credentials are configured
      // In production, make an actual health check call to the gateway
      switch (method) {
        case PaymentMethod.razorpay:
          // Assume Razorpay is always available if app is running
          return true;
        case PaymentMethod.stripe:
          // Assume Stripe is always available if app is running
          return true;
      }
    } catch (e) {
      debugPrint('Error checking payment gateway availability: $e');
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>> getPaymentConfig(PaymentMethod method) async {
    try {
      switch (method) {
        case PaymentMethod.razorpay:
          return {
            'name': 'Razorpay',
            'available': true,
            'description': 'Pay using Razorpay - India & International',
            'iconUrl': 'assets/images/razorpay_logo.png',
            'supportedCurrencies': ['INR', 'USD'],
          };
        case PaymentMethod.stripe:
          return {
            'name': 'Stripe',
            'available': true,
            'description': 'Pay using Stripe - International',
            'iconUrl': 'assets/images/stripe_logo.png',
            'supportedCurrencies': ['USD', 'EUR', 'GBP', 'AUD'],
          };
      }
    } catch (e) {
      debugPrint('Error getting payment config: $e');
      return {};
    }
  }
}
