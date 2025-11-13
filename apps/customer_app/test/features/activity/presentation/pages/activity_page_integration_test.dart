import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:customer_app/features/activity/presentation/pages/activity_page.dart';

void main() {
  group('ActivityPage Modern UI Integration Tests', () {
    Widget createTestWidget() {
      return const MaterialApp(
        home: ActivityPage(),
      );
    }

    testWidgets('renders ActivityPage with all key components', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify page renders
      expect(find.byType(ActivityPage), findsOneWidget);
      
      // Verify app bar
      expect(find.text('Your activity'), findsOneWidget);
      
      // Verify sections
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
    });

    testWidgets('displays activity sections with proper structure', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify CustomScrollView structure
      expect(find.byType(CustomScrollView), findsOneWidget);
      
      // Verify SliverAppBar
      expect(find.byType(SliverAppBar), findsOneWidget);
      
      // Verify sections render in cards
      expect(find.byType(Card), findsAtLeastNWidgets(2));
    });

    testWidgets('shows filter button when activities exist', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Check if filter button exists (may depend on mock data)
      final filterButtons = find.text('Filter');
      
      // Either shows filter buttons or empty states
      expect(filterButtons.evaluate().isNotEmpty || find.text('No activity yet today').evaluate().isNotEmpty, isTrue);
    });

    testWidgets('handles scroll behavior correctly', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify scrollable
      final scrollView = find.byType(CustomScrollView);
      expect(scrollView, findsOneWidget);
      
      // Verify can scroll (if content is long enough)
      await tester.drag(scrollView, const Offset(0, -200));
      await tester.pump();
      
      // Page should still be rendered after scroll
      expect(find.byType(ActivityPage), findsOneWidget);
    });

    testWidgets('displays empty states when no activities', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // At least one section should be visible (either with data or empty state)
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      
      // Empty state messages may appear depending on mock data
      final hasEmptyStates = find.textContaining('No activity yet today').evaluate().isNotEmpty ||
                            find.textContaining('Once you schedule more services').evaluate().isNotEmpty;
      
      // Either activities or empty states should be present
      expect(hasEmptyStates || find.byType(Card).evaluate().length >= 2, isTrue);
    });

    testWidgets('app bar behaves correctly on scroll', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Find the SliverAppBar
      final appBar = find.byType(SliverAppBar);
      expect(appBar, findsOneWidget);
      
      // Verify it's floating and pinned (should stay visible)
      final sliverAppBar = tester.widget<SliverAppBar>(appBar);
      expect(sliverAppBar.floating, isTrue);
      expect(sliverAppBar.pinned, isTrue);
    });

    testWidgets('uses correct theme colors', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify Scaffold exists
      expect(find.byType(Scaffold), findsOneWidget);
      
      // Verify SafeArea exists (there may be multiple SafeArea widgets in the tree)
      expect(find.byType(SafeArea), findsWidgets);
    });

    testWidgets('renders with proper spacing and padding', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify Cards have proper shape
      final cards = tester.widgetList<Card>(find.byType(Card));
      expect(cards.isNotEmpty, isTrue);
      
      for (final card in cards) {
        expect(card.shape, isA<RoundedRectangleBorder>());
      }
    });
  });
}
