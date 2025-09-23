# Homigo Flutter Project Structure

This document describes the professional, feature-first folder structure implemented for both `customer_app` and `provider_app`.

## 📁 Folder Structure Overview

```
lib/
├── core/                     # Core application logic and utilities
├── shared/                   # Shared UI components and resources  
├── features/                 # Feature-based modules (Clean Architecture)
├── config/                   # App configuration and setup
├── injection/                # Dependency injection setup
└── main.dart                 # App entry point
```

## 🎯 Core Layer (`core/`)

Contains business-agnostic code used throughout the entire application:

- **`constants/`** - App-wide constants (API endpoints, app settings, routes)
- **`services/`** - Core services (API client, storage, authentication, notifications)
- **`utils/`** - Utility functions and helpers (validators, formatters, extensions)
- **`errors/`** - Error handling and custom exceptions
- **`network/`** - Network-related utilities (connection checker, network info)

## 🎨 Shared Layer (`shared/`)

Reusable UI components and design system:

- **`widgets/`** - Reusable UI components
  - `buttons/` - Custom button components
  - `forms/` - Form-related widgets
  - `dialogs/` - Dialog components
  - `cards/` - Card components
  - `navigation/` - Navigation widgets
- **`theme/`** - App theming and styling
  - `app_theme.dart` - Main theme configuration
  - `app_colors.dart` - Color scheme
  - `app_text_styles.dart` - Typography
  - `app_dimensions.dart` - Spacing and dimensions
- **`assets/`** - Asset path constants

## 🏗️ Features Layer (`features/`)

Feature-based modules following Clean Architecture:

Each feature contains three layers:
- **`data/`** - External data sources and repository implementations
  - `models/` - Data models and DTOs
  - `repositories/` - Repository implementations
  - `datasources/` - Remote and local data sources
- **`domain/`** - Business logic (framework-independent)
  - `entities/` - Business entities
  - `repositories/` - Repository contracts
  - `usecases/` - Business use cases
- **`presentation/`** - UI layer
  - `pages/` - Screen/page widgets
  - `widgets/` - Feature-specific widgets
  - `controllers/` - State management (BLoC/Cubit/GetX)

### Customer App Features:
- `authentication/` - User login, registration, password recovery
- `home/` - Dashboard and main navigation
- `search/` - Service and provider discovery
- `bookings/` - Booking management and history
- `profile/` - User profile management

### Provider App Features:
- `authentication/` - Provider authentication
- `home/` - Provider dashboard
- `services/` - Service management
- `schedule/` - Availability and schedule management
- `earnings/` - Financial tracking and payouts
- `profile/` - Provider profile management

## ⚙️ Config Layer (`config/`)

Application configuration and setup:

- **`routes/`** - Navigation and routing
  - `app_routes.dart` - Route definitions
  - `route_generator.dart` - Route generation logic
  - `route_names.dart` - Route name constants
- **`environment/`** - Environment-specific configuration
  - `dev_config.dart` - Development settings
  - `prod_config.dart` - Production settings
  - `base_config.dart` - Base configuration
- **`localization/`** - Internationalization setup

## 💉 Injection Layer (`injection/`)

Dependency injection and service locator:

- `injection_container.dart` - Main DI container
- `injection_modules.dart` - Feature-specific DI modules

## 🚀 Getting Started

1. **Navigation**: Use the routing system in `config/routes/`
2. **Theming**: Customize app appearance in `shared/theme/`
3. **New Features**: Create new features following the Clean Architecture pattern
4. **Shared Components**: Add reusable widgets to `shared/widgets/`
5. **Dependencies**: Register services in `injection/`

## 📋 Development Guidelines

### Adding a New Feature:
1. Create feature folder in `features/`
2. Add data, domain, and presentation layers
3. Implement entities, repositories, and use cases
4. Create UI pages and widgets
5. Register dependencies in injection module
6. Add routes to route generator

### Creating Reusable Components:
1. Add to appropriate folder in `shared/widgets/`
2. Follow design system colors and dimensions
3. Include proper documentation
4. Add to exports for easy importing

### State Management:
- Use your preferred solution (BLoC, Cubit, GetX, Riverpod)
- Keep controllers in `presentation/controllers/`
- Follow separation of concerns

## 🔧 Benefits

- ✅ **Scalable** - Easy to add new features
- ✅ **Maintainable** - Clear separation of concerns
- ✅ **Testable** - Each layer can be tested independently
- ✅ **Reusable** - Shared components across features
- ✅ **Team-Friendly** - Multiple developers can work on different features
- ✅ **Professional** - Industry-standard architecture patterns

## 📚 Recommended Packages

For a complete implementation, consider adding these packages to `pubspec.yaml`:

```yaml
dependencies:
  # State Management
  flutter_bloc: ^8.1.3
  # or provider: ^6.1.1
  # or get: ^4.6.6
  
  # Networking
  dio: ^5.4.0
  retrofit: ^4.0.3
  
  # Local Storage
  shared_preferences: ^2.2.2
  flutter_secure_storage: ^9.0.0
  
  # Dependency Injection
  get_it: ^7.6.4
  injectable: ^2.3.2
  
  # Navigation
  go_router: ^12.1.3
  
  # UI
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0
  
dev_dependencies:
  # Code Generation
  build_runner: ^2.4.7
  injectable_generator: ^2.4.1
  retrofit_generator: ^8.0.6
  
  # Testing
  mockito: ^5.4.2
  bloc_test: ^9.1.5
```

This structure provides a solid foundation for building scalable, maintainable Flutter applications!