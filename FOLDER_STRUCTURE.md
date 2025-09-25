# Homigo Flutter Architecture Guide

Both `customer_app` and `provider_app` follow the same polished, feature-first structure highlighted below. Think of `lib/` as your design system playground: every layer is intentional, Apple-inspired, and ready for rapid iteration without sacrificing clarity.

## 📁 High-Level Blueprint

```
lib/
├── core/                     # Cross-cutting logic (services, errors, utils)
├── shared/                   # Design system + reusable UI
├── features/                 # Clean Architecture feature modules
├── config/                   # Routing, env setup, localization
├── injection/                # Dependency graph and service wiring
└── main.dart                 # App bootstrap
```

> **When in doubt:** ask “Does this code belong to everyone or a specific feature?” Shared logic lives in `core/` or `shared/`; feature-specific behavior stays inside `features/`.

## 🎯 Core Layer (`core/`)

Everything in `core/` is framework-agnostic and available to *any* feature.

- **`constants/`** — URLs, feature flags, semantic spacing tokens.
- **`services/`** — API client wrappers, secure storage, notification hubs.
- **`utils/`** — Formatter extensions, validators, date helpers.
- **`errors/`** — Custom exceptions with friendly `DisplayMessage`s.
- **`network/`** — Connection observers, retry policies, network info cache.

> **Use it when…** the code has no UI dependencies and would be equally at home in both apps.

## 🎨 Shared Layer (`shared/`)

Our Cupertino-first design system lives here. Any widget you’d expect to re-use across multiple features belongs in `shared/`.

- **`widgets/`** — Buttons, forms, dialogs, glass panels, navigation shells.
- **`theme/`** — `theme.dart`, color palette, typography scales, motion tokens.
- **`assets/`** — Centralized asset lookups so imports stay tidy.

> **Use it when…** the UI must feel identical in both the customer and provider experience.

## 🏗️ Features Layer (`features/`)

Feature-based modules following Clean Architecture:

Every feature is a self-contained Clean Architecture module:

- **`data/`** — DTOs, remote/local data sources, repository implementations.
- **`domain/`** — Entities, repository contracts, use cases; pure Dart.
- **`presentation/`** — Screens, Riverpod/BLoC controllers, view widgets.

> **Use it when…** a change affects only one slice of functionality (e.g., bookings, search, schedule).

### Customer App Feature Set

- `authentication/` - User login, registration, password recovery
- `home/` - Dashboard and main navigation
- `search/` - Service and provider discovery
- `bookings/` - Booking management and history
- `profile/` - User profile management

### Provider App Feature Set

- `authentication/` - Provider authentication
- `home/` - Provider dashboard
- `services/` - Service management
- `schedule/` - Availability and schedule management
- `earnings/` - Financial tracking and payouts
- `profile/` - Provider profile management

## ⚙️ Config Layer (`config/`)

Bootstrapping and global app wiring.

- **`routes/`** — Declarative `GoRoute`/`RouterConfig` (or your chosen navigator).
- **`environment/`** — `dev`, `staging`, `prod` config surfaces.
- **`localization/`** — Translation delegates, locale resolution.

> **Use it when…** you touch navigation, configuration, or localization.

## 💉 Injection Layer (`injection/`)

Home of our `get_it`/`riverpod` wiring. Keep service registration centralized, and remember to expose feature-specific modules for easier testing.

## 🚀 Quick Start Checklist

1. **Spin up routing:** wire new screens via `config/routes/`.
2. **Match the design system:** extend `shared/theme/` or reuse existing widgets.
3. **Scope the feature:** scaffold `features/<name>/data|domain|presentation`.
4. **Register dependencies:** expose services in `injection/`.
5. **Add smoke tests:** leverage `test/` + `flutter_test` for feature happy paths.

## 📋 Contributor Playbooks

### Adding a Feature Module

1. Create `features/<feature_name>/` with `data`, `domain`, `presentation` subfolders.
2. Define entities + contracts in `domain/` before touching the UI.
3. Flesh out repositories/datasources in `data/` (mockable, testable).
4. Build screens/widgets in `presentation/`, leaning on shared components.
5. Register providers/services in `injection/` and expose routes.
6. Verify with `flutter analyze` and feature-level tests.

### Crafting Reusable Components

1. Place the widget inside `shared/widgets/<category>/`.
2. Mirror the SF Pro Apple aesthetic: frosted surfaces, subtle motion, tactile feedback.
3. Document props and include a usage example (e.g., story, README snippet).
4. Export via the relevant barrel file for easy imports.

### State Management Notes

- Riverpod is the default; prefer `StateNotifier`/`AsyncNotifier` for business logic.
- Keep side effects inside controllers, not widgets.
- Expose providers through `presentation/controllers/` and wire them via `injection/` or feature entrypoints.

## 🔧 Why This Structure Works

- ✅ **Scalable** – Feature modules stay autonomous.
- ✅ **Maintainable** – Clean separation of concerns keeps churn low.
- ✅ **Testable** – Pure Dart domain logic + mockable data layers.
- ✅ **Reusable** – The design system and utilities stay in sync across apps.
- ✅ **Team-Friendly** – Parallel feature development without merge chaos.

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

With this structure in place, both Homigo apps stay fast to develop, consistent to ship, and delightful to maintain.
