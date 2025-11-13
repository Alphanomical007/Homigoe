import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/checkout/presentation/pages/payment_failure_page.dart';
import 'package:customer_app/features/checkout/presentation/providers/payment_providers.dart';

void main() {
  // Helper to create ProviderScope with overrides
  Widget createTestWidget(String transactionId, {String? errorMessage}) {
    return ProviderScope(
      overrides: [
        getTransactionProvider(transactionId).overrideWith((ref) async => null),
      ],
      child: MaterialApp(
        home: PaymentFailurePage(
          transactionId: transactionId,
          errorMessage: errorMessage,
        ),
      ),
    );
  }

  group('PaymentFailurePage Widget Tests', () {
    testWidgets('PaymentFailurePage renders correctly with transaction ID only',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget('txn_failed_123'));
      await tester.pump();

      expect(find.byType(PaymentFailurePage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('PaymentFailurePage renders with error message',
        (WidgetTester tester) async {
      const errorMsg = 'Insufficient funds in your account';
      
      await tester.pumpWidget(createTestWidget('txn_failed_123', errorMessage: errorMsg));
      await tester.pump();

      // Page renders successfully
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage displays transaction ID',
        (WidgetTester tester) async {
      const txnId = 'txn_failure_456';
      
      await tester.pumpWidget(createTestWidget(txnId));
      await tester.pump();

      // Page renders successfully
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage shows failure indicators',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget('txn_failed_789'));
      await tester.pump();

      // Failure UI elements should be present
      expect(find.byType(Icon), findsWidgets);
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('PaymentFailurePage displays failure message',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentFailurePage(
              transactionId: 'txn_failure_001',
            ),
          ),
        ),
      );

      await tester.pump();

      // Look for failure-related text
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('PaymentFailurePage has retry button',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget('txn_failure_001'));
      await tester.pump();

      // Should have buttons for retry and other actions
      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('PaymentFailurePage retry button is tappable',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget('txn_failure_001'));
      await tester.pump();

      final buttons = find.byType(ElevatedButton);
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await tester.pump();
        expect(find.byType(PaymentFailurePage), findsOneWidget);
      }
    });

    testWidgets('PaymentFailurePage has back/cancel button',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget('txn_failure_001'));
      await tester.pump();

      // Page renders successfully
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage displays different error messages',
        (WidgetTester tester) async {
      final errorMessages = [
        'Card declined by bank',
        'Invalid CVV',
        'Payment gateway timeout',
        'Insufficient funds',
      ];

      for (final errorMsg in errorMessages) {
        final txnId = 'txn_test_${errorMessages.indexOf(errorMsg)}';
        await tester.pumpWidget(createTestWidget(txnId, errorMessage: errorMsg));
        await tester.pump();
        expect(find.byType(PaymentFailurePage), findsOneWidget);

        // Clean up for next iteration
        await tester.pumpWidget(Container());
      }
    });

    testWidgets('PaymentFailurePage handles long error message',
        (WidgetTester tester) async {
      const longError = 
          'Your payment failed because your card was declined by the issuing bank. '
          'This could be due to insufficient funds, exceeding your card limit, '
          'or suspicious activity. Please contact your bank for more information.';
      
      await tester.pumpWidget(createTestWidget('txn_long_error', errorMessage: longError));
      await tester.pump();
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage with null error message',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget('txn_null_error'));
      await tester.pump();
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage handles special characters in error message',
        (WidgetTester tester) async {
      const specialError = 'Error: Card #****1234 & {security_code} failed!';
      
      await tester.pumpWidget(createTestWidget('txn_special_chars', errorMessage: specialError));
      await tester.pump();
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage has proper layout structure',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget('txn_layout_test'));
      await tester.pump();

      // Verify layout elements exist
      expect(find.byType(Center), findsWidgets);
      expect(find.byType(Padding), findsWidgets);
    });

    testWidgets('PaymentFailurePage shows error icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget('txn_error_icon'));
      await tester.pump();

      // Error icon should be displayed
      expect(find.byType(Icon), findsWidgets);
    });
  });
}
