import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/sub_category.dart';
import './main_categories_provider.dart';

/// Provider for all sub-categories
final allSubCategoriesProvider = Provider<List<SubCategory>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getAllSubCategories();
});

/// Provider for sub-categories filtered by main category ID
final subCategoriesForMainProvider =
    Provider.family<List<SubCategory>, String>((ref, mainCategoryId) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getSubCategoriesForMainCategory(mainCategoryId);
});

/// Provider for a specific sub-category by ID
final subCategoryByIdProvider = Provider.family<SubCategory?, String>((ref, id) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getSubCategoryById(id);
});

/// State notifier for selected sub-category
class SelectedSubCategoryNotifier extends StateNotifier<SubCategory?> {
  SelectedSubCategoryNotifier() : super(null);

  void selectCategory(SubCategory? category) {
    state = category;
  }

  void clearSelection() {
    state = null;
  }
}

/// Provider for the currently selected sub-category
final selectedSubCategoryProvider =
    StateNotifierProvider<SelectedSubCategoryNotifier, SubCategory?>((ref) {
  return SelectedSubCategoryNotifier();
});
