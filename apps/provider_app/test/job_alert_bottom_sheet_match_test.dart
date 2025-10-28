import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:provider_app/features/home/domain/models/provider_job.dart';
import 'package:provider_app/features/home/presentation/widgets/job_alert_bottom_sheet.dart';

void main() {
  testWidgets('job alert surface shows match details', (WidgetTester tester) async {
    final ProviderJob job = ProviderJob(
      id: 'booking-123',
      customerId: 'customer-123',
      customerName: 'Demo Customer',
      customerPhone: '+1 555 0100',
      serviceName: 'AC Service & Repair',
      serviceDescription: 'Complete AC care',
      serviceIcon: 'ac',
      serviceCategory: 'AC Service & Repair',
      serviceCategoryKey: 'ac-service-repair',
      scheduledDate: DateTime(2025, 1, 1, 10),
      timeSlot: '10:00 AM - 11:00 AM',
      address: '221B Baker Street, London',
      price: 1499,
      status: JobStatus.pending,
      instructions: 'Ring the bell twice.',
      createdAt: DateTime(2024, 12, 31, 15),
      providerMatchStrategy: 'auto',
      providerMatchedServiceKey: 'ac-service-repair',
      providerServices: const <String>['AC Service & Repair', 'Home Cleaning'],
      providerServiceKeys: const <String>['ac-service-repair', 'home-cleaning'],
    );

    await tester.pumpWidget(
      CupertinoApp(
        home: Builder(
          builder: (BuildContext context) {
            return CupertinoPageScaffold(
              navigationBar: const CupertinoNavigationBar(middle: Text('Alert Preview')),
              child: Center(
                child: CupertinoButton(
                  onPressed: () {
                    showJobAlert(context: context, job: job);
                  },
                  child: const Text('Open Alert'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open Alert'));
    await tester.pumpAndSettle();

    expect(find.text('Match Type'), findsOneWidget);
    expect(find.textContaining('Auto-matched by system'), findsOneWidget);
    expect(find.textContaining('Ac Service Repair'), findsOneWidget);
  });
}
