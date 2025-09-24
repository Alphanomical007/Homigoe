import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/services/data/services_repository.dart';

/// Service for initializing app data on startup
class AppInitializationService {
  final ServicesRepository _servicesRepository;

  AppInitializationService(this._servicesRepository);

  /// Initialize all app data
  Future<void> initializeApp() async {
    try {
      // Initialize services data
      await _servicesRepository.initializeServices();
      
      debugPrint('✅ App initialization completed');
    } catch (e) {
      debugPrint('❌ App initialization failed: $e');
      rethrow;
    }
  }
}

/// Provider for app initialization service
final appInitializationServiceProvider = Provider<AppInitializationService>((ref) {
  final servicesRepository = ref.read(servicesRepositoryProvider);
  return AppInitializationService(servicesRepository);
});