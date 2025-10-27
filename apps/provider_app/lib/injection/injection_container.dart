/// Simple dependency injection container
/// This is a basic implementation. Consider using packages like get_it or riverpod for production
class InjectionContainer {
  static final InjectionContainer _instance = InjectionContainer._internal();
  factory InjectionContainer() => _instance;
  InjectionContainer._internal();

  final Map<Type, dynamic> _services = {};
  final Map<Type, dynamic Function()> _factories = {};

  /// Register a singleton service
  void registerSingleton<T>(T instance) {
    _services[T] = instance;
  }

  /// Register a factory function
  void registerFactory<T>(T Function() factory) {
    _factories[T] = factory;
  }

  /// Get a service instance
  T get<T>() {
    // First check if we have a singleton
    if (_services.containsKey(T)) {
      return _services[T] as T;
    }

    // Then check if we have a factory
    if (_factories.containsKey(T)) {
      return _factories[T]!() as T;
    }

    throw Exception('Service of type $T is not registered');
  }

  /// Check if a service is registered
  bool isRegistered<T>() {
    return _services.containsKey(T) || _factories.containsKey(T);
  }

  /// Clear all services (useful for testing)
  void reset() {
    _services.clear();
    _factories.clear();
  }
}

/// Global instance for easy access
final serviceLocator = InjectionContainer();
