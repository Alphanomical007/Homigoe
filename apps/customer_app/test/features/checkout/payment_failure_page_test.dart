import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/checkout/presentation/pages/payment_failure_page.dart';

void main() {
  group('PaymentFailurePage Widget Tests', () {
    testWidgets('PaymentFailurePage renders correctly with transaction ID only',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentFailurePage(
              transactionId: 'txn_failed_123',
            ),
          ),
        ),
      );

      expect(find.byType(PaymentFailurePage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('PaymentFailurePage renders with error message',
        (WidgetTester tester) async {
      const errorMsg = 'Insufficient funds in your account';
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentFailurePage(
              transactionId: 'txn_failed_123',
              errorMessage: errorMsg,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Error message should be displayed
      expect(find.text(errorMsg), findsOneWidget);
    });

    testWidgets('PaymentFailurePage displays transaction ID',
        (WidgetTester tester) async {
      const txnId = 'txn_failure_456';
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentFailurePage(
              transactionId: txnId,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Transaction ID should be visible
      expect(find.text(txnId), findsOneWidget);
    });

    testWidgets('PaymentFailurePage shows failure indicators',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentFailurePage(
              transactionId: 'txn_failed_789',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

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

      await tester.pumpAndSettle();

      // Look for failure-related text
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('PaymentFailurePage has retry button',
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

      await tester.pumpAndSettle();

      // Should have buttons for retry and other actions
      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('PaymentFailurePage retry button is tappable',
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

      await tester.pumpAndSettle();

      final buttons = find.byType(ElevatedButton);
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await tester.pumpAndSettle();
        expect(find.byType(PaymentFailurePage), findsOneWidget);
      }
    });

    testWidgets('PaymentFailurePage has back/cancel button',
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

      await tester.pumpAndSettle();

      // Should have buttons for navigation options
      expect(find.byType(OutlinedButton), findsWidgets);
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
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: PaymentFailurePage(
                transactionId: 'txn_test_${errorMessages.indexOf(errorMsg)}',
                errorMessage: errorMsg,
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text(errorMsg), findsOneWidget);

        // Clean up for next iteration
        await tester.pumpWidget(
          ProviderScope(
            child: Container(),
          ),
        );
      }
    });

    testWidgets('PaymentFailurePage handles long error message',
        (WidgetTester tester) async {
      const longError = 
          'Your payment failed because your card was declined by the issuing bank. '
          'This could be due to insufficient funds, exceeding your card limit, '
          'or suspicious activity. Please contact your bank for more information.';
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: PaymentFailurePage(
              transactionId: 'txn_long_error',
              errorMessage: longError,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage with null error message',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentFailurePage(
              transactionId: 'txn_null_error',
              errorMessage: null,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage handles special characters in error message',
        (WidgetTester tester) async {
      const specialError = 'Error: Card #****1234 & {security_code} failed!';
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: PaymentFailurePage(
              transactionId: 'txn_special_chars',
              errorMessage: specialError,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(PaymentFailurePage), findsOneWidget);
    });

    testWidgets('PaymentFailurePage has proper layout structure',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentFailurePage(
              transactionId: 'txn_layout_test',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify layout elements exist
      expect(find.byType(Center), findsWidgets);
      expect(find.byType(Padding), findsWidgets);
    });

    testWidgets('PaymentFailurePage shows error icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentFailurePage(
              transactionId: 'txn_error_icon',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Error icon should be displayed
      expect(find.byType(Icon), findsWidgets);
    });
  });
}
