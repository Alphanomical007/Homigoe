import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
import 'package:customer_app/shared/widgets/buttons/secondary_button.dart';

void main() {
  group('PrimaryButton', () {
    testWidgets('renders with label text', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              text: 'Test Button',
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
            body: PrimaryButton(
              text: 'Test Button',
              onPressed: () => wasPressed = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byType(PrimaryButton));
      await tester.pumpAndSettle();

      // Assert
      expect(wasPressed, true);
    });

    testWidgets('is disabled when onPressed is null', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              text: 'Disabled Button',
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
            body: PrimaryButton(
              text: 'Loading Button',
              onPressed: () {},
              isLoading: true,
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
            body: PrimaryButton(
              text: 'Icon Button',
              icon: Icon(Icons.star),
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
            body: PrimaryButton(
              text: 'Trailing Icon',
              trailingIcon: Icon(Icons.arrow_forward),
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });



    testWidgets('uses custom width when provided', (WidgetTester tester) async {
      // Arrange
      const customWidth = 250.0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: PrimaryButton(
                text: 'Custom',

                width: customWidth,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      // Assert
      final buttonSize = tester.getSize(find.byType(PrimaryButton));
      expect(buttonSize.width, greaterThanOrEqualTo(customWidth - 20));
    });

    testWidgets('uses custom height when provided', (WidgetTester tester) async {
      // Arrange
      const customHeight = 60.0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              text: 'Custom Height',
              height: customHeight,
              onPressed: () {},
            ),
          ),
        ),
      );

      // Assert
      final buttonSize = tester.getSize(find.byType(PrimaryButton));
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
              text: 'Secondary',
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
              text: 'Test',
              onPressed: () => wasPressed = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byType(SecondaryButton));
      await tester.pumpAndSettle();

      // Assert
  // group('SecondaryButton', () {
  //   testWidgets('renders with outlined style', (WidgetTester tester) async {
  //     // Arrange
  //     await tester.pumpWidget(
  //       MaterialApp(
  //         home: Scaffold(
  //           body: SecondaryButton(
  //             text: 'Secondary',
  //             onPressed: () {},
  //           ),
  //         ),
  //       );

  //     // Assert
  //     expect(find.text('Secondary'), findsOneWidget);
  //     expect(find.byType(OutlinedButton), findsOneWidget);
  //   });

  //   testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
  //     // Arrange
  //     bool wasPressed = false;
  //     await tester.pumpWidget(
  //       MaterialApp(
  //         home: Scaffold(
  //           body: SecondaryButton(
  //             text: 'Test',
  //             onPressed: () => wasPressed = true,
  //           ),
  //         ),
  //       );

  //     // Act
  //     await tester.tap(find.byType(SecondaryButton));
  //     await tester.pumpAndSettle();

  //     // Assert
  //     expect(wasPressed, true);
  //   });
  // });

  group('GhostButton', () {
    testWidgets('renders with text style', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GhostButton(
              text: 'Text Button',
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
            body: GhostButton(
              text: 'Test',
              onPressed: () => wasPressed = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byType(GhostButton));
      await tester.pumpAndSettle();

      // Assert
      expect(wasPressed, true);
    });
  });
}
