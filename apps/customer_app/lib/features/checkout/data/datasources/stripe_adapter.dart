import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../../domain/models/transaction.dart';
import '../../domain/models/payment_request.dart';
import '../../domain/repositories/payment_repository.dart';

/// Stripe payment gateway adapter
/// Handles one-time transactions with Stripe
class StripePaymentAdapter implements IPaymentGatewayAdapter {
  final FirebaseFirestore _firestore;
  final String _stripePublishableKey;
  final String _stripeSecretKey;
  
  static const MethodChannel _paymentChannel = MethodChannel('com.homigo.customer/payments');

  StripePaymentAdapter({
    required FirebaseFirestore firestore,
    required String stripePublishableKey,
    required String stripeSecretKey,
  })  : _firestore = firestore,
        _stripePublishableKey = stripePublishableKey,
        _stripeSecretKey = stripeSecretKey;

  @override
  Future<void> initialize() async {
    try {
      await _paymentChannel.invokeMethod('initializeStripe', {
        'publishableKey': _stripePublishableKey,
      });
    } catch (e) {
      debugPrint('Failed to initialize Stripe: $e');
      rethrow;
    }
  }

  @override
  Future<PaymentResponse> processPayment(PaymentRequest request) async {
    try {
      // Create a transaction record first
      final transactionId = _firestore.collection('transactions').doc().id;
      final transactionModel = Transaction(
        id: transactionId,
        userId: '', // Will be set from auth context
        bookingId: request.bookingId,
        amount: request.amount,
        currency: request.currency,
        status: TransactionStatus.pending,
        paymentMethod: PaymentMethod.stripe,
        createdAt: DateTime.now(),
        metadata: {
          'paymentIntentId': null, // Will be filled by Stripe
          ...?request.metadata,
        },
      );

      // Save initial transaction record
      await _firestore.collection('transactions').doc(transactionId).set(
        transactionModel.toFirestore(),
      );

      // Create Stripe Payment Intent via native channel
      final intentResult = await _paymentChannel.invokeMethod('createStripePaymentIntent', {
        'amount': (request.amount * 100).toInt(), // Stripe expects amount in cents
        'currency': request.currency.toLowerCase(),
        'description': request.description,
        'metadata': {
          'transactionId': transactionId,
          'bookingId': request.bookingId,
          ...?request.metadata,
        },
      }) as Map<dynamic, dynamic>;

      final paymentIntentId = intentResult['paymentIntentId'] as String;
      final clientSecret = intentResult['clientSecret'] as String;

      // Present Stripe payment sheet
      final paymentResult = await _paymentChannel.invokeMethod('presentStripePaymentSheet', {
        'clientSecret': clientSecret,
        'publishableKey': _stripePublishableKey,
      }) as Map<dynamic, dynamic>;

      final success = paymentResult['success'] as bool;

      if (success) {
        // Verify payment status from Stripe
        final isVerified = await verifyPayment(
          PaymentVerification(
            paymentGatewayId: paymentIntentId,
            signature: '', // Stripe doesn't use signatures like Razorpay
          ),
        );

        if (isVerified) {
          // Update transaction status to completed
          await _firestore.collection('transactions').doc(transactionId).update({
            'status': 'completed',
            'completedAt': DateTime.now(),
            'paymentGatewayId': paymentIntentId,
            'metadata': {
              'paymentIntentId': paymentIntentId,
              ...?request.metadata,
            },
          });

          return PaymentResponse(
            success: true,
            transactionId: transactionId,
            paymentGatewayId: paymentIntentId,
            status: TransactionStatus.completed,
            message: 'Payment completed successfully',
            rawResponse: Map<String, dynamic>.from(paymentResult),
          );
        }
      }

      // Payment failed
      await _firestore.collection('transactions').doc(transactionId).update({
        'status': 'failed',
        'failureReason': paymentResult['errorMessage'] ?? 'Payment failed',
        'paymentGatewayResponse': jsonEncode(paymentResult),
      });

      return PaymentResponse(
        success: false,
        transactionId: transactionId,
        status: TransactionStatus.failed,
        message: paymentResult['errorMessage'] ?? 'Payment failed',
        rawResponse: Map<String, dynamic>.from(paymentResult),
      );
    } catch (e) {
      debugPrint('Stripe payment error: $e');
      rethrow;
    }
  }

  @override
  Future<bool> verifyPayment(PaymentVerification verification) async {
    try {
      // Query Firestore for payment intent status
      final doc = await _firestore
          .collection('transactions')
          .where('paymentGatewayId', isEqualTo: verification.paymentGatewayId)
          .limit(1)
          .get();

      if (doc.docs.isEmpty) {
        return false;
      }

      final status = doc.docs.first['status'] as String;
      return status == 'completed';
    } catch (e) {
      debugPrint('Stripe verification error: $e');
      return false;
    }
  }

  @override
  Future<bool> refundPayment(String paymentGatewayId, double amount) async {
    try {
      // Call native method to refund via Stripe API
      final result = await _paymentChannel.invokeMethod('refundStripePayment', {
        'paymentIntentId': paymentGatewayId,
        'amount': (amount * 100).toInt(),
        'secretKey': _stripeSecretKey,
      }) as Map<dynamic, dynamic>;

      return result['success'] as bool;
    } catch (e) {
      debugPrint('Stripe refund error: $e');
      return false;
    }
  }

  @override
  Future<TransactionStatus> getPaymentStatus(String paymentGatewayId) async {
    try {
      // Query Firestore for transaction status
      final doc = await _firestore
          .collection('transactions')
          .where('paymentGatewayId', isEqualTo: paymentGatewayId)
          .limit(1)
          .get();

      if (doc.docs.isEmpty) {
        return TransactionStatus.pending;
      }

      final status = doc.docs.first['status'] as String;
      return TransactionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == status,
        orElse: () => TransactionStatus.pending,
      );
    } catch (e) {
      debugPrint('Error getting Stripe payment status: $e');
      return TransactionStatus.pending;
    }
  }
}
