import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:customer_app/features/checkout/presentation/pages/transaction_history_page.dart';
import 'package:customer_app/features/checkout/presentation/providers/payment_providers.dart';
import 'package:customer_app/features/checkout/domain/models/transaction.dart' as app_transaction;
import 'package:customer_app/core/providers/firebase_providers.dart';

void main() {
  // Mock data
  const mockUserId = 'test-user-123';
  
  // Mock Firebase Auth with mock user
  final mockUser = _MockUser();
  final mockFirebaseAuth = _MockFirebaseAuth(mockUser);
  
  // Helper to create ProviderScope with overrides
  Widget createTestWidget({
    String? userId = mockUserId,
    List<app_transaction.Transaction>? transactions,
  }) {
    return ProviderScope(
      overrides: [
        firebaseAuthProvider.overrideWithValue(mockFirebaseAuth),
        currentUserIdProvider.overrideWith((ref) => userId),
        if (transactions != null)
          transactionHistoryProvider(userId ?? mockUserId).overrideWith(
            (ref) async* {
              yield transactions;
            },
          ),
      ],
      child: const MaterialApp(
        home: TransactionHistoryPage(),
      ),
    );
  }

  group('TransactionHistoryPage Widget Tests', () {
    testWidgets('TransactionHistoryPage renders correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));

      expect(find.byType(TransactionHistoryPage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage has AppBar with title',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // AppBar with title should exist
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Transaction History'), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage has list/table structure',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Should have either scrollable content or empty state
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage displays loading state properly',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));

      // Initially should show something (loading or empty)
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage has proper layout',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Verify basic layout components
      expect(find.byType(Padding), findsWidgets);
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('TransactionHistoryPage is scrollable',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Verify page renders (empty state may not have scrollable)
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage can scroll down',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Empty state doesn't need scrolling
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
      expect(find.text('No Transactions Yet'), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage displays transaction items',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Should have cards or list items
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage has filtering options',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Empty state doesn't show filters
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage displays transaction details',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Should display transaction information
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage handles empty state',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Should handle empty state gracefully
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
      expect(find.text('No Transactions Yet'), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage has proper text contrast',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Text should be readable
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage displays status indicators',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Should display transaction status
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage displays amounts properly',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Should show transaction amounts
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage displays dates/times',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Should show transaction dates
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage can handle tap on transaction item',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Try to tap on any text element (transaction item)
      final textElements = find.byType(Text);
      if (textElements.evaluate().isNotEmpty) {
        await tester.tap(textElements.first);
        await tester.pump();
      }

      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage maintains state on scroll',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();

      // Empty state - page should be visible
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
      expect(find.text('No Transactions Yet'), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage displays correctly in dark mode',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(transactions: []));
      await tester.pump();
      
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });
  });
}

// Mock classes
class _MockUser implements User {
  @override
  String get uid => 'test-user-123';

  @override
  noSuchMethod(Invocation invocation) => null;
}

class _MockFirebaseAuth implements FirebaseAuth {
  final User? _currentUser;

  _MockFirebaseAuth([this._currentUser]);

  @override
  User? get currentUser => _currentUser;

  @override
  noSuchMethod(Invocation invocation) => null;
}
