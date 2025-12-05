import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/data/service_search_query.dart';
import '../../services/data/services_repository.dart';
import '../../../data/models/service_model.dart';

const _defaultCenter = GeoPoint(12.9716, 77.5946);
const _defaultRadiusKm = 15.0;

class ServiceSearchController extends StateNotifier<ServiceSearchQuery> {
  ServiceSearchController()
      : super(const ServiceSearchQuery(
          text: '',
          center: _defaultCenter,
          radiusKm: _defaultRadiusKm,
        ));

  void updateText(String value) {
    state = state.copyWith(text: value);
  }

  void updatePriceRange({double? min, double? max}) {
    state = state.copyWith(minPrice: min, maxPrice: max);
  }

  void clearPriceRange() {
    state = ServiceSearchQuery(
      text: state.text,
      ratingBand: state.ratingBand,
      center: state.center,
      radiusKm: state.radiusKm,
    );
  }

  void updateRatingBand(String? band) {
    if (band == null) {
      state = ServiceSearchQuery(
        text: state.text,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
        center: state.center,
        radiusKm: state.radiusKm,
      );
    } else {
      state = state.copyWith(ratingBand: band);
    }
  }

  void updateRadius(double radiusKm) {
    final center = state.center ?? _defaultCenter;
    state = state.copyWith(center: center, radiusKm: radiusKm);
  }

  void setLocation(GeoPoint? center) {
    state = state.copyWith(center: center ?? _defaultCenter);
  }

  void toggleAvailableToday(bool enabled) {
    state = state.copyWith(availableToday: enabled);
  }
}

final serviceSearchControllerProvider =
    StateNotifierProvider<ServiceSearchController, ServiceSearchQuery>((ref) {
  return ServiceSearchController();
});

final serviceSearchResultsProvider =
    StreamProvider.autoDispose<List<ServiceModel>>((ref) {
  final query = ref.watch(serviceSearchControllerProvider);
  final repository = ref.watch(servicesRepositoryProvider);
  return repository.searchServices(query);
});
