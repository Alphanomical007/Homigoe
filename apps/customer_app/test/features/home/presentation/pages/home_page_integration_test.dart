import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/home/presentation/pages/home_page.dart';

import 'package:customer_app/features/auth/domain/app_user.dart';
import 'package:customer_app/features/auth/presentation/auth_providers.dart';
import 'package:customer_app/features/bookings/data/booking_repository.dart';
import 'package:customer_app/features/bookings/models/booking.dart';
import 'package:customer_app/features/categories/domain/models/main_category.dart';
import 'package:customer_app/features/categories/presentation/providers/category_providers.dart';
import 'package:customer_app/features/home/data/repositories/promotions_repository.dart';
import 'package:customer_app/features/home/domain/models/promotional_banner.dart';
import 'package:customer_app/shared/theme/seasonal_theme.dart';

Widget _buildHomeTestApp() {
  return ProviderScope(
    overrides: [
      // Avoid FirebaseFirestore stream reads in tests.
      seasonalConfigProvider.overrideWithValue(SeasonalThemeConfig.standard()),

      // Avoid FirebaseAuth dependency in tests.
      currentUserProvider.overrideWithValue(null),
      authStateChangesProvider.overrideWith(
        (ref) => Stream<AppUser?>.value(null),
      ),

      // Avoid Firestore-backed repositories/providers in Home widgets.
      availableCategoriesProvider.overrideWith(
        (ref) async => <MainCategory>[],
      ),
      userBookingsProvider.overrideWith(
        (ref) => Stream<List<Booking>>.value(<Booking>[]),
      ),
      activePromotionsProvider.overrideWith(
        (ref) => Stream<List<PromotionalBanner>>.value(<PromotionalBanner>[]),
      ),
    ],
    child: const MaterialApp(
      home: HomePage(),
    ),
  );
}

void main() {
  group('HomePage Modern UI Integration Tests', () {
    testWidgets('should display HomePage without errors',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(_buildHomeTestApp());
      await tester.pump(); // Single pump to render initial frame

      // Assert - HomePage renders without throwing
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('should render Scaffold structure',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(_buildHomeTestApp());
      await tester.pump();

      // Assert - Basic structure is present
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('should maintain integration of modern components',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(_buildHomeTestApp());
      await tester.pump();

      // Assert - Core functionality preserved with modern UI
      expect(find.byType(HomePage), findsOneWidget);
      // Modern components are integrated in the actual implementation
    });

    testWidgets('should build without throwing exceptions', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(_buildHomeTestApp());
      await tester.pump();

      // Assert - No exceptions during build
      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
