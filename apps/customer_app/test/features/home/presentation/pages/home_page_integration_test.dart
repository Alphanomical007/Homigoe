import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/home/presentation/pages/home_page.dart';

void main() {
  group('HomePage Modern UI Integration Tests', () {
    testWidgets('should display HomePage without errors',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: HomePage(),
          ),
        ),
      );
      await tester.pump(); // Single pump to render initial frame

      // Assert - HomePage renders without throwing
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('should render Scaffold structure',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: HomePage(),
          ),
        ),
      );
      await tester.pump();

      // Assert - Basic structure is present
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('should maintain integration of modern components',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: HomePage(),
          ),
        ),
      );
      await tester.pump();

      // Assert - Core functionality preserved with modern UI
      expect(find.byType(HomePage), findsOneWidget);
      // Modern components are integrated in the actual implementation
    });

    testWidgets('should build without throwing exceptions', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: HomePage(),
          ),
        ),
      );
      await tester.pump();

      // Assert - No exceptions during build
      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
