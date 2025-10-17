import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:customer_app/features/checkout/domain/models/transaction.dart';
import 'package:customer_app/features/checkout/domain/models/payment_request.dart';
import 'package:customer_app/features/checkout/domain/repositories/payment_repository.dart';
import 'package:customer_app/features/checkout/data/datasources/razorpay_adapter.dart';
import 'package:customer_app/features/checkout/data/datasources/stripe_adapter.dart';
import 'package:customer_app/features/checkout/data/repositories/payment_repository_impl.dart';

// ============================================================================
// INFRASTRUCTURE PROVIDERS
// ============================================================================

/// Provides Firebase Firestore instance
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Provides Firebase Auth instance
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Provides current user ID from auth
final currentUserIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth.currentUser?.uid;
});

/// Provides Razorpay adapter
final razorpayAdapterProvider = Provider<RazorpayPaymentAdapter>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return RazorpayPaymentAdapter(
    firestore: firestore,
    razorpayKeyId: 'YOUR_RAZORPAY_KEY_ID', // Load from config
    razorpayKeySecret: 'YOUR_RAZORPAY_KEY_SECRET', // Load from config
  );
});

/// Provides Stripe adapter
final stripeAdapterProvider = Provider<StripePaymentAdapter>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return StripePaymentAdapter(
    firestore: firestore,
    stripePublishableKey: 'YOUR_STRIPE_PUBLISHABLE_KEY', // Load from config
    stripeSecretKey: 'YOUR_STRIPE_SECRET_KEY', // Load from config
  );
});

/// Provides payment repository
final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final razorpay = ref.watch(razorpayAdapterProvider);
  final stripe = ref.watch(stripeAdapterProvider);

  return PaymentRepositoryImpl(
    firestore: firestore,
    razorpayAdapter: razorpay,
    stripeAdapter: stripe,
  );
});

// ============================================================================
// STATE PROVIDERS
// ============================================================================

/// Selected payment method state
final selectedPaymentMethodProvider = StateProvider<PaymentMethod>((ref) {
  return PaymentMethod.razorpay; // Default to Razorpay
});

/// Current payment request state
final currentPaymentRequestProvider = StateProvider<PaymentRequest?>((ref) {
  return null;
});

/// Payment processing state
final isProcessingPaymentProvider = StateProvider<bool>((ref) {
  return false;
});

/// Payment error message state
final paymentErrorProvider = StateProvider<String?>((ref) {
  return null;
});

// ============================================================================
// ASYNC PROVIDERS - REAL-TIME STREAMS
// ============================================================================

/// Stream of user's transaction history
final transactionHistoryProvider = StreamProvider.family<List<Transaction>, String>((ref, userId) async* {
  
  // Listen to transactions from Firestore
  final firestore = ref.watch(firestoreProvider);
  yield* firestore
      .collection('transactions')
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs
            .map((doc) => Transaction.fromFirestore(doc.data()))
            .toList();
      });
});

// ============================================================================
// FUTURE PROVIDERS - ASYNC OPERATIONS
// ============================================================================

/// Initiate payment
final initiatePaymentProvider = FutureProvider.family<PaymentResponse, PaymentRequest>((ref, request) async {
  final paymentRepository = ref.watch(paymentRepositoryProvider);
  
  try {
    final response = await paymentRepository.initiatePayment(request);
    return response;
  } catch (e) {
    debugPrint('Payment error: $e');
    rethrow;
  }
});

/// Get transaction details
final getTransactionProvider = FutureProvider.family<Transaction?, String>((ref, transactionId) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.getTransaction(transactionId);
});

/// Get transaction history
final getTransactionHistoryProvider = FutureProvider.family<List<Transaction>, String>((ref, userId) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.getTransactionHistory(userId);
});

/// Cancel/refund transaction
final cancelTransactionProvider = FutureProvider.family<bool, (String, String)>((ref, params) async {
  final (transactionId, reason) = params;
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.cancelTransaction(transactionId, reason);
});

/// Check payment gateway availability
final isPaymentGatewayAvailableProvider = FutureProvider.family<bool, PaymentMethod>((ref, method) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.isPaymentGatewayAvailable(method);
});

/// Get payment gateway configuration
final paymentGatewayConfigProvider = FutureProvider.family<Map<String, dynamic>, PaymentMethod>((ref, method) async {
  final repository = ref.watch(paymentRepositoryProvider);
  return await repository.getPaymentConfig(method);
});

// ============================================================================
// HELPERS
// ============================================================================

/// Get human-readable transaction status
extension TransactionStatusExt on TransactionStatus {
  String get displayName {
    switch (this) {
      case TransactionStatus.pending:
        return 'Pending';
      case TransactionStatus.processing:
        return 'Processing';
      case TransactionStatus.completed:
        return 'Completed';
      case TransactionStatus.failed:
        return 'Failed';
      case TransactionStatus.cancelled:
        return 'Cancelled';
      case TransactionStatus.refunded:
        return 'Refunded';
      case TransactionStatus.verifying:
        return 'Verifying';
    }
  }

  bool get isSuccess => this == TransactionStatus.completed;
  bool get isFailure => this == TransactionStatus.failed || this == TransactionStatus.cancelled;
  bool get isPending => this == TransactionStatus.pending || this == TransactionStatus.processing || this == TransactionStatus.verifying;
}

/// Get human-readable payment method name
extension PaymentMethodExt on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.razorpay:
        return 'Razorpay';
      case PaymentMethod.stripe:
        return 'Stripe';
    }
  }
}
