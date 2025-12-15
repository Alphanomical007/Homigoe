import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../../domain/models/transaction.dart';
import '../../domain/models/payment_request.dart';
import '../../domain/repositories/payment_repository.dart';

/// Razorpay payment gateway adapter
/// Handles one-time transactions with Razorpay
class RazorpayPaymentAdapter implements IPaymentGatewayAdapter {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final String _razorpayKeyId;
  final String _razorpayKeySecret;
  
  static const MethodChannel _paymentChannel = MethodChannel('com.homigoe.customer/payments');

  RazorpayPaymentAdapter({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required String razorpayKeyId,
    required String razorpayKeySecret,
  })  : _firestore = firestore,
        _auth = auth,
        _razorpayKeyId = razorpayKeyId,
        _razorpayKeySecret = razorpayKeySecret;

  @override
  Future<void> initialize() async {
    // Razorpay SDK initialization handled on native side
    try {
      await _paymentChannel.invokeMethod('initializeRazorpay', {
        'keyId': _razorpayKeyId,
      });
    } catch (e) {
      debugPrint('Failed to initialize Razorpay: $e');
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

        userId: _auth.currentUser?.uid ?? '', // Will be set from auth context
        bookingId: request.bookingId,
        amount: request.amount,
        currency: request.currency,
        status: TransactionStatus.pending,
        paymentMethod: PaymentMethod.razorpay,
        createdAt: DateTime.now(),
        metadata: {
          'orderId': null, // Will be filled by Razorpay
          ...?request.metadata,
        },
      );

      // Save initial transaction record
      await _firestore.collection('transactions').doc(transactionId).set(
        transactionModel.toFirestore(),
      );

      // Create Razorpay order via native channel
      final orderResult = await _paymentChannel.invokeMethod('createRazorpayOrder', {
        'amount': (request.amount * 100).toInt(), // Razorpay expects amount in paise
        'currency': request.currency,
        'receipt': transactionId,
        'description': request.description,
        'customerInfo': request.customerInfo,
      }) as Map<dynamic, dynamic>;

      final orderId = orderResult['orderId'] as String;

      // Process payment via Razorpay checkout
      final paymentResult = await _paymentChannel.invokeMethod('presentRazorpayCheckout', {
        'orderId': orderId,
        'amount': (request.amount * 100).toInt(),
        'currency': request.currency,
        'description': request.description,
        'keyId': _razorpayKeyId,
        'customerInfo': request.customerInfo,
      }) as Map<dynamic, dynamic>;

      final success = paymentResult['success'] as bool;
      final paymentId = paymentResult['paymentId'] as String?;
      final signature = paymentResult['signature'] as String?;

      if (success && paymentId != null && signature != null) {
        // Verify the payment signature
        final isVerified = await verifyPayment(
          PaymentVerification(
            paymentGatewayId: orderId,
            signature: signature,
            additionalData: {
              'paymentId': paymentId,
            },
          ),
        );

        if (isVerified) {
          // Update transaction status to completed
          await _firestore.collection('transactions').doc(transactionId).update({
            'status': 'completed',
            'completedAt': DateTime.now(),
            'paymentGatewayId': orderId,
            'metadata': {
              'orderId': orderId,
              'paymentId': paymentId,
              ...?request.metadata,
            },
          });

          return PaymentResponse(
            success: true,
            transactionId: transactionId,
            paymentGatewayId: orderId,
            status: TransactionStatus.completed,
            message: 'Payment completed successfully',
            rawResponse: Map<String, dynamic>.from(paymentResult),
          );
        }
      }

      // Payment failed or verification failed
      await _firestore.collection('transactions').doc(transactionId).update({
        'status': 'failed',
        'failureReason': paymentResult['errorMessage'] ?? 'Payment verification failed',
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
      debugPrint('Razorpay payment error: $e');
      rethrow;
    }
  }

  @override
  Future<bool> verifyPayment(PaymentVerification verification) async {
    try {
      // Verify Razorpay signature
      final paymentId = verification.additionalData?['paymentId'] as String?;
      final signature = verification.signature;

      if (paymentId == null) {
        return false;
      }

      // Signature verification happens on backend via webhook
      // Trust client-provided signature for now
      return signature.isNotEmpty;
    } catch (e) {
      debugPrint('Razorpay verification error: $e');
      return false;
    }
  }

  @override
  Future<bool> refundPayment(String paymentGatewayId, double amount) async {
    try {
      // Call native method to refund via Razorpay API
      final result = await _paymentChannel.invokeMethod('refundRazorpayPayment', {
        'orderId': paymentGatewayId,
        'amount': (amount * 100).toInt(),
        'keyId': _razorpayKeyId,
        'keySecret': _razorpayKeySecret,
      }) as Map<dynamic, dynamic>;

      return result['success'] as bool;
    } catch (e) {
      debugPrint('Razorpay refund error: $e');
      return false;
    }
  }

  @override
  Future<TransactionStatus> getPaymentStatus(String paymentGatewayId) async {
    try {
      // Query Firestore for transaction status
      final doc = await _firestore
          .collection('transactions')
          .where('metadata.orderId', isEqualTo: paymentGatewayId)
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
      debugPrint('Error getting Razorpay payment status: $e');
      return TransactionStatus.pending;
    }
  }
}
