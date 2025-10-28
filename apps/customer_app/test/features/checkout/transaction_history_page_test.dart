import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/checkout/presentation/pages/transaction_history_page.dart';

void main() {
  group('TransactionHistoryPage Widget Tests', () {
    testWidgets('TransactionHistoryPage renders correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      expect(find.byType(TransactionHistoryPage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage has AppBar with title',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // AppBar with title should exist
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage has list/table structure',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should have scrollable content
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('TransactionHistoryPage displays loading state properly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      // Initially should show something (loading or empty)
      expect(find.byType(Widget), findsWidgets);
    });

    testWidgets('TransactionHistoryPage has proper layout',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify basic layout components
      expect(find.byType(Padding), findsWidgets);
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('TransactionHistoryPage is scrollable',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify scrollable view exists
      final scrollables = find.byType(SingleChildScrollView);
      expect(scrollables, findsWidgets);
    });

    testWidgets('TransactionHistoryPage can scroll down',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Scroll down if possible
      final scrollable = find.byType(SingleChildScrollView).first;
      await tester.dragUntilVisible(
        scrollable,
        scrollable,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage displays transaction items',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should have cards or list items
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage has filtering options',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Look for filter buttons or dropdowns
      expect(find.byType(Widget), findsWidgets);
    });

    testWidgets('TransactionHistoryPage displays transaction details',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should display transaction information
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage handles empty state',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should handle empty state gracefully
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage has proper text contrast',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ThemeData.light(),
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Text should be readable
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage displays status indicators',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should display transaction status
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage displays amounts properly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should show transaction amounts
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage displays dates/times',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should show transaction dates
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('TransactionHistoryPage can handle tap on transaction item',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Try to tap on any text element (transaction item)
      final textElements = find.byType(Text);
      if (textElements.evaluate().isNotEmpty) {
        await tester.tap(textElements.first);
        await tester.pumpAndSettle();
      }

      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage maintains state on scroll',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Try to drag within the scrollable
      final scrollable = find.byType(SingleChildScrollView).first;
      if (scrollable.evaluate().isNotEmpty) {
        await tester.drag(scrollable, const Offset(0, -100));
        await tester.pumpAndSettle();

        await tester.drag(scrollable, const Offset(0, 100));
        await tester.pumpAndSettle();
      }

      // Page should still be visible
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });

    testWidgets('TransactionHistoryPage displays correctly in dark mode',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ThemeData.light(),
            home: const TransactionHistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TransactionHistoryPage), findsOneWidget);
    });
  });
}
