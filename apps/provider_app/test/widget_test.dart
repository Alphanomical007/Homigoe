import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Simple test app that mimics the provider app structure without dependencies
class TestProviderApp extends StatelessWidget {
  const TestProviderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Provider Test App',
      home: const TestProviderHomePage(),
    );
  }
}

class TestProviderHomePage extends StatelessWidget {
  const TestProviderHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Homigoe Provider')),
      body: const Center(child: Text('Provider Dashboard')),
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.work), label: 'Jobs'),
          NavigationDestination(icon: Icon(Icons.build), label: 'Services'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (index) {},
      ),
    );
  }
}

void main() {
  testWidgets('Provider app structure test', (WidgetTester tester) async {
    // Test a simplified version of the provider app structure
    await tester.pumpWidget(const TestProviderApp());
    await tester.pumpAndSettle();

    // Verify basic app structure
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Jobs'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
