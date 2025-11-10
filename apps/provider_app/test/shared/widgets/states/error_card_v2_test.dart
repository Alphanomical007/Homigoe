import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider_app/shared/widgets/states/error_card_v2.dart';

void main() {
  group('ErrorCardV2', () {
    testWidgets('renders title and description', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorCardV2(
              title: 'Error Occurred',
              description: 'Something went wrong. Please try again.',
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Error Occurred'), findsOneWidget);
      expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('shows retry button when onRetry is provided',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorCardV2(
              title: 'Error',
              description: 'Failed to load',
              onRetry: () {},
            ),
          ),
        ),
      );

      // Assert - PrimaryButtonV2 is used, not TextButton
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('calls onRetry when retry button is tapped',
        (WidgetTester tester) async {
      // Arrange
      bool wasRetried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorCardV2(
              title: 'Error',
              description: 'Failed to load',
              onRetry: () => wasRetried = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      // Assert
      expect(wasRetried, true);
    });

    testWidgets('does not show retry button when onRetry is null',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorCardV2(
              title: 'Error',
              description: 'Failed to load',
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Try Again'), findsNothing);
    });

    testWidgets('shows custom icon when provided', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorCardV2(
              title: 'Error',
              description: 'Failed to load',
              icon: Icons.warning_amber_rounded,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });

    testWidgets('has correct card styling', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorCardV2(
              title: 'Error',
              description: 'Failed to load',
            ),
          ),
        ),
      );

      // Assert - Card should be present
      expect(find.byType(Card), findsOneWidget);
    });
  });

  group('SuccessCard', () {
    testWidgets('renders title and description', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SuccessCard(
              title: 'Success!',
              description: 'Operation completed successfully.',
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Success!'), findsOneWidget);
      expect(find.text('Operation completed successfully.'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('shows action button when provided', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SuccessCard(
              title: 'Success!',
              description: 'Operation completed',
              actionLabel: 'Continue',
              onAction: () {},
            ),
          ),
        ),
      );

      // Assert - PrimaryButtonV2 is used, not TextButton
      expect(find.text('Continue'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('calls onAction when action button is tapped',
        (WidgetTester tester) async {
      // Arrange
      bool wasActionPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SuccessCard(
              title: 'Success!',
              description: 'Operation completed',
              actionLabel: 'Continue',
              onAction: () => wasActionPressed = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Assert
      expect(wasActionPressed, true);
    });

    testWidgets('has correct styling', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SuccessCard(
              title: 'Success!',
              description: 'Operation completed',
            ),
          ),
        ),
      );

      // Assert - Card should be present
      expect(find.byType(Card), findsAtLeastNWidgets(1));
    });
  });
}
