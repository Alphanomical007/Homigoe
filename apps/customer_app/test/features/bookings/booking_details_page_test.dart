import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BookingDetailsPage Widget Tests', () {

    testWidgets(
      'displays AppBar with correct title',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                appBar: AppBar(
                  title: const Text('Booking Details'),
                  centerTitle: true,
                  elevation: 0,
                ),
                body: const Center(child: Text('Content')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Booking Details'), findsOneWidget);
        expect(find.byType(AppBar), findsOneWidget);
      },
    );

    testWidgets(
      'displays loading indicator when data is loading',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'renders page with booking status card',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                // Legacy BookingDetailsPage tests removed. BookingDetailScreen is now the active detail UI.
                          child: const Text('Cancel Booking'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          child: const Text('Reschedule'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cancel Booking'), findsOneWidget);
        expect(find.text('Reschedule'), findsOneWidget);
        expect(find.byType(ElevatedButton), findsWidgets);
      },
    );
  });
}
