import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/service.dart';
import './main_categories_provider.dart';

/// Provider for all services
final allServicesProvider = Provider<List<Service>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getAllServices();
});

/// Provider for services filtered by sub-category ID
final servicesForSubCategoryProvider =
    Provider.family<List<Service>, String>((ref, subCategoryId) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getServicesForSubCategory(subCategoryId);
});

/// Provider for a specific service by ID
final serviceByIdProvider = Provider.family<Service?, String>((ref, id) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getServiceById(id);
});

/// Provider for popular services
final popularServicesProvider = Provider<List<Service>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getPopularServices();
});

/// State notifier for selected service
class SelectedServiceNotifier extends StateNotifier<Service?> {
  SelectedServiceNotifier() : super(null);

  void selectService(Service? service) {
    state = service;
  }

  void clearSelection() {
    state = null;
  }
}

/// Provider for the currently selected service
final selectedServiceProvider =
    StateNotifierProvider<SelectedServiceNotifier, Service?>((ref) {
  return SelectedServiceNotifier();
});

/// State notifier for service sorting
enum ServiceSortOption {
  popularity,
  priceLowToHigh,
  priceHighToLow,
  rating,
}

class ServiceSortNotifier extends StateNotifier<ServiceSortOption> {
  ServiceSortNotifier() : super(ServiceSortOption.popularity);

  void setSortOption(ServiceSortOption option) {
    state = option;
  }
}

/// Provider for service sort option
final serviceSortProvider =
    StateNotifierProvider<ServiceSortNotifier, ServiceSortOption>((ref) {
  return ServiceSortNotifier();
});

/// Provider for sorted services based on selected sort option
final sortedServicesForSubCategoryProvider =
    Provider.family<List<Service>, String>((ref, subCategoryId) {
  final services = ref.watch(servicesForSubCategoryProvider(subCategoryId));
  final sortOption = ref.watch(serviceSortProvider);

  final sortedList = List<Service>.from(services);

  switch (sortOption) {
    case ServiceSortOption.popularity:
      sortedList.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
      break;
    case ServiceSortOption.priceLowToHigh:
      sortedList.sort((a, b) => a.basePrice.compareTo(b.basePrice));
      break;
    case ServiceSortOption.priceHighToLow:
      sortedList.sort((a, b) => b.basePrice.compareTo(a.basePrice));
      break;
    case ServiceSortOption.rating:
      sortedList.sort((a, b) => b.rating.compareTo(a.rating));
      break;
  }

  return sortedList;
});
