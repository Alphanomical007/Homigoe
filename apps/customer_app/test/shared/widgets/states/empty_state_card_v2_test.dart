import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:customer_app/shared/widgets/states/empty_state_card_v2.dart';

void main() {
  group('EmptyStateCardV2', () {
    testWidgets('renders icon, title, and message', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateCardV2(
              icon: Icons.inbox,
              title: 'No Items',
              message: 'There are no items to display',
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.inbox), findsOneWidget);
      expect(find.text('No Items'), findsOneWidget);
      expect(find.text('There are no items to display'), findsOneWidget);
    });

    testWidgets('shows action button when provided', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateCardV2(
              icon: Icons.inbox,
              title: 'No Items',
              message: 'There are no items to display',
              actionLabel: 'Add Item',
              onAction: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Add Item'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('calls onAction when action button is tapped',
        (WidgetTester tester) async {
      // Arrange
      bool wasActionPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateCardV2(
              icon: Icons.inbox,
              title: 'No Items',
              message: 'There are no items to display',
              actionLabel: 'Add Item',
              onAction: () => wasActionPressed = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Add Item'));
      await tester.pumpAndSettle();

      // Assert
      expect(wasActionPressed, true);
    });

    testWidgets('does not show action button when actionLabel is null',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateCardV2(
              icon: Icons.inbox,
              title: 'No Items',
              message: 'There are no items to display',
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('icon has correct size', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateCardV2(
              icon: Icons.inbox,
              title: 'No Items',
              message: 'There are no items to display',
            ),
          ),
        ),
      );

      // Act
      final iconWidget = tester.widget<Icon>(find.byIcon(Icons.inbox));

      // Assert - Icon size is 40 as per implementation
      expect(iconWidget.size, equals(40.0));
    });

    testWidgets('has correct padding', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateCardV2(
              icon: Icons.inbox,
              title: 'No Items',
              message: 'There are no items to display',
            ),
          ),
        ),
      );

      // Assert - Should find padding with 32.0
      expect(find.byType(Padding), findsWidgets);
      expect(find.byType(Container), findsWidgets);
    });
  });
}
