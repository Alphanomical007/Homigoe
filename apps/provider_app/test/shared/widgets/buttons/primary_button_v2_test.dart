import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider_app/shared/widgets/buttons/primary_button_v2.dart';

void main() {
  group('PrimaryButtonV2', () {
    testWidgets('renders with label text', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButtonV2(
              label: 'Test Button',
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Test Button'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      // Arrange
      bool wasPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButtonV2(
              label: 'Test Button',
              onPressed: () => wasPressed = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byType(PrimaryButtonV2));
      await tester.pumpAndSettle();

      // Assert
      expect(wasPressed, true);
    });

    testWidgets('is disabled when onPressed is null', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButtonV2(
              label: 'Disabled Button',
              onPressed: null,
            ),
          ),
        ),
      );

      // Act
      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );

      // Assert
      expect(button.onPressed, null);
    });

    testWidgets('shows loading indicator when loading is true',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButtonV2(
              label: 'Loading Button',
              onPressed: () {},
              loading: true,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Label should not be visible when loading
      expect(find.text('Loading Button'), findsNothing);
    });

    testWidgets('shows leading icon when provided', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButtonV2(
              label: 'Icon Button',
              icon: Icons.star,
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.text('Icon Button'), findsOneWidget);
    });

    testWidgets('shows trailing icon when provided', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButtonV2(
              label: 'Trailing Icon',
              trailingIcon: Icons.arrow_forward,
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });

    testWidgets('respects fullWidth property', (WidgetTester tester) async {
      // Arrange - Full width button
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButtonV2(
              label: 'Full Width',
              fullWidth: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert - Button should take full width
      final buttonSize = tester.getSize(find.byType(PrimaryButtonV2));
      final screenWidth = tester.getSize(find.byType(Scaffold)).width;
      expect(buttonSize.width, equals(screenWidth));
    });

    testWidgets('uses custom width when provided', (WidgetTester tester) async {
      // Arrange
      const customWidth = 250.0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: PrimaryButtonV2(
                label: 'Custom',
                fullWidth: false,
                width: customWidth,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      // Assert
      final buttonSize = tester.getSize(find.byType(PrimaryButtonV2));
      expect(buttonSize.width, greaterThanOrEqualTo(customWidth - 20));
    });

    testWidgets('uses custom height when provided', (WidgetTester tester) async {
      // Arrange
      const customHeight = 60.0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButtonV2(
              label: 'Custom Height',
              height: customHeight,
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert
      final buttonSize = tester.getSize(find.byType(PrimaryButtonV2));
      expect(buttonSize.height, greaterThanOrEqualTo(customHeight));
    });
  });

  group('SecondaryButton', () {
    testWidgets('renders with outlined style', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SecondaryButton(
              label: 'Secondary',
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Secondary'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      // Arrange
      bool wasPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SecondaryButton(
              label: 'Test',
              onPressed: () => wasPressed = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byType(SecondaryButton));
      await tester.pumpAndSettle();

      // Assert
      expect(wasPressed, true);
    });
  });

  group('TextButtonV2', () {
    testWidgets('renders with text style', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextButtonV2(
              label: 'Text Button',
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Text Button'), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      // Arrange
      bool wasPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextButtonV2(
              label: 'Test',
              onPressed: () => wasPressed = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byType(TextButtonV2));
      await tester.pumpAndSettle();

      // Assert
      expect(wasPressed, true);
    });
  });
}
