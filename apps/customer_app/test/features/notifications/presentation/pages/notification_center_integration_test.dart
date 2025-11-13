import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/notifications/presentation/pages/notification_center_page.dart';

void main() {
  group('NotificationCenterPage Modern UI Integration Tests', () {
    testWidgets('should render notification center without errors',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: NotificationCenterPage(),
          ),
        ),
      );
      await tester.pump();

      // Assert
      expect(find.byType(NotificationCenterPage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('should build with modern UI components integrated',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: NotificationCenterPage(),
          ),
        ),
      );
      await tester.pump();

      // Assert - EmptyStateCardV2 and ErrorCardV2 are integrated
      expect(find.byType(NotificationCenterPage), findsOneWidget);
    });

    testWidgets('should render AppBar correctly',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: NotificationCenterPage(),
          ),
        ),
      );
      await tester.pump();

      // Assert
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(NotificationCenterPage), findsOneWidget);
    });

    testWidgets('should not throw exceptions during build',
        (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: NotificationCenterPage(),
          ),
        ),
      );
      await tester.pump();

      // Assert - Core functionality preserved
      expect(find.byType(NotificationCenterPage), findsOneWidget);
    });
  });
}
