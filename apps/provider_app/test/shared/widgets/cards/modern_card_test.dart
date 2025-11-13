import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider_app/shared/widgets/cards/modern_card.dart';

void main() {
  group('ModernCard', () {
    testWidgets('renders child widget', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModernCard(
              child: Text('Card Content'),
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Card Content'), findsOneWidget);
    });

    testWidgets('applies custom padding when provided', (WidgetTester tester) async {
      // Arrange
      const customPadding = EdgeInsets.all(24.0);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModernCard(
              padding: customPadding,
              child: Text('Content'),
            ),
          ),
        ),
      );

      // Assert - Card should be using the provided padding
      // Find the specific padding widget inside the Card
      final card = find.byType(Card);
      expect(card, findsOneWidget);
      final paddingFinder = find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (widget) => widget is Padding && widget.padding == customPadding,
        ),
      );
      expect(paddingFinder, findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (WidgetTester tester) async {
      // Arrange
      bool wasTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModernCard(
              onTap: () => wasTapped = true,
              child: Text('Tappable Card'),
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byType(ModernCard));
      await tester.pumpAndSettle();

      // Assert
      expect(wasTapped, true);
    });

    testWidgets('is not tappable when onTap is null', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModernCard(
              child: Text('Non-tappable Card'),
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(InkWell), findsNothing);
    });
  });

  group('InfoCard', () {
    testWidgets('renders icon, title, and subtitle', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InfoCard(
              icon: Icons.info,
              title: 'Information',
              subtitle: 'This is some helpful information',
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.info), findsOneWidget);
      expect(find.text('Information'), findsOneWidget);
      expect(find.text('This is some helpful information'), findsOneWidget);
    });

    testWidgets('has correct layout structure', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InfoCard(
              icon: Icons.info,
              title: 'Information',
              subtitle: 'Details',
            ),
          ),
        ),
      );

      // Assert - Should have Row layout
      expect(find.byType(Row), findsAtLeastNWidgets(1));
    });

    testWidgets('calls onTap when tapped', (WidgetTester tester) async {
      // Arrange
      bool wasTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InfoCard(
              icon: Icons.info,
              title: 'Information',
              subtitle: 'Details',
              onTap: () => wasTapped = true,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.byType(InfoCard));
      await tester.pumpAndSettle();

      // Assert
      expect(wasTapped, true);
    });

    testWidgets('uses custom icon color when provided', (WidgetTester tester) async {
      // Arrange
      const customColor = Colors.red;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InfoCard(
              icon: Icons.warning,
              iconColor: customColor,
              title: 'Warning',
              subtitle: 'Please be careful',
            ),
          ),
        ),
      );

      // Act
      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(InfoCard),
          matching: find.byType(Container),
        ).first,
      );
      final decoration = container.decoration as BoxDecoration;

      // Assert
      expect(decoration.color, equals(customColor.withValues(alpha: 0.1)));
    });

    testWidgets('renders with required subtitle', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InfoCard(
              icon: Icons.info,
              title: 'Information',
              subtitle: 'Details',
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Information'), findsOneWidget);
      expect(find.text('Details'), findsOneWidget);
    });
  });

  group('StatCard', () {
    testWidgets('renders label and value', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatCard(
              label: 'Total Sales',
              value: '\$1,234',
              icon: Icons.shopping_bag,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Total Sales'), findsOneWidget);
      expect(find.text('\$1,234'), findsOneWidget);
    });

    testWidgets('shows trend when provided', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatCard(
              label: 'Revenue',
              value: '\$5,000',
              icon: Icons.attach_money,
              trend: '+12%',
            ),
          ),
        ),
      );

      // Assert
        final richTrendFinder = find.byWidgetPredicate(
          (widget) =>
              widget is RichText &&
              widget.text.toPlainText().trim().contains('+12%'),
        );
        expect(richTrendFinder, findsOneWidget);
    });

    testWidgets('shows icon', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatCard(
              label: 'Orders',
              value: '42',
              icon: Icons.shopping_cart,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.shopping_cart), findsOneWidget);
    });

    testWidgets('displays all elements correctly', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatCard(
              label: 'Revenue',
              value: '\$5,000',
              icon: Icons.attach_money,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Revenue'), findsOneWidget);
      expect(find.text('\$5,000'), findsOneWidget);
      expect(find.byIcon(Icons.attach_money), findsOneWidget);
    });

    testWidgets('uses custom color when provided', (WidgetTester tester) async {
      // Arrange
      const customColor = Colors.green;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatCard(
              label: 'Profit',
              value: '\$1,000',
              icon: Icons.trending_up,
              color: customColor,
            ),
          ),
        ),
      );

      // Act
      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(StatCard),
          matching: find.byType(Container),
        ).first,
      );
      final decoration = container.decoration as BoxDecoration;

      // Assert
      expect(decoration.color, equals(customColor.withValues(alpha: 0.1)));
    });

    testWidgets('renders with required properties', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatCard(
              label: 'Users',
              value: '150',
              icon: Icons.people,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Users'), findsOneWidget);
      expect(find.text('150'), findsOneWidget);
      expect(find.byIcon(Icons.people), findsOneWidget);
    });
  });
}
