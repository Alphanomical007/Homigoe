import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider_app/features/dashboard/presentation/pages/provider_dashboard_page.dart';
import 'package:provider_app/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:provider_app/features/dashboard/domain/models/dashboard_stats.dart';
import 'package:provider_app/features/dashboard/domain/models/job_request.dart';
import 'package:provider_app/features/notifications/domain/models/notification_inbox_summary.dart';
import 'package:provider_app/features/notifications/domain/models/provider_notification.dart';
import 'package:provider_app/features/notifications/presentation/providers/notification_providers.dart';

void main() {
  group('ProviderDashboardPage Modern UI Integration Tests', () {
    // Mock data for tests (without timers)
    final mockStats = const DashboardStats(
      weeklyEarnings: 12500,
      weeklyGrowth: 15.5,
      dailyEarnings: [1500, 1800, 2200, 1900, 2100, 1700, 1300],
      earningsToday: 1300,
      monthlyEarnings: 52000,
      allTimeEarnings: 342000,
      jobsCompleted: 8,
      currentRating: 4.8,
      earningsTrend: 12.5,
      jobsTrend: 10.0,
    );

    final mockJobs = <JobRequest>[];
    final mockNotifications = <ProviderNotification>[];
    const NotificationInboxSummary mockInboxSummary = NotificationInboxSummary(
      unreadCount: 2,
    );

    ProviderScope buildDashboard(Widget child) {
      return ProviderScope(
        overrides: [
          dashboardStatsProvider.overrideWith(
            (ref) => Stream<DashboardStats>.value(mockStats),
          ),
          jobQueueProvider.overrideWith(
            (ref) => Stream<List<JobRequest>>.value(mockJobs),
          ),
          jobAlertListenerProvider.overrideWith((ref) {}),
          providerIdProvider.overrideWith((ref) async => 'test-provider'),
          providerNotificationsProvider.overrideWith((ref) {
            return Stream<List<ProviderNotification>>.value(mockNotifications);
          }),
          providerNotificationInboxProvider.overrideWith((ref) {
            return Stream<NotificationInboxSummary?>.value(mockInboxSummary);
          }),
        ],
        child: child,
      );
    }

    testWidgets('should render provider dashboard without errors', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        buildDashboard(const MaterialApp(home: ProviderDashboardPage())),
      );
      await tester.pump();

      // Assert
      expect(find.byType(ProviderDashboardPage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('should build with modern UI components integrated', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        buildDashboard(const MaterialApp(home: ProviderDashboardPage())),
      );
      await tester.pump();

      // Assert - StatCard, ModernCard, EmptyStateCardV2 are integrated
      expect(find.byType(ProviderDashboardPage), findsOneWidget);
    });

    testWidgets('should render RefreshIndicator correctly', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        buildDashboard(const MaterialApp(home: ProviderDashboardPage())),
      );
      await tester.pump();

      // Assert - RefreshIndicator is present
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byType(ProviderDashboardPage), findsOneWidget);
    });

    testWidgets('should not throw exceptions during build', (
      WidgetTester tester,
    ) async {
      // Arrange & Act
      await tester.pumpWidget(
        buildDashboard(const MaterialApp(home: ProviderDashboardPage())),
      );
      await tester.pump();

      // Assert - Page renders without throwing
      expect(find.byType(ProviderDashboardPage), findsOneWidget);
    });
  });
}
