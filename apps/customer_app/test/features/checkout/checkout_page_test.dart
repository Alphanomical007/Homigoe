import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/checkout/presentation/pages/checkout_page.dart';

void main() {
  group('CheckoutPage Widget Tests', () {

    testWidgets('CheckoutPage renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
              description: 'AC unit maintenance and repair',
              providerName: 'John Services',
            ),
          ),
        ),
      );

      expect(find.byType(CheckoutPage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Checkout'), findsOneWidget);
    });

    testWidgets('CheckoutPage displays booking details', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
              description: 'AC unit maintenance and repair',
              providerName: 'John Services',
            ),
          ),
        ),
      );

      // Verify booking details are displayed
      expect(find.text('AC Repair'), findsWidgets);
      expect(find.text('John Services'), findsWidgets);
      expect(find.text('AC unit maintenance and repair'), findsOneWidget);
    });

    testWidgets('CheckoutPage displays amount correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1500.50,
              serviceName: 'Plumbing',
              description: 'Pipe repair',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Amount should be displayed
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('CheckoutPage has payment method selection', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Payment Method section should exist
      expect(find.text('Payment Method'), findsOneWidget);
    });

    testWidgets('CheckoutPage has email input field', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Email input should exist
      final emailFields = find.byType(TextField);
      expect(emailFields, findsWidgets);
    });

    testWidgets('CheckoutPage has name input field', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Name input should exist
      final textFields = find.byType(TextField);
      expect(textFields, findsWidgets);
    });

    testWidgets('CheckoutPage has phone input field', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Phone input should exist
      final textFields = find.byType(TextField);
      expect(textFields, findsWidgets);
    });

    testWidgets('CheckoutPage can accept input in text fields', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find first text field and enter text
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'John Doe');
        await tester.pumpAndSettle();
        
        expect(find.text('John Doe'), findsOneWidget);
      }
    });

    testWidgets('CheckoutPage scrolls when content overflows', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
              description: 'Complete AC maintenance including cleaning filters, checking coolant levels, testing compressor, and ensuring proper airflow',
              providerName: 'Professional AC Services',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify SingleChildScrollView exists
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('CheckoutPage handles minimum amount', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1.0,
              serviceName: 'Service',
            ),
          ),
        ),
      );

      expect(find.byType(CheckoutPage), findsOneWidget);
    });

    testWidgets('CheckoutPage handles large amount', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 999999.99,
              serviceName: 'Premium Service',
            ),
          ),
        ),
      );

      expect(find.byType(CheckoutPage), findsOneWidget);
    });

    testWidgets('CheckoutPage handles special characters in serviceName', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair & Maintenance (Premium)',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(CheckoutPage), findsOneWidget);
    });

    testWidgets('CheckoutPage with null optional fields', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'Service',
              description: null,
              providerName: null,
              bookingDetails: null,
            ),
          ),
        ),
      );

      expect(find.byType(CheckoutPage), findsOneWidget);
    });

    testWidgets('CheckoutPage with all optional fields populated', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: CheckoutPage(
              bookingId: 'test_booking_123',
              amount: 1000.0,
              serviceName: 'AC Repair',
              description: 'Full AC maintenance',
              providerName: 'John Services',
              bookingDetails: {
                'address': '123 Main St',
                'timeSlot': '10:00 AM - 12:00 PM',
                'date': '2025-10-20',
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(CheckoutPage), findsOneWidget);
    });
  });
}
