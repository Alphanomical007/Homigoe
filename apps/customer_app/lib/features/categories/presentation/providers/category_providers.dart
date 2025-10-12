import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_category_repository.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';

/// Provides access to the category repository (mock data for now).
final categoryRepositoryProvider = Provider<MockCategoryRepository>((ref) {
  return const MockCategoryRepository();
});

/// All main categories.
final mainCategoriesProvider = Provider<List<MainCategory>>((ref) {
  return ref.watch(categoryRepositoryProvider).getMainCategories();
});

/// Fetches a main category by ID.
final mainCategoryByIdProvider = Provider.family<MainCategory?, String>((ref, id) {
  return ref.watch(categoryRepositoryProvider).getMainCategoryById(id);
});

/// Fetches a sub-category by ID.
final subCategoryByIdProvider = Provider.family<SubCategory?, String>((ref, id) {
  return ref.watch(categoryRepositoryProvider).getSubCategoryById(id);
});

/// Fetches a service by ID.
final serviceByIdProvider = Provider.family<Service?, String>((ref, id) {
  return ref.watch(categoryRepositoryProvider).getServiceById(id);
});

/// Popular services shown for quick discovery.
final popularServicesProvider = Provider<List<Service>>((ref) {
  return ref.watch(categoryRepositoryProvider).getPopularServices();
});
