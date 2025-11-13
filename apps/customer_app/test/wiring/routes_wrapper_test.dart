import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:customer_app/features/categories/domain/models/main_category.dart';
import 'package:customer_app/features/categories/domain/models/service.dart'
    as domain_service;
import 'package:customer_app/features/categories/domain/models/service_variant.dart';
import 'package:customer_app/features/categories/domain/models/sub_category.dart';
import 'package:customer_app/features/categories/presentation/pages/service_overview_wrapper.dart';
import 'package:customer_app/features/categories/presentation/pages/service_overview_page.dart';
import 'package:customer_app/features/categories/presentation/pages/services_listing_page.dart';
import 'package:customer_app/features/categories/presentation/pages/services_listing_wrapper.dart';
import 'package:customer_app/features/categories/presentation/pages/sub_categories_wrapper.dart';
import 'package:customer_app/features/categories/presentation/pages/visual_subcategory_page.dart';
import 'package:customer_app/features/services/presentation/pages/service_detail_page_v3.dart';
import 'package:customer_app/features/services/presentation/pages/service_detail_wrapper.dart';

void main() {
  const gradient = LinearGradient(
    colors: [Color(0xFF2196F3), Color(0xFF4CAF50)],
  );

  domain_service.Service buildService() {
    return domain_service.Service(
      id: 'svc-1',
      subCategoryId: 'sub-1',
      name: 'Premium Cleaning',
      description: 'Deep clean with modern equipment.',
      imageUrl: '',
      basePrice: 1299.0,
      durationMinutes: 90,
      rating: 4.8,
      reviewCount: 120,
      includes: const ['Equipment included'],
      badges: const ['Top Rated'],
      variants: const [
        ServiceVariant(
          id: 'standard',
          name: 'Standard',
          price: 1299.0,
          durationMinutes: 90,
          isDefault: true,
        ),
      ],
    );
  }

  MainCategory buildMainCategory() {
    final service = buildService();
    final subCategory = SubCategory(
      id: 'sub-1',
      parentCategoryId: 'main-1',
      name: 'Home Cleaning',
      description: 'Keep your home spotless with professional cleaners.',
      imageUrl: '',
      services: [service],
    );

    return MainCategory(
      id: 'main-1',
      name: 'Home Care',
      description: 'All things home maintenance.',
      imageUrl: '',
      icon: Icons.cleaning_services_outlined,
      gradient: gradient,
      subCategories: [subCategory],
    );
  }

  testWidgets(
    'SubCategoriesWrapper renders VisualSubcategoryPage when USE_V2_UI',
    (tester) async {
      final category = buildMainCategory();

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: SubCategoriesWrapper(mainCategory: category),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(SubCategoriesWrapper), findsOneWidget);
      expect(find.byType(VisualSubcategoryPage), findsOneWidget);
    },
  );

  testWidgets('ServicesListingWrapper renders modern listing page', (
    tester,
  ) async {
    final category = buildMainCategory();
    final subCategory = category.subCategories.first;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ServicesListingWrapper(
            mainCategory: category,
            subCategory: subCategory,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(ServicesListingWrapper), findsOneWidget);
    expect(find.byType(ServicesListingPage), findsOneWidget);
  });

  testWidgets(
    'ServiceDetailWrapper maps to V3 detail page while flag enabled',
    (tester) async {
      final service = buildService();

      await tester.pumpWidget(
        MaterialApp(home: ServiceDetailWrapper(service: service)),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ServiceDetailWrapper), findsOneWidget);
      expect(find.byType(ServiceDetailPageV3), findsOneWidget);
    },
  );

  testWidgets(
    'ServiceOverviewWrapper renders modern overview when flag enabled',
    (tester) async {
      final category = buildMainCategory();
      final subCategory = category.subCategories.first;
      final service = subCategory.services.first;

      await tester.pumpWidget(
        ProviderScope(
          overrides: const [],
          child: MaterialApp(
            home: ServiceOverviewWrapper(
              mainCategory: category,
              subCategory: subCategory,
              service: service,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ServiceOverviewPage), findsOneWidget);
    },
  );
}
