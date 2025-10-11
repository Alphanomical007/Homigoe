import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/service_variant.dart';

/// State notifier for selected service variant
class SelectedVariantNotifier extends StateNotifier<ServiceVariant?> {
  SelectedVariantNotifier() : super(null);

  void selectVariant(ServiceVariant? variant) {
    state = variant;
  }

  void clearSelection() {
    state = null;
  }
}

/// Provider for the currently selected service variant
final selectedVariantProvider =
    StateNotifierProvider<SelectedVariantNotifier, ServiceVariant?>((ref) {
  return SelectedVariantNotifier();
});

/// Provider to get the effective price based on selected variant or base price
final effectivePriceProvider = Provider.family<double, String>((ref, serviceId) {
  final selectedVariant = ref.watch(selectedVariantProvider);
  
  if (selectedVariant != null) {
    return selectedVariant.price;
  }
  
  // If no variant selected, return base price from service
  // This would typically come from the service provider
  return 0.0;
});
