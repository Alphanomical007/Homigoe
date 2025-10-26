import 'package:flutter_test/flutter_test.dart';
import 'package:customer_app/features/checkout/domain/models/payment_request.dart';
import 'package:customer_app/features/checkout/domain/models/transaction.dart';

void main() {
  group('PaymentRequest', () {
    test('Creation with all fields', () {
      final request = PaymentRequest(
        bookingId: 'booking_1',
        amount: 1000.0,
        currency: 'INR',
        paymentMethod: PaymentMethod.razorpay,
        description: 'AC repair service',
        orderId: 'order_123',
        customerInfo: {
          'name': 'John Doe',
          'email': 'john@example.com',
          'phone': '9876543210',
        },
        metadata: {'serviceName': 'AC Repair'},
      );

      expect(request.bookingId, 'booking_1');
      expect(request.amount, 1000.0);
      expect(request.currency, 'INR');
      expect(request.paymentMethod, PaymentMethod.razorpay);
      expect(request.description, 'AC repair service');
      expect(request.orderId, 'order_123');
      expect(request.customerInfo?['name'], 'John Doe');
      expect(request.customerInfo?['email'], 'john@example.com');
      expect(request.metadata?['serviceName'], 'AC Repair');
    });

    test('copyWith creates new instance', () {
      final original = PaymentRequest(
        bookingId: 'booking_1',
        amount: 1000.0,
        currency: 'INR',
        paymentMethod: PaymentMethod.razorpay,
        description: 'Service',
      );

      final updated = original.copyWith(
        amount: 2000.0,
        paymentMethod: PaymentMethod.razorpay,
      );

      expect(updated.bookingId, original.bookingId);
      expect(updated.amount, 2000.0);
      expect(updated.paymentMethod, PaymentMethod.razorpay);
      expect(updated.description, original.description);
    });

    test('Equality operator', () {
      final request1 = PaymentRequest(
        bookingId: 'booking_1',
        amount: 1000.0,
        currency: 'INR',
        paymentMethod: PaymentMethod.razorpay,
        description: 'Service',
      );

      final request2 = PaymentRequest(
        bookingId: 'booking_1',
        amount: 1000.0,
        currency: 'INR',
        paymentMethod: PaymentMethod.razorpay,
        description: 'Service',
      );

      expect(request1 == request2, true);
    });

    test('hashCode is consistent', () {
      final request1 = PaymentRequest(
        bookingId: 'booking_1',
        amount: 1000.0,
        currency: 'INR',
        paymentMethod: PaymentMethod.razorpay,
        description: 'Service',
      );

      final request2 = request1.copyWith();
      expect(request1.hashCode, request2.hashCode);
    });

    test('toString returns meaningful string', () {
      final request = PaymentRequest(
        bookingId: 'booking_1',
        amount: 1000.0,
        currency: 'INR',
        paymentMethod: PaymentMethod.razorpay,
        description: 'Service',
      );

      final str = request.toString();
      expect(str.contains('booking_1'), true);
      expect(str.contains('1000.0'), true);
      expect(str.contains('razorpay'), true);
    });
  });

  group('PaymentResponse', () {
    test('Success response creation', () {
      final response = PaymentResponse(
        success: true,
        transactionId: 'txn_123',
        paymentGatewayId: 'pi_123',
        status: TransactionStatus.completed,
        message: 'Payment successful',
        receiptUrl: 'https://example.com/receipt',
      );

      expect(response.success, true);
      expect(response.transactionId, 'txn_123');
      expect(response.paymentGatewayId, 'pi_123');
      expect(response.status, TransactionStatus.completed);
      expect(response.message, 'Payment successful');
    });

    test('Failure response creation', () {
      final response = PaymentResponse(
        success: false,
        transactionId: 'txn_124',
        status: TransactionStatus.failed,
        message: 'Card declined',
      );

      expect(response.success, false);
      expect(response.status, TransactionStatus.failed);
      expect(response.message, 'Card declined');
    });

    test('toString returns meaningful string', () {
      final response = PaymentResponse(
        success: true,
        transactionId: 'txn_123',
        status: TransactionStatus.completed,
      );

      final str = response.toString();
      expect(str.contains('success: true'), true);
      expect(str.contains('txn_123'), true);
      expect(str.contains('completed'), true);
    });
  });

  group('PaymentVerification', () {
    test('Razorpay verification object', () {
      final verification = PaymentVerification(
        paymentGatewayId: 'order_123',
        signature: 'sig_123abc',
        additionalData: {'orderId': 'order_123'},
      );

      expect(verification.paymentGatewayId, 'order_123');
      expect(verification.signature, 'sig_123abc');
      expect(verification.additionalData?['orderId'], 'order_123');
    });

    test('Payment gateway verification object', () {
      final verification = PaymentVerification(
        paymentGatewayId: 'pi_123',
        signature: '',
        additionalData: {'type': 'charge.succeeded'},
      );

      expect(verification.paymentGatewayId, 'pi_123');
      expect(verification.additionalData?['type'], 'charge.succeeded');
    });

    test('Optional additionalData', () {
      final verification = PaymentVerification(
        paymentGatewayId: 'order_123',
        signature: 'sig_123abc',
      );

      expect(verification.paymentGatewayId, 'order_123');
      expect(verification.additionalData, null);
    });
  });
}
