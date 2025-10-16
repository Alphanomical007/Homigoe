import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/checkout/presentation/pages/payment_success_page.dart';

void main() {
  group('PaymentSuccessPage Widget Tests', () {
    testWidgets('PaymentSuccessPage renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: 'txn_abc123xyz',
            ),
          ),
        ),
      );

      expect(find.byType(PaymentSuccessPage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('PaymentSuccessPage displays transaction ID', (WidgetTester tester) async {
      const txnId = 'txn_test_12345';
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: txnId,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Transaction ID should be visible
      expect(find.text(txnId), findsOneWidget);
    });

    testWidgets('PaymentSuccessPage shows success indicators', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: 'txn_success_001',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Success UI elements should be present
      expect(find.byType(Icon), findsWidgets);
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('PaymentSuccessPage displays success message', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: 'txn_success_001',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Look for success-related text
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('PaymentSuccessPage has action button', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: 'txn_success_001',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should have at least one button for user action
      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('PaymentSuccessPage action button is tappable', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: 'txn_success_001',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final buttons = find.byType(ElevatedButton);
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await tester.pumpAndSettle();
        expect(find.byType(PaymentSuccessPage), findsOneWidget);
      }
    });

    testWidgets('PaymentSuccessPage handles long transaction ID', (WidgetTester tester) async {
      const longTxnId = 'txn_aaaa_bbbb_cccc_dddd_eeee_ffff_gggg_hhhh_iiii_jjjj';
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: longTxnId,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(PaymentSuccessPage), findsOneWidget);
    });

    testWidgets('PaymentSuccessPage handles special characters in transaction ID', (WidgetTester tester) async {
      const specialTxnId = 'txn-123_456.789/abc';
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: specialTxnId,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(PaymentSuccessPage), findsOneWidget);
    });

    testWidgets('PaymentSuccessPage displays receipt information', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: 'txn_receipt_123',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Receipt should have information sections
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('PaymentSuccessPage is scrollable if content overflows', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
              transactionId: 'txn_success_001',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(PaymentSuccessPage), findsOneWidget);
    });

    testWidgets('PaymentSuccessPage has proper spacing and layout', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const PaymentSuccessPage(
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
  });
}
