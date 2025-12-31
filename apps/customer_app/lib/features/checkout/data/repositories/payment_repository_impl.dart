import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:customer_app/features/checkout/domain/models/transaction.dart';
import 'package:customer_app/features/checkout/domain/models/payment_request.dart';
import 'package:customer_app/features/checkout/domain/repositories/payment_repository.dart';
import 'package:flutter/foundation.dart';

/// Concrete implementation of PaymentRepository
/// Payments are currently not processed in-app (Razorpay removed).
class PaymentRepositoryImpl implements PaymentRepository {
  final FirebaseFirestore _firestore;

  PaymentRepositoryImpl({
    required FirebaseFirestore firestore,
  })  : _firestore = firestore,
        super();

  @override
  Future<PaymentResponse> initiatePayment(PaymentRequest request) async {
    try {
      // No in-app gateway is configured.
      // We keep this API to avoid breaking callers, but return a failure.
      final now = DateTime.now();
      final docRef = _firestore.collection('transactions').doc();
      final transaction = Transaction(
        id: docRef.id,
        userId: request.customerInfo?['userId']?.toString() ?? 'unknown',
        bookingId: request.bookingId,
        amount: request.amount,
        currency: request.currency,
        status: TransactionStatus.failed,
        paymentMethod: request.paymentMethod,
        createdAt: now,
        completedAt: now,
        failureReason: 'In-app payments are unavailable',
      );
      await docRef.set(transaction.toFirestore());
      return PaymentResponse(
        success: false,
        transactionId: transaction.id,
        status: transaction.status,
        message: transaction.failureReason,
      );
    } catch (e) {
      debugPrint('Error initiating payment: $e');
      rethrow;
    }
  }

  @override
  Future<bool> verifyPayment(PaymentVerification verification) async {
    try {
      // No gateway verification available.
      return false;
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
      return false;
    } catch (e) {
      debugPrint('Error checking payment gateway availability: $e');
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>> getPaymentConfig(PaymentMethod method) async {
    try {
      return {
        'name': method.name,
        'available': false,
        'description': 'In-app payment gateway is not configured',
      };
    } catch (e) {
      debugPrint('Error getting payment config: $e');
      return {};
    }
  }
}
