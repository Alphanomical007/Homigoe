import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services_repository.dart';
import '../../../../data/models/service_model.dart';

/// Stream provider that watches the services collection in Firestore
/// 
/// This provider:
/// - Listens to real-time updates from Firestore
/// - Automatically rebuilds UI when services change
/// - Handles loading and error states
/// - Filters for active services only
final servicesStreamProvider = StreamProvider<List<ServiceModel>>((ref) {
  final repository = ref.watch(servicesRepositoryProvider);
  
  // Return stream of active services from Firestore
  return repository.getActiveServices();
});

/// Provider for accessing the services repository
final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository();
});
