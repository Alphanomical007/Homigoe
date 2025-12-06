import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';

class RazorpayService {
  late Razorpay _razorpay;
  Function(PaymentSuccessResponse)? _onSuccess;
  Function(PaymentFailureResponse)? _onFailure;
  Function(ExternalWalletResponse)? _onExternalWallet;

  RazorpayService() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void init({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
    Function(ExternalWalletResponse)? onExternalWallet,
  }) {
    _onSuccess = onSuccess;
    _onFailure = onFailure;
    _onExternalWallet = onExternalWallet;
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (_onSuccess != null) {
      _onSuccess!(response);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (_onFailure != null) {
      _onFailure!(response);
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (_onExternalWallet != null) {
      _onExternalWallet!(response);
    }
  }

  /// Opens Razorpay checkout
  /// [amount] is in standard currency units (e.g. Rupees), NOT paise.
  Future<void> openCheckout({
    required double amount,
    required String contact,
    required String email,
    required String orderId, // Razorpay Order ID from backend
    String currency = 'INR',
    String? description,
    String? name = 'Homigoe',
  }) async {
    // Razorpay expects amount in smallest currency unit (paise)
    final amountInPaise = (amount * 100).toInt();

    var options = {
      'key': 'rzp_test_placeholder', // Use your public key here from env/config
      'amount': amountInPaise,
      'name': name,
      'description': description ?? 'Payment for Order',
      'order_id': orderId,
      'prefill': {
        'contact': contact,
        'email': email,
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
      rethrow;
    }
  }

  /// Calls Cloud Function to create an order
  Future<String> createOrderOnBackend(double amount) async {
    try {
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('createRazorpayOrder');
      // Sending amount in smallest unit (paise) to backend to be safe, 
      // OR backend expects smallest unit. Let's send smallest unit.
      final amountInPaise = (amount * 100).toInt();
      
      final result = await callable.call(<String, dynamic>{
        'amount': amountInPaise,
        'currency': 'INR',
      });
      
      final orderId = result.data['id'];
      return orderId;
    } catch (e) {
      debugPrint('Cloud Function Error: $e');
      throw Exception('Failed to create order on backend: $e');
    }
  }
  
  /// Calls Cloud Function to verify payment signature
  Future<bool> verifyPaymentOnBackend({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
     try {
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('verifyRazorpayPayment');
      
      final result = await callable.call(<String, dynamic>{
        'orderId': orderId,
        'paymentId': paymentId,
        'signature': signature,
      });
      
      return result.data['verified'] == true;
    } catch (e) {
      debugPrint('Verification Error: $e');
      return false; // Assume verification failed
    }
  }

  void dispose() {
    _razorpay.clear();
  }
}
