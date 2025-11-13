import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:customer_app/features/more/presentation/pages/more_page.dart';

void main() {
  group('MorePage Modern UI Integration Tests', () {
    Widget createTestWidget() {
      return const MaterialApp(
        home: MorePage(),
      );
    }

    testWidgets('renders MorePage with all key components', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify page renders
      expect(find.byType(MorePage), findsOneWidget);
      
      // Verify app bar
      expect(find.text('More'), findsOneWidget);
      
      // Verify section headers
      expect(find.text('Demos'), findsOneWidget);
      expect(find.text('Showcases'), findsOneWidget);
      expect(find.text('Utilities'), findsOneWidget);
      expect(find.text('My Stuff'), findsOneWidget);
    });

    testWidgets('displays all demo sections', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify Rating Demo
      expect(find.text('Rating Demo'), findsOneWidget);
      expect(find.text('Rate & review flow with bottom sheet'), findsOneWidget);
    });

    testWidgets('displays all showcase sections', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify Theme Showcase
      expect(find.text('Theme Showcase'), findsOneWidget);
      expect(find.text('Typography, colors, components'), findsOneWidget);
      
      // Verify Widget Showcase
      expect(find.text('Widget Showcase'), findsOneWidget);
      expect(find.text('Buttons, inputs, cards, etc.'), findsOneWidget);
    });

    testWidgets('displays utilities section', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify Empty States
      expect(find.text('Empty States'), findsOneWidget);
      expect(find.text('Network and generic empty states'), findsOneWidget);
    });

    testWidgets('displays my stuff section', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify My Bookings
      expect(find.text('My Bookings'), findsOneWidget);
      expect(find.text('View your recent bookings'), findsOneWidget);
    });

    testWidgets('all list tiles have proper icons', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify icons exist
      expect(find.byIcon(Icons.star_rate_outlined), findsOneWidget);
      expect(find.byIcon(Icons.palette_outlined), findsOneWidget);
      expect(find.byIcon(Icons.widgets_outlined), findsOneWidget);
      expect(find.byIcon(Icons.hourglass_empty_outlined), findsOneWidget);
      expect(find.byIcon(Icons.bookmarks_outlined), findsOneWidget);
    });

    testWidgets('all list tiles have trailing chevrons', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Count chevron icons (one per list tile)
      expect(find.byIcon(Icons.chevron_right), findsWidgets);
    });

    testWidgets('uses ListView for scrolling', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify ListView exists
      expect(find.byType(ListView), findsOneWidget);
      
      // Verify can scroll
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pump();
      
      // Page should still be rendered after scroll
      expect(find.byType(MorePage), findsOneWidget);
    });

    testWidgets('renders with proper structure', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify Scaffold exists
      expect(find.byType(Scaffold), findsOneWidget);
      
      // Verify SafeArea exists (may be multiple in widget tree)
      expect(find.byType(SafeArea), findsWidgets);
      
      // Verify AppBar exists
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('section headers have correct styling context', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Find section headers by text
      expect(find.text('Demos'), findsOneWidget);
      expect(find.text('Showcases'), findsOneWidget);
      expect(find.text('Utilities'), findsOneWidget);
      expect(find.text('My Stuff'), findsOneWidget);
    });

    testWidgets('list tiles are properly structured', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify ListTile widgets exist
      expect(find.byType(ListTile), findsNWidgets(5));
      
      // Each ListTile should have title and subtitle
      final listTiles = tester.widgetList<ListTile>(find.byType(ListTile));
      for (final tile in listTiles) {
        expect(tile.title, isNotNull);
        expect(tile.subtitle, isNotNull);
        expect(tile.leading, isNotNull);
        expect(tile.trailing, isNotNull);
      }
    });
  });
}
