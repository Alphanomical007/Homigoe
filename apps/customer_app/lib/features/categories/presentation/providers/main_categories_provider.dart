import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/main_category.dart';
import '../../data/mock_category_repository.dart';

/// Provider for the mock category repository
final categoryRepositoryProvider = Provider<MockCategoryRepository>((ref) {
  return MockCategoryRepository();
});

/// Provider for all main categories
final mainCategoriesProvider = Provider<List<MainCategory>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getAllMainCategories();
});

/// Provider for a specific main category by ID
final mainCategoryByIdProvider = Provider.family<MainCategory?, String>((ref, id) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getMainCategoryById(id);
});

/// State notifier for selected main category
class SelectedMainCategoryNotifier extends StateNotifier<MainCategory?> {
  SelectedMainCategoryNotifier() : super(null);

  void selectCategory(MainCategory? category) {
    state = category;
  }

  void clearSelection() {
    state = null;
  }
}

/// Provider for the currently selected main category
final selectedMainCategoryProvider =
    StateNotifierProvider<SelectedMainCategoryNotifier, MainCategory?>((ref) {
  return SelectedMainCategoryNotifier();
});
