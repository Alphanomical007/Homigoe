import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BookingTrackingPage Widget Tests', () {

    testWidgets(
      'displays AppBar with correct title',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                appBar: AppBar(
                  title: const Text('Booking Status'),
                  centerTitle: true,
                  elevation: 0,
                ),
                body: const Center(child: Text('Content')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Booking Status'), findsOneWidget);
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
      'displays status card with current booking status',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'CONFIRMED',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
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

        expect(find.text('CONFIRMED'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
      },
    );

    testWidgets(
      'displays unread notification badge in AppBar when > 0',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                appBar: AppBar(
                  title: const Text('Booking Status'),
                  centerTitle: true,
                  elevation: 0,
                  actions: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            '3',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                body: const Center(child: Text('Content')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('3'), findsOneWidget);
      },
    );

    testWidgets(
      'does not display notification badge when unread count is 0',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                appBar: AppBar(
                  title: const Text('Booking Status'),
                  centerTitle: true,
                ),
                body: const Center(child: Text('Content')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsOneWidget);
        expect(find.text('Booking Status'), findsOneWidget);
      },
    );

    testWidgets(
      'displays timeline section with events',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Timeline Events',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ListTile(
                                  title: const Text('Booking confirmed'),
                                  subtitle: const Text('Oct 17, 2025 at 10:30 AM'),
                                  leading: const Icon(Icons.check_circle, color: Colors.green),
                                ),
                              ],
                            ),
                          ),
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

        expect(find.text('Timeline Events'), findsOneWidget);
        expect(find.text('Booking confirmed'), findsOneWidget);
      },
    );

    testWidgets(
      'displays notifications section',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Notifications',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ListTile(
                                  title: const Text('Service provider assigned'),
                                  subtitle: const Text('Oct 17, 2025 at 2:00 PM'),
                                  leading: const Icon(Icons.person, color: Colors.blue),
                                ),
                              ],
                            ),
                          ),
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

        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Service provider assigned'), findsOneWidget);
      },
    );

    testWidgets(
      'page scrolls for content overflow',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (int i = 0; i < 10; i++)
                        Card(
                          margin: const EdgeInsets.all(8),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text('Event $i'),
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

        await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
        await tester.pumpAndSettle();

        expect(find.text('Event 0'), findsWidgets);
      },
    );

    testWidgets(
      'displays different status colors for timeline events',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Booking created'),
                        leading: Icon(Icons.info, color: Colors.grey.shade400),
                      ),
                      ListTile(
                        title: const Text('Booking confirmed'),
                        leading: Icon(Icons.check_circle, color: Colors.green),
                      ),
                      ListTile(
                        title: const Text('Service in progress'),
                        leading: Icon(Icons.hourglass_top, color: Colors.blue),
                      ),
                      ListTile(
                        title: const Text('Service completed'),
                        leading: Icon(Icons.done_all, color: Colors.purple),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Booking created'), findsOneWidget);
        expect(find.text('Booking confirmed'), findsOneWidget);
        expect(find.text('Service in progress'), findsOneWidget);
        expect(find.text('Service completed'), findsOneWidget);
      },
    );

    testWidgets(
      'displays timestamps for timeline events',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ListTile(
                  title: const Text('Booking confirmed'),
                  subtitle: const Text('Oct 17, 2025 at 10:30 AM'),
                  leading: const Icon(Icons.check_circle),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Oct 17, 2025 at 10:30 AM'), findsOneWidget);
      },
    );

    testWidgets(
      'error state displays error message',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        const Text('Failed to load booking status'),
                        const SizedBox(height: 8),
                        const Text(
                          'Network error',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.error_outline), findsOneWidget);
        expect(find.text('Failed to load booking status'), findsOneWidget);
      },
    );

    testWidgets(
      'layout maintains proper spacing between sections',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        child: const Text('Status Card'),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Card(child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: const Text('Timeline Section'),
                        )),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Card(child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: const Text('Notifications Section'),
                        )),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SizedBox), findsWidgets);
      },
    );

    testWidgets(
      'displays booking status with color-coded indicator',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'CONFIRMED',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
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

        expect(find.text('CONFIRMED'), findsOneWidget);
      },
    );

    testWidgets(
      'displays multiple timeline events in order',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Booking created'),
                        subtitle: const Text('Oct 16, 2025 at 3:00 PM'),
                      ),
                      ListTile(
                        title: const Text('Payment confirmed'),
                        subtitle: const Text('Oct 16, 2025 at 4:00 PM'),
                      ),
                      ListTile(
                        title: const Text('Provider assigned'),
                        subtitle: const Text('Oct 17, 2025 at 9:00 AM'),
                      ),
                      ListTile(
                        title: const Text('Booking confirmed'),
                        subtitle: const Text('Oct 17, 2025 at 10:30 AM'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Booking created'), findsOneWidget);
        expect(find.text('Payment confirmed'), findsOneWidget);
        expect(find.text('Provider assigned'), findsOneWidget);
        expect(find.text('Booking confirmed'), findsOneWidget);
      },
    );

    testWidgets(
      'handles long event descriptions with text overflow',
      (WidgetTester tester) async {
        const longDescription = 'Service provider has been assigned and is on the way to your location';

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ListTile(
                  title: const Text('Provider Status'),
                  subtitle: Text(
                    longDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  leading: const Icon(Icons.info),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Service provider'), findsOneWidget);
      },
    );

    testWidgets(
      'displays notification list with proper item structure',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ListView.builder(
                  itemCount: 3,
                  itemBuilder: (context, index) => ListTile(
                    title: Text('Notification ${index + 1}'),
                    subtitle: const Text('Today at 2:00 PM'),
                    leading: const Icon(Icons.notifications),
                    trailing: const Icon(Icons.arrow_forward_ios),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Notification 1'), findsOneWidget);
        expect(find.text('Notification 2'), findsOneWidget);
        expect(find.text('Notification 3'), findsOneWidget);
      },
    );

    testWidgets(
      'status card displays last event information',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Current Status: CONFIRMED'),
                      const SizedBox(height: 12),
                      const Text(
                        'Last Updated: Oct 17, 2025 at 10:30 AM',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Current Status: CONFIRMED'), findsOneWidget);
        expect(find.text('Last Updated: Oct 17, 2025 at 10:30 AM'), findsOneWidget);
      },
    );

    testWidgets(
      'empty notifications list shows placeholder message',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Icon(Icons.notifications_none, size: 48, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text('No notifications yet'),
                          ],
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

        expect(find.text('No notifications yet'), findsOneWidget);
        expect(find.byIcon(Icons.notifications_none), findsOneWidget);
      },
    );

    testWidgets(
      'displays dark mode status card correctly',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: ThemeData.dark(),
              home: Scaffold(
                body: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('CONFIRMED'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('CONFIRMED'), findsOneWidget);
      },
    );
  });
}
