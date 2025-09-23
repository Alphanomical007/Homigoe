import 'injection_container.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/domain/usecases/login_usecase.dart';
import '../../features/authentication/domain/usecases/register_usecase.dart';
import '../../features/authentication/domain/usecases/logout_usecase.dart';

/// Module for registering authentication-related dependencies
class AuthModule {
  static void register() {
    // TODO: Register repository implementation when created
    // serviceLocator.registerSingleton<AuthRepository>(AuthRepositoryImpl());
    
    // Register use cases
    serviceLocator.registerFactory<LoginUseCase>(
      () => LoginUseCase(serviceLocator.get<AuthRepository>()),
    );
    
    serviceLocator.registerFactory<RegisterUseCase>(
      () => RegisterUseCase(serviceLocator.get<AuthRepository>()),
    );
    
    serviceLocator.registerFactory<LogoutUseCase>(
      () => LogoutUseCase(serviceLocator.get<AuthRepository>()),
    );
  }
}