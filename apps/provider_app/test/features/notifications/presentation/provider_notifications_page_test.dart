import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider_app/features/home/domain/models/provider_job.dart';
import 'package:provider_app/features/notifications/data/services/provider_notification_service.dart';
import 'package:provider_app/features/notifications/domain/models/notification_inbox_summary.dart';
import 'package:provider_app/features/notifications/domain/models/provider_notification.dart';
import 'package:provider_app/features/notifications/presentation/pages/provider_notifications_page.dart';
import 'package:provider_app/features/notifications/presentation/providers/notification_providers.dart';
import 'package:provider_app/features/notifications/presentation/widgets/provider_notification_tile.dart';
import 'package:provider_app/features/jobs/data/services/job_firestore_service.dart';
import 'package:provider_app/features/jobs/presentation/pages/active_job_details_screen.dart';

class _MockProviderNotificationService extends Mock
    implements ProviderNotificationService {}

class _MockJobFirestoreService extends Mock implements JobFirestoreService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockProviderNotificationService notificationService;
  late _MockJobFirestoreService jobService;

  setUpAll(() {
    registerFallbackValue(const NotificationInboxSummary(unreadCount: 0));
  });

  setUp(() {
    notificationService = _MockProviderNotificationService();
    jobService = _MockJobFirestoreService();

    when(() => notificationService.markAsRead(any())).thenAnswer((_) async {});
    when(() => jobService.watchJobById(any())).thenAnswer(
      (_) => const Stream<ProviderJob?>.empty(),
    );
    JobFirestoreService.debugOverride(jobService);
    addTearDown(JobFirestoreService.resetDebugOverride);
  });

  ProviderNotification buildNotification({
    String? deepLink,
    String? orderId,
    bool isRead = false,
  }) {
    final Map<String, dynamic> metadata = <String, dynamic>{};
    if (deepLink != null) {
      metadata['deepLink'] = deepLink;
    }
    if (orderId != null) {
      metadata['orderId'] = orderId;
    }

    return ProviderNotification(
      id: 'notification-${deepLink ?? orderId ?? 'default'}',
      type: 'order_update',
      title: 'Update available',
      body: 'Check latest details',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      metadata: metadata,
      isRead: isRead,
    );
  }

  ProviderJob buildJob(String id) {
    final DateTime now = DateTime.now();
    return ProviderJob(
      id: id,
      customerId: 'customer-1',
      customerName: 'Alex Doe',
      customerPhone: '+91 99999 99999',
      serviceName: 'AC Maintenance',
      serviceDescription: 'Full service including gas top-up.',
      serviceIcon: 'ac',
      scheduledDate: now.add(const Duration(hours: 2)),
      timeSlot: '14:00 - 15:00',
      address: '221B Baker Street, Bengaluru',
      price: 899,
      status: JobStatus.confirmed,
      createdAt: now.subtract(const Duration(days: 1)),
    );
  }

  Widget buildUnderTest({
    required ProviderNotification notification,
    NotificationInboxSummary inboxSummary = const NotificationInboxSummary(
      unreadCount: 1,
    ),
    Map<String, WidgetBuilder>? routes,
  }) {
    return ProviderScope(
      overrides: [
        providerIdProvider.overrideWith(
          (ref) => Future<String>.value('provider-test-1'),
        ),
        providerNotificationsProvider.overrideWith((ref) {
          return Stream<List<ProviderNotification>>.value(
            <ProviderNotification>[notification],
          );
        }),
        providerNotificationInboxProvider.overrideWith((ref) {
          return Stream<NotificationInboxSummary?>.value(inboxSummary);
        }),
        providerNotificationServiceProvider.overrideWithValue(
          notificationService,
        ),
        jobFirestoreServiceProvider.overrideWithValue(jobService),
      ],
      child: MaterialApp(
        routes: routes ?? const <String, WidgetBuilder>{},
        home: const ProviderNotificationsPage(),
      ),
    );
  }

  testWidgets(
    'tapping a deep-link notification pushes named route without fetching job',
    (WidgetTester tester) async {
      final ProviderNotification notification = buildNotification(
        deepLink: '/earnings',
      );

      await tester.pumpWidget(
        buildUnderTest(
          notification: notification,
          routes: <String, WidgetBuilder>{
            '/earnings': (_) => const Scaffold(body: Text('Earnings Overview')),
          },
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(ProviderNotificationTile), findsOneWidget);

      await tester.tap(find.byType(ProviderNotificationTile));
      await tester.pumpAndSettle();

      expect(find.text('Earnings Overview'), findsOneWidget);
      verify(() => notificationService.markAsRead(notification.id)).called(1);
      verifyNever(() => jobService.getJobById(any()));
    },
  );

  testWidgets(
    'tapping an order notification loads job and opens job details screen',
    (WidgetTester tester) async {
      const String orderId = 'job-42';
      final ProviderNotification notification = buildNotification(
        orderId: orderId,
      );
      final ProviderJob job = buildJob(orderId);

      when(() => jobService.getJobById(orderId)).thenAnswer((_) async => job);
      when(() => jobService.watchJobById(orderId)).thenAnswer(
        (_) => Stream<ProviderJob?>.value(job),
      );

      await tester.pumpWidget(buildUnderTest(notification: notification));

      await tester.pumpAndSettle();
      expect(find.byType(ProviderNotificationTile), findsOneWidget);

      await tester.tap(find.byType(ProviderNotificationTile));
      await tester.pumpAndSettle();

      verify(() => jobService.getJobById(orderId)).called(1);
      expect(find.byType(ActiveJobDetailsScreen), findsOneWidget);
    },
  );
}
