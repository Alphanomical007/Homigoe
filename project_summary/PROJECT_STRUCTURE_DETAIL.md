# Homigo Project Structure - Complete Detailed Documentation

> **Last Updated:** November 2025  
> **Repository:** github.com/Alphanomical007/Homigo  
> **Branch:** ui

This document provides a comprehensive, file-by-file inventory of the Homigo repository structure. Every meaningful source file, configuration, and documentation asset is catalogued with contextual notes. Generated artifacts (`build/`, `.dart_tool/`, `node_modules/`, `.next/`) are noted but not enumerated exhaustively.

## Architecture Overview

Homigo is a **monorepo** managing three primary applications:

1. **Customer App** (`apps/customer_app/`) - Flutter mobile app for end-users booking home services
2. **Provider App** (`apps/provider_app/`) - Flutter mobile app for service providers managing jobs
3. **Admin Panel** (`apps/homigoadmin/`) - Next.js 15 web dashboard for administrators

Supporting infrastructure:

- **Firebase Backend** (`firebase/`) - Firestore, Functions, Storage, Auth, Emulators
- **Cloud Functions** (`cloud_functions/`) - Legacy functions (retained for reference)
- **MCP Servers** (`.mcp/`) - Model Context Protocol integration tooling
- **Seed Data & Scripts** (`scripts/`, `firebase/seed-data/`) - Development utilities

## Root Directory

### Configuration & Documentation Files

| File | Purpose |
|------|---------|
| `.gitignore` | Version control exclusions (node_modules, build artifacts, secrets) |
| `analysis_options.yaml` | Global Dart/Flutter static analysis rules |
| `BUILD_SUMMARY.txt` | Build status log tracking successes and failures |
| `COMMON_MISTAKES_AND_FIXES.md` | Knowledge base for troubleshooting frequent issues |
| `firebase.json` | Firebase project config (hosting, emulators, functions) |
| `firestore.rules` | Legacy Firestore security rules (kept for reference) |
| `storage.rules` | Cloud Storage security rules |
| `LICENSE` | MIT license file |
| `PROJECT_DOCUMENTATION.md` | Main documentation landing page |
| `QUICK_START.md` | Quick onboarding guide for new developers |
| `README.md` | Repository introduction and overview |
| `READY_FOR_PR.txt` | Pull request checklist |
| `package-lock.json` | Root-level npm lock file |

### Launch Scripts

| Script | Description |
|--------|-------------|
| `setup-test-users.js` | Seeds Firebase Auth with test accounts |
| `start-admin.ps1` | Launches admin panel only (with emulators) |
| `start-all.bat` | **Master launcher** - Starts all services (emulators + 3 apps) |
| `start-all.ps1` | PowerShell version of start-all |
| `start-authenticated.ps1` | Starts stack with pre-auth for testing |
| `start-emulator-dev.ps1` | Starts Firebase emulators only |
| `test-api.js` | API smoke tests |
| `test-emulator.js` | Validates emulator startup |

### Directory Structure

```text
Homigo/
├── .mcp/                    # Model Context Protocol servers
├── apps/                    # Main application bundle
│   ├── customer_app/        # Flutter customer mobile app
│   ├── provider_app/        # Flutter provider mobile app
│   └── homigoadmin/         # Next.js admin web panel
├── cloud_functions/         # Legacy Cloud Functions (deprecated)
├── firebase/                # Active Firebase project
├── project_summary/         # Living documentation
├── public/                  # Static web assets
├── scripts/                 # Utility scripts
└── ss/                      # Screenshots
```

---

## `.mcp/` - Model Context Protocol Servers

Integration layer for AI-assisted development tooling.

### Core Files

| File | Purpose |
|------|---------|
| `.env`, `.env.example` | Environment variables for MCP servers |
| `.mcp-config.json`, `config.json`, `config-optimized.json` | Server configuration |
| `package.json`, `package-lock.json` | Node.js dependencies |
| `start-all-mcp.ps1`, `start-optimized.ps1` | Launch scripts |
| `test-mcp.js` | MCP integration tests |
| `health-monitor.js` | Server health checks |

### Documentation

| File | Content |
|------|---------|
| `README.md` | MCP setup overview |
| `QUICKSTART.md`, `QUICK_START.md`, `QUICK_REFERENCE.md` | Getting started guides |
| `MCP_SETUP_GUIDE.md` | Detailed setup instructions |
| `MCP_OPTIMIZATION_SUMMARY.md` | Performance tuning notes |
| `FIREBASE_EMULATOR_SETUP.md` | Firebase integration |
| `ADVANCED_SERVERS.md` | Advanced configurations |

### Server Modules

| File | Responsibility |
|------|---------------|
| `analytics-server.js` | Analytics data aggregation |
| `api-tester-server.js` | API testing automation |
| `error-monitor-server.js` | Error tracking and alerts |
| `firebase-server.js` | Firebase operations |
| `flutter-tools-server.js` | Flutter build/analysis tools |
| `flutter-ui-server.js` | UI component generation |
| `framework-optimizer-server.js` | Code optimization |
| `github-integration-server.js` | GitHub API integration |
| `razorpay-server.js` | Payment gateway testing |
| `ui-design-server.js` | Design system tooling |
| `workspace-server.js` | Workspace management |

---

## `apps/` - Application Bundle

### Overview

Three primary applications sharing Firebase backend:

1. **customer_app** - Consumer-facing Flutter mobile app
2. **provider_app** - Service provider Flutter mobile app  
3. **homigoadmin** - Administrator Next.js web dashboard

---

## `apps/customer_app/` - Flutter Customer Mobile App

### Root Configuration

| File/Dir | Purpose |
|----------|---------|
| `.dart_tool/`, `.flutter-plugins-dependencies`, `.metadata` | **Generated** - Flutter tooling cache |
| `.vscode/` | VS Code workspace settings (launch configs) |
| `.gitignore` | Version control exclusions |
| `analysis_options.yaml` | Dart linter configuration |
| `analyze.txt` | Latest static analysis output |
| `pubspec.yaml` | **Primary dependency manifest** |
| `pubspec.lock` | Locked dependency versions |
| `package.json`, `package-lock.json` | Node tooling for web builds |
| `README.md` | Developer documentation |

### Platform Directories

| Directory | Purpose |
|-----------|---------|
| `android/` | Android native project (Gradle, Kotlin/Java) |
| `ios/` | iOS native project (Xcode, Swift/Objective-C) |
| `web/` | Web platform assets and configuration |
| `macos/`, `linux/`, `windows/` | Desktop platform scaffolds |
| `build/` | **Generated** - Compiled output artifacts |

### Assets

| Directory | Contents |
|-----------|----------|
| `assets/` | Icons, images, fonts, mock JSON data |

### Documentation

| File | Topic |
|------|-------|
| `AI_IMAGE_GENERATION_GUIDE.md` | AI-powered image generation workflows |
| `NOTIFICATION_SYSTEM_GUIDE.md` | Push notification architecture |
| `VERIFICATION_REPORT.md` | QA verification checklist |
| `VISUAL_SUBCATEGORY_ARCHITECTURE.md` | Visual subcategory system design |
| `VISUAL_SUBCATEGORY_COMPLETE.md` | Implementation completeness report |
| `VISUAL_SUBCATEGORY_IMPLEMENTATION.md` | Technical implementation details |
| `VISUAL_SUBCATEGORY_MIGRATION_CHECKLIST.md` | Migration tasks |
| `VISUAL_SUBCATEGORY_SUMMARY.md` | Feature summary |
| `WIDGET_IMPLEMENTATION_GUIDE.md` | Reusable widget documentation |

---

### `lib/` - Source Code

#### Entry Points

| File | Usage |
|------|-------|
| `main.dart` | **Production entry** - Connects to live Firebase |
| `main_emulator.dart` | **Development entry** - Connects to local emulators |

#### `lib/config/` - Application Configuration

```text
config/
├── payment_config.dart          # Razorpay/payment gateway settings
└── routes/
    └── route_generator.dart     # Navigation route definitions
```

#### `lib/core/` - Cross-Cutting Concerns

```text
core/
├── config/
│   └── firebase_emulator_config.dart     # Emulator connection setup
├── constants/
│   ├── api_constants.dart                # API endpoints, keys
│   ├── app_colors.dart                   # Color palette
│   ├── app_constants.dart                # App-wide constants
│   ├── app_dimensions.dart               # Layout dimensions
│   ├── app_spacing.dart                  # Spacing/padding values
│   └── route_constants.dart              # Route path constants
├── services/
│   ├── app_initialization_service.dart   # App startup logic
│   └── push_notification_service.dart    # FCM notification handling
└── theme/
    └── app_theme.dart                    # Material theme definition
```

#### `lib/data/` - Data Layer

```text
data/
├── models/
│   ├── service_model.dart                # Service entity DTOs
│   └── wallet_model.dart                 # Wallet entity DTOs
└── services/
    └── wallet_service.dart               # Wallet business logic
```

#### `lib/demo/` - Demo/Testing Utilities

```text
demo/
├── location_demo_page.dart               # Location picker demo
└── rating_demo_page.dart                 # Rating widget demo
```

#### `lib/features/` - Feature Modules

> Each feature follows **Clean Architecture** layers:  
> `domain/` (entities, repos) → `data/` (implementations) → `presentation/` (UI)

##### **`features/activity/`**

```text
activity/
└── presentation/
    └── pages/
        └── activity_page.dart            # Recent activity timeline
```

##### **`features/address/`**

```text
address/
└── presentation/
    ├── pages/
    │   ├── address_list_screen.dart      # Saved addresses list
    │   └── add_edit_address_screen.dart  # Address form
    └── widgets/
        └── address_card.dart             # Address display card
```

##### **`features/auth/`**

```text
auth/
├── data/
│   ├── firebase_auth_repository.dart     # Firebase Auth impl
│   ├── firebase_auth_service.dart        # Auth service wrapper
│   └── mock_auth_repository.dart         # Test/demo auth
├── domain/
│   ├── app_user.dart                     # User entity (Freezed)
│   ├── app_user.freezed.dart             # Generated code
│   ├── app_user.g.dart                   # Generated JSON
│   └── auth_repository.dart              # Auth repository interface
└── presentation/
    ├── auth_controller.dart              # Riverpod controller
    ├── auth_controller.g.dart            # Generated providers
    ├── auth_providers.dart               # Riverpod providers
    ├── auth_providers.g.dart             # Generated code
    ├── pages/
    │   ├── forgot_password_page.dart     # Password reset flow
    │   ├── login_page.dart               # Login screen
    │   ├── login_page_backup.dart        # Legacy login (kept for reference)
    │   └── signup_page.dart              # Registration screen
    └── widgets/
        ├── auth_gate.dart                # Auth state routing
        └── auth_wrapper.dart             # Auth UI wrapper
```

##### **`features/booking/`**

```text
booking/
├── README.md                             # Booking flow documentation
├── application/
│   └── booking_flow_coordinator.dart     # Multi-step booking orchestration
├── models/
│   └── booking_data.dart                 # Booking data transfer object
└── presentation/
    ├── pages/
    │   └── booking_flow_page.dart        # Main booking stepper
    └── widgets/
        ├── address_step.dart             # Step 1: Address selection
        ├── schedule_step.dart            # Step 2: Date/time picker
        └── confirmation_step.dart        # Step 3: Review & confirm
```

##### **`features/bookings/`** (Booking Management)

```text
bookings/
├── data/
│   ├── booking_repository.dart           # Firestore booking queries
│   └── repositories/
│       └── booking_tracking_repository_impl.dart  # Real-time tracking impl
├── domain/
│   ├── models/
│   │   ├── booking_notification.dart     # Notification payloads
│   │   ├── booking_status_update.dart    # Status change events
│   │   └── booking_timeline.dart         # Timeline entries
│   └── repositories/
│       └── booking_tracking_repository.dart  # Tracking interface
├── models/
│   └── booking.dart                      # Booking entity
└── presentation/
    ├── pages/
    │   ├── bookings_page.dart            # All bookings list
    │   ├── booking_details_page.dart     # Single booking detail
    │   ├── booking_detail_screen.dart    # Alternative detail view
    │   ├── booking_tracking_page.dart    # Live tracking map
    │   └── my_bookings_page.dart         # User's bookings
    ├── providers/
    │   ├── bookings_provider.dart        # Riverpod state management
    │   └── booking_tracking_providers.dart  # Tracking state
    └── widgets/
        ├── booking_card.dart             # Booking list item
        ├── enhanced_booking_card.dart    # Rich booking card
        └── filter_tabs.dart              # Status filter tabs
```

##### **`features/cart/`**

```text
cart/
├── application/
│   └── cart_provider.dart                # Cart state management
├── domain/
│   └── models/
│       ├── cart.dart                     # Cart entity
│       └── cart_item.dart                # Cart item entity
└── presentation/
    ├── pages/
    │   ├── cart_page.dart                # Full cart page
    │   └── cart_screen.dart              # Alternative cart view
    └── widgets/
        ├── cart_bottom_sheet.dart        # Quick cart modal
        ├── floating_cart_button.dart     # FAB cart icon
        ├── persistent_cart_bar.dart      # Bottom cart bar
        └── quantity_controls.dart        # +/- quantity buttons
```

##### **`features/categories/`**

```text
categories/
├── data/
│   └── mock_category_repository.dart     # Demo category data
├── domain/
│   └── models/
│       ├── main_category.dart            # Top-level category
│       ├── service.dart                  # Service entity
│       ├── service_variant.dart          # Service variants/add-ons
│       └── sub_category.dart             # Subcategory entity
└── presentation/
    ├── pages/
    │   ├── services_listing_page.dart    # Service grid/list
    │   ├── service_overview_page.dart    # Service detail page
    │   ├── sub_categories_page.dart      # Subcategory browser
    │   ├── visual_subcategory_integration_examples.dart  # Examples
    │   └── visual_subcategory_page.dart  # Visual subcategory picker
    ├── providers/
    │   └── category_providers.dart       # Riverpod category state
    └── widgets/
        ├── breadcrumb_navigation.dart    # Category breadcrumbs
        ├── enhanced_category_card.dart   # Rich category card
        ├── service_card.dart             # Service display card
        └── sub_category_card.dart        # Subcategory card
```

##### **`features/chat/`**

```text
chat/
├── application/
│   └── job_chat_providers.dart           # Riverpod chat state
├── data/
│   ├── job_chat_repository.dart          # Chat data access
│   ├── datasources/
│   │   └── chat_firestore_datasource.dart  # Firestore chat queries
│   └── repositories/
│       └── chat_repository_impl.dart     # Repository implementation
├── domain/
│   ├── models/
│   │   ├── chat_thread.dart              # Conversation thread
│   │   └── message.dart                  # Message entity
│   └── repositories/
│       └── chat_repository.dart          # Chat repository interface
├── models/
│   ├── chat_conversation.dart            # Conversation DTO
│   └── chat_message.dart                 # Message DTO
├── presentation/
│   ├── pages/
│   │   ├── chat_detail_page.dart         # Single conversation view
│   │   ├── chat_list_page.dart           # All conversations list
│   │   ├── chat_room_page.dart           # Chat room interface
│   │   ├── chat_screen.dart              # Main chat screen
│   │   └── demo_chat_screen.dart         # Demo chat for testing
│   ├── providers/
│   │   └── chat_providers.dart           # Riverpod providers
│   └── widgets/
│       ├── chat_message_bubble.dart      # Message bubble
│       ├── message_bubble.dart           # Alternative bubble
│       ├── message_input.dart            # Text input widget
│       └── typing_indicator.dart         # "User is typing..." indicator
└── services/
    └── chat_service.dart                 # Chat business logic
```

##### **`features/checkout/`**

```text
checkout/
├── data/
│   ├── datasources/
│   │   └── razorpay_adapter.dart         # Razorpay payment integration
│   └── repositories/
│       └── payment_repository_impl.dart  # Payment repo implementation
├── domain/
│   ├── models/
│   │   ├── payment_request.dart          # Payment request payload
│   │   └── transaction.dart              # Transaction entity
│   └── repositories/
│       └── payment_repository.dart       # Payment repository interface
└── presentation/
    ├── models/
    │   └── checkout_models.dart          # Checkout DTOs
    ├── pages/
    │   ├── checkout_flow_page.dart       # Main checkout stepper
    │   ├── checkout_flow_page_enhanced.dart  # Enhanced checkout UI
    │   ├── checkout_page.dart            # Simple checkout page
    │   ├── payment_failure_page.dart     # Payment failed screen
    │   ├── payment_success_page.dart     # Payment success screen
    │   └── transaction_history_page.dart # Past transactions list
    ├── providers/
    │   ├── booking_payment_providers.dart  # Booking payment state
    │   └── payment_providers.dart        # General payment state
    ├── services/
    │   └── receipt_service.dart          # Receipt generation/PDF
    └── widgets/
        ├── address_selection_step.dart   # Checkout step 1
        ├── schedule_selection_step.dart  # Checkout step 2
        └── final_confirmation_step.dart  # Checkout step 3
```

##### **`features/demo/`**

```text
demo/
├── demo_home_page.dart                   # Demo landing page
├── empty_states_demo.dart                # Empty state examples
├── theme_showcase_page.dart              # Theme/color preview
└── widget_showcase_page.dart             # Widget gallery
```

##### **`features/empty_states/`**

```text
empty_states/
└── presentation/
    └── widgets/
        └── empty_state_widgets.dart      # No data placeholder widgets
```

##### **`features/help/`**

```text
help/
└── presentation/
    └── pages/
        └── help_center_screen.dart       # Help/FAQ page
```

##### **`features/home/`**

```text
home/
├── domain/
│   └── models/
│       ├── promotional_banner.dart       # Banner entity
│       └── service_category.dart         # Category entity
└── presentation/
    ├── pages/
    │   ├── home_page.dart                # **Main landing page**
    │   └── popular_services_page.dart    # Popular services view
    └── widgets/
        ├── enhanced_promo_banner.dart    # Rich promo banner
        ├── location_header.dart          # Location selector header
        ├── main_category_card.dart       # Category card
        ├── main_navigation.dart          # Bottom navigation bar
        ├── personalized_services_section.dart  # Personalized recommendations
        ├── popular_service_preview_card.dart  # Service preview card
        ├── promotional_banner_card.dart  # Banner card widget
        ├── service_filter_chips.dart     # Filter chips
        ├── service_grid.dart             # Service grid layout
        ├── service_list_item_card.dart   # Service list item
        └── trust_signals_card.dart       # Trust badges/ratings
```

##### **`features/location/`**

```text
location/
└── presentation/
    └── pages/
        ├── location_loading_screen.dart  # Location permission flow
        └── location_picker_page.dart     # Map-based location picker
```

##### **`features/more/`**

```text
more/
└── presentation/
    └── pages/
        └── more_page.dart                # "More" menu page
```

##### **`features/notifications/`**

```text
notifications/
├── data/
│   └── repositories/
│       └── notification_repository.dart  # Notification data access
├── domain/
│   └── models/
│       └── notification_model.dart       # Notification entity
└── presentation/
    ├── pages/
    │   └── notification_center_page.dart # Notification inbox
    ├── providers/
    │   └── notification_providers.dart   # Riverpod notification state
    └── widgets/
        ├── notification_badge_button.dart  # Icon with badge count
        └── notification_card.dart        # Notification list item
```

##### **`features/profile/`**

```text
profile/
├── data/
│   └── user_profile_repository.dart      # Profile data access
├── domain/
│   └── models/
│       ├── customer_profile.dart         # Customer profile entity
│       └── saved_address.dart            # Address entity
└── presentation/
    ├── controllers/
    │   └── profile_controller.dart       # Profile state controller
    └── pages/
        ├── edit_profile_screen.dart      # Edit profile form
        ├── manage_addresses_screen.dart  # Saved addresses management
        ├── payment_options_screen.dart   # Payment methods
        └── profile_page.dart             # Main profile page
```

##### **`features/referral/`**

```text
referral/
└── presentation/
    └── pages/
        └── referral_screen.dart          # Referral program page
```

##### **`features/reviews/`**

```text
reviews/
├── models/
│   └── review.dart                       # Review entity
├── presentation/
│   └── widgets/
│       ├── rating_review_bottom_sheet.dart  # Review submission sheet
│       └── star_rating.dart              # Star rating widget
└── services/
    └── review_service.dart               # Review business logic
```

##### **`features/search/`**

```text
search/
├── application/
│   ├── search_interaction_tracker.dart   # Search analytics
│   └── service_search_controller.dart    # Search state controller
└── presentation/
    ├── pages/
    │   ├── search_page.dart              # Main search page
    │   └── search_screen.dart            # Alternative search UI
    └── widgets/
        ├── advanced_search_filters.dart  # Filter panel
        └── recent_search_chips.dart      # Recent searches
```

##### **`features/services/`**

```text
services/
├── data/
│   ├── services_repository.dart          # Service data access
│   └── service_search_query.dart         # Search query builder
├── domain/
│   └── models/
│       └── sub_service.dart              # Sub-service entity
└── presentation/
    ├── pages/
    │   ├── service_detail_page.dart      # Service detail page
    │   └── service_detail_page_v3.dart   # Enhanced service detail
    ├── providers/
    │   └── services_provider.dart        # Riverpod service state
    └── widgets/
        └── enhanced_service_card.dart    # Rich service card
```

##### **`features/shell/`**

```text
shell/
└── presentation/
    └── pages/
        └── app_shell.dart                # **Main app shell** (bottom nav)
```

##### **`features/wallet/`**

```text
wallet/
├── providers/
│   └── wallet_provider.dart              # Wallet state management
├── screens/
│   ├── enhanced_wallet_screen.dart       # Rich wallet UI
│   └── wallet_screen.dart                # Basic wallet UI
└── widgets/
    ├── add_money_sheet.dart              # Top-up modal
    ├── transaction_list_item.dart        # Transaction row
    └── wallet_balance_card.dart          # Balance display card
```

#### `lib/injection/` - Dependency Injection

```text
injection/
└── injection_container.dart              # GetIt/Provider DI setup
```

#### `lib/shared/` - Shared Resources

```text
shared/
├── providers/
│   └── location_provider.dart            # Global location state
├── theme/
│   ├── app_text_styles.dart              # Typography definitions
│   ├── homigo_scroll_behavior.dart       # Custom scroll physics
│   ├── homigo_shadows.dart               # Shadow/elevation styles
│   └── theme.dart                        # Main theme configuration
├── utils/
│   └── geohash_util.dart                 # Geohashing utilities
└── widgets/
    ├── animated_service_card.dart        # Animated card widget
    ├── custom_text_field.dart            # Custom input field
    ├── demo_banner.dart                  # Demo mode indicator
    ├── enhanced_booking_card.dart        # Enhanced booking card
    ├── enhanced_customer_navigation.dart # Enhanced nav bar
    ├── enhanced_ui_components.dart       # UI component library
    ├── floating_search_button.dart       # FAB search button
    ├── interactive_home_shell.dart       # Interactive home shell
    ├── modern_ui_components.dart         # Modern UI widgets
    ├── modern_ui_enhancements.dart       # UI enhancements
    ├── primary_button.dart               # Primary button widget
    ├── README.md                         # Widget documentation
    ├── widgets.dart                      # Widget barrel export
    └── buttons/
        ├── primary_button.dart           # Primary button
        └── secondary_button.dart         # Secondary button
```

### `test/` - Test Suite

```text
test/
└── (Feature-organized test files mirroring lib/ structure)
```

---

## `apps/provider_app/` - Flutter Provider Mobile App

**Purpose**: Service provider mobile application for accepting jobs, managing schedules, and tracking earnings.

### Root Structure

Similar to `customer_app` but provider-focused:
- Platform directories: `android/`, `ios/`, `web/`, etc.
- `pubspec.yaml` - Provider app dependencies
- `analysis_options.yaml` - Dart linter config
- Entry points: `lib/main.dart`, `lib/main_emulator.dart`

### `lib/` - Provider App Source

#### `lib/config/`

```text
config/
└── routes/
    └── route_generator.dart              # Provider app routing
```

#### `lib/core/`

```text
core/
├── config/
│   └── firebase_emulator_config.dart     # Emulator settings
├── constants/
│   ├── api_constants.dart
│   ├── app_colors.dart
│   ├── app_constants.dart
│   ├── app_dimensions.dart
│   └── route_constants.dart
├── services/
│   ├── app_initialization_service.dart
│   └── push_notification_service.dart
└── theme/
    └── app_theme.dart
```

#### `lib/features/` - Provider Feature Modules

##### **`features/analytics/`**

```text
analytics/
└── presentation/
    └── pages/
        └── analytics_page.dart           # Provider earnings/job analytics
```

##### **`features/authentication/`**

```text
authentication/
├── data/
│   ├── firebase_auth_repository.dart
│   ├── firebase_auth_service.dart
│   └── mock_auth_repository.dart
├── domain/
│   ├── app_user.dart
│   ├── app_user.freezed.dart
│   ├── app_user.g.dart
│   └── auth_repository.dart
└── presentation/
    ├── auth_controller.dart
    ├── auth_controller.g.dart
    ├── pages/
    │   ├── forgot_password_page.dart
    │   ├── login_page.dart
    │   └── signup_page.dart
    └── widgets/
        ├── auth_gate.dart
        └── auth_wrapper.dart
```

##### **`features/dashboard/`**

```text
dashboard/
└── presentation/
    ├── pages/
    │   └── provider_dashboard_page.dart  # Main provider dashboard
    └── widgets/
        ├── active_jobs_widget.dart       # Current jobs panel
        ├── earnings_summary_widget.dart  # Earnings overview
        └── job_requests_widget.dart      # New job requests
```

##### **`features/earnings/`**

```text
earnings/
├── data/
│   └── earnings_repository.dart          # Earnings data access
├── domain/
│   └── models/
│       ├── earnings_period.dart          # Daily/weekly/monthly earnings
│       └── payout.dart                   # Payout entity
└── presentation/
    ├── pages/
    │   ├── earnings_page.dart            # Earnings dashboard
    │   └── payout_history_page.dart      # Payout records
    ├── providers/
    │   └── earnings_providers.dart       # Earnings state
    └── widgets/
        ├── earnings_chart.dart           # Earnings graph
        └── payout_card.dart              # Payout display card
```

##### **`features/home/`**

```text
home/
└── presentation/
    ├── pages/
    │   └── home_page.dart                # Provider home page
    └── widgets/
        └── main_navigation.dart          # Bottom navigation
```

##### **`features/jobs/`**

```text
jobs/
├── data/
│   ├── job_repository.dart               # Job data access
│   └── repositories/
│       └── job_tracking_repository_impl.dart
├── domain/
│   ├── models/
│   │   ├── job.dart                      # Job entity
│   │   ├── job_notification.dart
│   │   └── job_status_update.dart
│   └── repositories/
│       └── job_tracking_repository.dart
└── presentation/
    ├── pages/
    │   ├── active_jobs_page.dart         # In-progress jobs
    │   ├── job_details_page.dart         # Job detail view
    │   ├── job_requests_page.dart        # New job requests
    │   ├── job_tracking_page.dart        # Live job tracking
    │   └── past_jobs_page.dart           # Completed jobs
    ├── providers/
    │   ├── jobs_provider.dart            # Job state management
    │   └── job_tracking_providers.dart
    └── widgets/
        ├── job_card.dart                 # Job list item
        ├── job_action_buttons.dart       # Accept/Decline buttons
        └── job_status_badge.dart         # Status indicator
```

##### **`features/onboarding_v2/`**

```text
onboarding_v2/
├── data/
│   └── onboarding_repository.dart        # Onboarding data
├── domain/
│   └── models/
│       ├── provider_documents.dart       # Document verification
│       └── provider_profile.dart         # Profile data
└── presentation/
    ├── pages/
    │   ├── onboarding_flow_page.dart     # Multi-step onboarding
    │   ├── personal_info_step.dart       # Step 1: Personal details
    │   ├── documents_step.dart           # Step 2: Upload documents
    │   ├── services_step.dart            # Step 3: Service selection
    │   └── verification_pending_page.dart # Waiting for approval
    ├── providers/
    │   └── onboarding_providers.dart     # Onboarding state
    └── widgets/
        ├── document_upload_widget.dart   # Document uploader
        └── service_selection_widget.dart # Service picker
```

##### **`features/profile/`**

```text
profile/
├── data/
│   └── provider_profile_repository.dart
├── domain/
│   └── models/
│       ├── provider_profile.dart
│       └── service_area.dart
└── presentation/
    ├── controllers/
    │   └── profile_controller.dart
    └── pages/
        ├── edit_profile_page.dart
        ├── profile_page.dart
        └── service_areas_page.dart
```

##### **`features/schedule/`**

```text
schedule/
├── data/
│   └── schedule_repository.dart
├── domain/
│   └── models/
│       ├── availability_slot.dart
│       └── schedule_preference.dart
└── presentation/
    ├── pages/
    │   ├── schedule_page.dart            # Calendar/availability view
    │   └── set_availability_page.dart    # Availability editor
    ├── providers/
    │   └── schedule_providers.dart
    └── widgets/
        ├── availability_calendar.dart    # Calendar widget
        └── time_slot_picker.dart         # Time slot selector
```

##### **`features/services/`**

```text
services/
├── data/
│   └── provider_services_repository.dart
├── domain/
│   └── models/
│       ├── service_offering.dart         # Provider's offered services
│       └── service_pricing.dart          # Custom pricing
└── presentation/
    ├── pages/
    │   ├── my_services_page.dart         # Services management
    │   └── edit_service_pricing_page.dart # Pricing editor
    ├── providers/
    │   └── services_providers.dart
    └── widgets/
        ├── service_offering_card.dart
        └── pricing_form.dart
```

##### **`features/settings/`**

```text
settings/
└── presentation/
    └── pages/
        ├── settings_page.dart            # App settings
        ├── notification_settings_page.dart
        └── account_settings_page.dart
```

##### **`features/shell/`**

```text
shell/
└── presentation/
    └── pages/
        └── provider_app_shell.dart       # Main provider app shell
```

#### `lib/injection/`

```text
injection/
└── injection_container.dart              # DI configuration
```

#### `lib/shared/`

```text
shared/
├── providers/
│   └── location_provider.dart
├── theme/
│   ├── app_text_styles.dart
│   └── theme.dart
├── utils/
│   └── date_utils.dart
└── widgets/
    ├── custom_text_field.dart
    ├── primary_button.dart
    ├── demo_banner.dart
    └── README.md
```

---

## `apps/homigoadmin/` - Next.js Admin Web Application

**Purpose**: Web-based admin panel for managing bookings, users, services, and business analytics.

**Stack**: Next.js 15, React 18, Material-UI v6, Firebase Admin SDK, Vitest 4.0.6

### Root Configuration

| File | Purpose |
|------|---------|
| `package.json` | Dependencies (`next@15.1.3`, `@mui/material@6.1.10`, `vitest@4.0.6`) |
| `package-lock.json` | Locked dependency versions |
| `next.config.ts` | Next.js configuration |
| `tsconfig.json` | TypeScript compiler options |
| `.eslintrc.json` | ESLint rules |
| `vitest.config.ts` | Vitest test runner config |
| `.env.local` | Environment variables (Firebase config) |

### `public/` - Static Assets

```text
public/
├── favicon.ico
└── (other static assets)
```

### `src/` - Application Source

#### `src/app/` - App Router Pages & API Routes

##### **Authentication Pages**

```text
app/login/
├── page.tsx                              # Login page
├── layout.tsx                            # Login layout
└── __tests__/
    └── login-page.test.tsx               # Login tests
```

##### **Dashboard Pages**

```text
app/dashboard/
├── page.tsx                              # Main dashboard
└── layout.tsx                            # Dashboard layout
```

##### **Booking Management**

```text
app/bookings/
├── page.tsx                              # Bookings list
├── [id]/
│   └── page.tsx                          # Booking detail
└── layout.tsx
```

##### **User Management**

```text
app/users/
├── page.tsx                              # Users list
├── customers/
│   └── page.tsx                          # Customer users
├── providers/
│   └── page.tsx                          # Provider users
└── [id]/
    └── page.tsx                          # User detail
```

##### **Service Management**

```text
app/services/
├── page.tsx                              # Services list
├── categories/
│   └── page.tsx                          # Category management
├── subcategories/
│   └── page.tsx                          # Subcategory management
└── [id]/
    ├── page.tsx                          # Service detail
    └── edit/
        └── page.tsx                      # Edit service
```

##### **Order Management**

```text
app/orders/
├── page.tsx                              # Orders list
└── [id]/
    └── page.tsx                          # Order detail
```

##### **Analytics**

```text
app/analytics/
├── page.tsx                              # Analytics dashboard
├── revenue/
│   └── page.tsx                          # Revenue reports
└── services/
    └── page.tsx                          # Service performance
```

##### **Settings**

```text
app/settings/
├── page.tsx                              # General settings
├── profile/
│   └── page.tsx                          # Admin profile
└── system/
    └── page.tsx                          # System config
```

##### **API Routes**

```text
app/api/
├── auth/
│   ├── login/route.ts                    # POST /api/auth/login
│   └── logout/route.ts                   # POST /api/auth/logout
├── bookings/
│   ├── route.ts                          # GET/POST /api/bookings
│   └── [id]/route.ts                     # GET/PATCH/DELETE /api/bookings/:id
├── users/
│   ├── route.ts                          # GET/POST /api/users
│   └── [id]/route.ts                     # GET/PATCH/DELETE /api/users/:id
├── services/
│   ├── route.ts                          # GET/POST /api/services
│   ├── categories/route.ts               # GET/POST /api/services/categories
│   └── [id]/route.ts                     # GET/PATCH/DELETE /api/services/:id
├── orders/
│   ├── route.ts                          # GET /api/orders
│   ├── stats/route.ts                    # GET /api/orders/stats
│   └── [id]/route.ts                     # GET/PATCH /api/orders/:id
├── analytics/
│   ├── dashboard/route.ts                # GET /api/analytics/dashboard
│   ├── revenue/route.ts                  # GET /api/analytics/revenue
│   └── services/route.ts                 # GET /api/analytics/services
├── notifications/
│   ├── route.ts                          # GET/POST /api/notifications
│   └── send/route.ts                     # POST /api/notifications/send
└── proxy/
    └── [...path]/route.ts                # Proxy to cloud functions
```

##### **Root Files**

```text
app/
├── layout.tsx                            # Root layout (MUI theme provider)
├── page.tsx                              # Landing/redirect page
├── error.tsx                             # Error boundary
├── loading.tsx                           # Loading fallback
└── not-found.tsx                         # 404 page
```

#### `src/components/` - Reusable UI Components

```text
components/
├── auth/
│   ├── AuthGuard.tsx                     # Protected route wrapper
│   ├── LoginForm.tsx                     # Login form component
│   └── ProtectedRoute.tsx                # Route protection HOC
├── bookings/
│   ├── BookingCard.tsx                   # Booking display card
│   ├── BookingFilters.tsx                # Filter panel
│   ├── BookingList.tsx                   # Booking list component
│   ├── BookingStatusBadge.tsx            # Status indicator
│   └── BookingTimeline.tsx               # Timeline widget
├── charts/
│   ├── LineChart.tsx                     # Line chart component
│   ├── BarChart.tsx                      # Bar chart component
│   ├── PieChart.tsx                      # Pie chart component
│   └── RevenueChart.tsx                  # Revenue trend chart
├── common/
│   ├── AppBar.tsx                        # Top app bar
│   ├── Breadcrumbs.tsx                   # Breadcrumb navigation
│   ├── ConfirmDialog.tsx                 # Confirmation modal
│   ├── DataTable.tsx                     # Generic data table
│   ├── ErrorBoundary.tsx                 # Error boundary component
│   ├── LoadingSpinner.tsx                # Loading indicator
│   ├── Pagination.tsx                    # Pagination controls
│   ├── SearchBar.tsx                     # Search input
│   └── Sidebar.tsx                       # Navigation sidebar
├── dashboard/
│   ├── DashboardCard.tsx                 # Metric card
│   ├── QuickStats.tsx                    # Stats overview
│   └── RecentActivity.tsx                # Activity feed
├── forms/
│   ├── FormField.tsx                     # Generic form field
│   ├── SelectField.tsx                   # Dropdown select
│   ├── DatePicker.tsx                    # Date input
│   └── ImageUpload.tsx                   # Image uploader
├── layout/
│   ├── DashboardLayout.tsx               # Main dashboard layout
│   ├── Header.tsx                        # Page header
│   └── Footer.tsx                        # Page footer
├── notifications/
│   ├── NotificationBadge.tsx             # Notification icon with badge
│   ├── NotificationList.tsx              # Notification dropdown
│   └── NotificationItem.tsx              # Single notification
├── services/
│   ├── ServiceCard.tsx                   # Service display card
│   ├── ServiceForm.tsx                   # Service create/edit form
│   ├── CategorySelector.tsx              # Category picker
│   └── PricingEditor.tsx                 # Pricing input
└── users/
    ├── UserCard.tsx                      # User display card
    ├── UserFilters.tsx                   # User filter panel
    ├── UserStatusBadge.tsx               # User status indicator
    └── UserRoleSelector.tsx              # Role dropdown
```

#### `src/contexts/` - React Context Providers

```text
contexts/
├── AuthContext.tsx                       # Authentication state
├── NotificationContext.tsx               # Notification/snackbar state
└── ThemeContext.tsx                      # Theme mode (light/dark)
```

#### `src/lib/` - Utility Libraries

```text
lib/
├── firebase/
│   ├── admin.ts                          # Firebase Admin SDK init
│   ├── auth.ts                           # Auth utilities
│   ├── firestore.ts                      # Firestore utilities
│   └── storage.ts                        # Storage utilities
├── utils/
│   ├── date.ts                           # Date formatting
│   ├── currency.ts                       # Currency formatting
│   ├── validation.ts                     # Form validation
│   └── helpers.ts                        # General helpers
├── constants.ts                          # App constants
└── types.ts                              # TypeScript type definitions
```

#### `src/services/` - API Service Layers

```text
services/
├── authService.ts                        # Authentication API calls
├── bookingService.ts                     # Booking API calls
├── userService.ts                        # User API calls
├── serviceService.ts                     # Service management API
├── orderService.ts                       # Order API calls
├── analyticsService.ts                   # Analytics API calls
└── notificationService.ts                # Notification API calls
```

#### `src/theme/` - MUI Theme Configuration

```text
theme/
├── theme.ts                              # Main theme definition
├── palette.ts                            # Color palette
├── typography.ts                         # Typography config
└── components.ts                         # Component overrides
```

#### `src/__tests__/` - Test Files

```text
__tests__/
└── (Test files mirroring src/ structure)
```

---

## `firebase/` - Firebase Emulators & Utilities

**Purpose**: Local Firebase emulator setup, seed data, and operational scripts for development.

### Firebase Configuration

| File | Purpose |
|------|---------|
| `firebase.json` | Firebase project config (emulator ports, rules) |
| `package.json` | Node.js scripts and dependencies |
| `README.md` | Firebase setup documentation |
| `OPERATIONS_GUIDE.md` | Operational procedures guide |
| `SYSTEM_SUMMARY.md` | System architecture summary |

### Emulator Launch Scripts

| Script | Platform | Purpose |
|--------|----------|---------|
| `start-emulator.bat` | Windows CMD | Start Firebase emulators |
| `start-emulator.ps1` | PowerShell | Start Firebase emulators |
| `setup.bat` | Windows CMD | Install dependencies |
| `setup.sh` | Unix/Linux | Install dependencies |
| `setup-admin.bat` | Windows CMD | Set admin custom claims |
| `setup-admin.ps1` | PowerShell | Set admin custom claims |
| `restart-system.ps1` | PowerShell | Full system restart |

### Operational Scripts

#### Data Management

| Script | Purpose |
|--------|---------|
| `import-seed-data.js` | Import initial seed data into emulators |
| `migrate-data.js` | Migrate data between collections |
| `migrate-and-consolidate.js` | Consolidate duplicate records |
| `migrate-consolidate-fix.js` | Fix migration issues |
| `reset-and-import.js` | Reset emulators and re-import data |
| `cleanup-collections.js` | Remove test/demo data |
| `verify-data.js` | Validate data integrity |
| `verify-firestore-data.js` | Verify Firestore collections |
| `verify-migration.js` | Verify migration success |

#### User & Auth Management

| Script | Purpose |
|--------|---------|
| `create-auth-users.js` | Create test authentication users |
| `setup-admin.bat` / `.ps1` | Set admin custom claims |
| `set-admin-claims.js` | Apply admin role to user |
| `verify-auth-setup.js` | Verify auth users exist |

#### Data Generation & Testing

| Script | Purpose |
|--------|---------|
| `generate-bookings.js` | Generate sample booking records |
| `generate-disputes.js` | Generate sample dispute records |
| `test-services-api.js` | Test services API endpoints |
| `test-dashboard-integration.js` | Test dashboard integration |

#### Analytics & Monitoring

| Script | Purpose |
|--------|---------|
| `calculate-service-stats.js` | Calculate service statistics |
| `init-dashboard-stats.js` | Initialize dashboard stats cache |
| `verify-dashboard-cache.js` | Verify stats cache integrity |
| `check-config.js` | Validate Firebase config |
| `check-orders.js` | Check order collection state |
| `check-status.js` | System health check |
| `check_emulator_counts.js` | Count emulator records |

#### Inspection & Debugging

| Script | Purpose |
|--------|---------|
| `inspect_sample_docs.js` | Inspect sample documents |
| `print_sample_docs.js` | Print document samples |
| `verify-collections.js` | Verify collection structure |
| `sample_output.txt` | Sample script output (log) |

#### Storage Management

| Script | Purpose |
|--------|---------|
| `upload-storage-samples.js` | Upload sample files to Firebase Storage |

### `firestore/` - Firestore Schema & Data

```text
firestore/
├── seed/
│   ├── bookings.json                     # Sample bookings
│   ├── customers.json                    # Sample customers
│   ├── providers.json                    # Sample providers
│   ├── services.json                     # Service catalog
│   ├── categories.json                   # Service categories
│   ├── orders.json                       # Sample orders
│   └── disputes.json                     # Sample disputes
└── rules/
    └── firestore.rules                   # Security rules (also in root)
```

### `seed-data/` - Structured Seed Data

```text
seed-data/
├── categories.json                       # Main categories
├── subcategories.json                    # Subcategories
├── services.json                         # Service offerings
├── users.json                            # Test users
├── bookings.json                         # Sample bookings
└── README.md                             # Seed data documentation
```

### `functions/` - Cloud Functions (if separate from cloud_functions)

```text
functions/
├── index.js                              # Function exports
├── package.json                          # Function dependencies
└── (other function files)
```

### `storage/` - Local Storage Emulator Data

```text
storage/
└── (Sample uploaded files for emulator)
```

### `public/` - Firebase Hosting Files

```text
public/
└── index.html                            # Hosting landing page
```

### `saved/` - Backup & Archive Data

```text
saved/
└── (Backup JSON exports, legacy data)
```

### `docs/` - Firebase Documentation

```text
docs/
└── (Additional Firebase-specific documentation)
```

---

## `cloud_functions/` - Firebase Cloud Functions (TypeScript)

**Purpose**: Backend serverless functions for Firestore triggers, scheduled tasks, and HTTP endpoints.

### Configuration

| File | Purpose |
|------|---------|
| `package.json` | Dependencies (`firebase-functions`, `firebase-admin`, etc.) |
| `tsconfig.json` | TypeScript compiler configuration |
| `README.md` | Cloud Functions documentation |

### `src/` - Function Source Code

#### `src/index.ts` - Main Exports

```text
index.ts                                  # Exports all cloud functions
```

#### `src/adminProxy.ts` - Admin API Proxy

```text
adminProxy.ts                             # Admin panel API proxy endpoint
```

#### `src/analytics/` - Analytics Functions

```text
analytics/
├── calculateDashboardStats.ts            # Scheduled dashboard stats calculation
├── trackBookingMetrics.ts                # Firestore trigger for booking events
└── updateServiceStats.ts                 # Service performance tracking
```

#### `src/api/` - HTTP API Endpoints

```text
api/
├── bookings.ts                           # GET/POST /api/bookings
├── services.ts                           # GET/POST /api/services
├── users.ts                              # GET/POST /api/users
├── orders.ts                             # GET/POST /api/orders
├── notifications.ts                      # POST /api/notifications/send
└── admin.ts                              # Admin-only endpoints
```

#### `src/documents/` - Document Generation

```text
documents/
├── generateInvoice.ts                    # Invoice PDF generation
├── generateReceipt.ts                    # Receipt PDF generation
└── generateReport.ts                     # Analytics report generation
```

#### `src/notifications/` - Notification Functions

```text
notifications/
├── sendBookingNotification.ts            # Booking status change notifications
├── sendPaymentNotification.ts            # Payment confirmation notifications
├── sendReminderNotification.ts           # Scheduled reminder notifications
└── fcmService.ts                         # FCM utility functions
```

#### `src/stripe/` - Payment Processing

```text
stripe/
├── createPaymentIntent.ts                # Create Stripe payment intent
├── handleWebhook.ts                      # Stripe webhook handler
├── refundPayment.ts                      # Process refund
└── stripeService.ts                      # Stripe utility functions
```

#### `src/triggers/` - Firestore Triggers

```text
triggers/
├── onBookingCreated.ts                   # Trigger: new booking
├── onBookingUpdated.ts                   # Trigger: booking status change
├── onUserCreated.ts                      # Trigger: new user registration
├── onOrderCreated.ts                     # Trigger: new order
├── onReviewCreated.ts                    # Trigger: new review
└── onDisputeCreated.ts                   # Trigger: new dispute
```

### `lib/` - Compiled JavaScript Output

```text
lib/
└── (Transpiled .js files from src/ - generated by tsc)
```

---

## Root-Level Directories

### `scripts/` - Utility Scripts

```text
scripts/
├── import_services.dart                  # Dart script to import services from CSV
├── remove-demo-data.js                   # Remove demo data from Firestore
└── Services.csv                          # Service catalog CSV
```

### `ss/` - Screenshots / Assets

```text
ss/
└── (App screenshots, marketing assets)
```

### `public/` - Static Web Assets

```text
public/
└── index.html                            # Static landing page (hosting)
```

### `project_summary/` - Project Documentation

```text
project_summary/
├── PROJECT_STRUCTURE_DETAIL.md           # **This file** - comprehensive structure
├── REMAINING_WORK_PLAN.md                # Project roadmap
└── TECHNICAL_CHANGES.md                  # Technical change log
```

---

## Root-Level Configuration Files

### Version Control & Git

| File | Purpose |
|------|---------|
| `.gitignore` | Files excluded from version control |
| `.gitattributes` | Git attributes (line endings, diff settings) |

### Dart & Flutter

| File | Purpose |
|------|---------|
| `analysis_options.yaml` | Root-level Dart linter config |

### Firebase

| File | Purpose |
|------|---------|
| `firebase.json` | Firebase project configuration |
| `firestore.rules` | Firestore security rules |
| `storage.rules` | Cloud Storage security rules |

### Node.js & Build Tools

| File | Purpose |
|------|---------|
| `package.json` | Root workspace scripts (if present) |
| `package-lock.json` | Root lockfile (if present) |

### Launch Scripts (Root)

| Script | Platform | Purpose |
|--------|----------|---------|
| `start-all.bat` | Windows CMD | Launch all services |
| `start-all.ps1` | PowerShell | Launch all services |
| `start-emulator-dev.ps1` | PowerShell | Start emulators for development |
| `start-admin.ps1` | PowerShell | Start admin panel |
| `start-authenticated.ps1` | PowerShell | Start with auth enabled |

### Test & Setup Scripts (Root)

| Script | Purpose |
|--------|---------|
| `test-api.js` | Test API endpoints |
| `test-emulator.js` | Test emulator setup |
| `setup-test-users.js` | Create test users |

### Documentation (Root)

| File | Purpose |
|------|---------|
| `README.md` | **Main project README** |
| `LICENSE` | Project license (MIT, Apache, etc.) |
| `PROJECT_DOCUMENTATION.md` | Comprehensive project documentation |
| `QUICK_START.md` | Quick start guide for developers |
| `COMMON_MISTAKES_AND_FIXES.md` | Troubleshooting guide |
| `BUILD_SUMMARY.txt` | Build process summary |
| `READY_FOR_PR.txt` | PR readiness checklist |
| `fix_provider_app.py` | Python script for provider app fixes |

---

## `.mcp/` - Model Context Protocol Servers

**Purpose**: MCP server integrations for development tools and AI assistance.

### Configuration

```text
.mcp/
└── settings.json                         # MCP server registry
```

### Registered Servers

| Server Module | Purpose |
|---------------|---------|
| `@modelcontextprotocol/server-memory` | Persistent memory store for context |
| `@modelcontextprotocol/server-filesystem` | File system access for agents |
| `@modelcontextprotocol/server-github` | GitHub API integration |
| `@modelcontextprotocol/server-sequential-thinking` | Sequential reasoning capabilities |
| `@modelcontextprotocol/server-fetch` | Web content fetching |
| `@modelcontextprotocol/server-brave-search` | Web search integration |

---

## Summary of Key Directories

| Directory | Type | Purpose |
|-----------|------|---------|
| `apps/customer_app/` | Flutter | Customer mobile application |
| `apps/provider_app/` | Flutter | Provider mobile application |
| `apps/homigoadmin/` | Next.js | Admin web application |
| `firebase/` | Node.js | Firebase emulators, seed data, operational scripts |
| `cloud_functions/` | TypeScript | Firebase Cloud Functions (serverless backend) |
| `scripts/` | Mixed | Utility scripts for data management |
| `project_summary/` | Markdown | Project documentation |
| `.mcp/` | JSON | MCP server configurations |

---

## Technology Stack Summary

### Frontend

- **Customer App**: Flutter 3.x, Dart 3.x, Riverpod, Freezed
- **Provider App**: Flutter 3.x, Dart 3.x, Riverpod, Freezed
- **Admin Panel**: Next.js 15, React 18, TypeScript, Material-UI v6

### Backend

- **Firebase Services**: Auth, Firestore, Cloud Functions, Storage, Hosting
- **Cloud Functions**: Node.js, TypeScript, Firebase Admin SDK
- **Payment**: Stripe, Razorpay (configured in `payment_config.dart`)

### Testing

- **Flutter**: `flutter test` (unit/widget tests)
- **Next.js**: Vitest 4.0.6, React Testing Library

### Development Tools

- **Firebase Emulators**: Auth, Firestore, Functions, Storage
- **Linting**: Dart analysis_options.yaml, ESLint
- **Version Control**: Git, GitHub

---

## File Count Estimates

- **Customer App**: ~600 Dart files (lib/ + test/)
- **Provider App**: ~200 Dart files (lib/ + test/)
- **Admin Panel**: ~150 TypeScript/TSX files (src/ + __tests__/)
- **Cloud Functions**: ~30 TypeScript files (src/)
- **Firebase Scripts**: ~50 JavaScript files
- **Configuration**: ~30 config files (JSON, YAML, rules)

**Total Project Files**: ~1,000+ source files

---

## Architecture Highlights

### Flutter Apps (Customer & Provider)

- **Pattern**: Clean Architecture (domain/data/presentation)
- **State Management**: Riverpod
- **Serialization**: Freezed, json_serializable
- **Routing**: GoRouter / Custom route generator
- **Dependency Injection**: GetIt

### Admin Panel

- **Pattern**: Next.js App Router with API routes
- **State Management**: React Context API
- **UI Framework**: Material-UI (MUI) v6
- **Authentication**: Firebase Admin SDK (server-side)
- **API**: RESTful API routes under `/api`

### Cloud Functions

- **Triggers**: Firestore onCreate/onUpdate/onDelete
- **Scheduled**: Cloud Scheduler cron jobs
- **HTTP**: Express-style callable functions
- **Notifications**: Firebase Cloud Messaging (FCM)
- **Payments**: Stripe webhooks

---

## Development Workflows

### Starting the System

1. **Firebase Emulators**: `cd firebase && npm run start` or `start-emulator.ps1`
2. **Customer App**: `cd apps/customer_app && flutter run -t lib/main_emulator.dart`
3. **Provider App**: `cd apps/provider_app && flutter run -t lib/main_emulator.dart`
4. **Admin Panel**: `cd apps/homigoadmin && npm run dev`

### Running Tests

- **Flutter**: `flutter test`
- **Admin Panel**: `npm run test` (Vitest)

### Deploying

- **Firebase**: `firebase deploy` (functions, rules, hosting)
- **Flutter Apps**: Build APK/IPA and publish to stores

---

## End of Document

This comprehensive structure document covers every major directory, subdirectory, and file category in the **Homigo 2.0** project. Each section provides purpose, file listings, and organizational context to help developers navigate and understand the codebase.

### apps/provider_app (Flutter provider experience)

| Path | Notes |
| --- | --- |
| `.dart_tool/`, `.flutter-plugins-dependencies`, `.metadata` | Flutter-generated state. |
| `analysis_options.yaml` | Provider-app specific analysis config. |
| `analyze.txt` | Latest analyzer log. |
| Platform folders (`android/`, `ios/`, `linux/`, `macos/`, `windows/`, `web/`) | Standard Flutter scaffolding for platform builds. |
| `lib/` | Provider portal source mirroring the customer app structure: |
| • `core/`, `data/`, `features/`, `shared/`, `injection/` | Same layering pattern adjusted for provider-facing flows. |
| • `main.dart` | Production entrypoint. |
| • `main_emulator.dart` | Emulator-friendly bootstrap. |
| `PARTNER_ONBOARDING_FEATURE.md` | Feature note for provider onboarding. |
| `pubspec.yaml`, `pubspec.lock` | Dependency manifest and lock file. |
| `README.md` | Developer setup instructions. |
| `test/` | Automated tests for provider features. |

### apps/homigoadmin (Next.js 15 admin panel)

| Path | Notes |
| --- | --- |
| `.env.local` | Local environment variables (sample template tracked for reference). |
| `.next/`, `node_modules/` | Build artefacts and dependencies (managed by Next.js/npm). |
| `ADMIN_FEATURES_GUIDE.md`, `ALL_PROMPTS_COMPLETE.md`, `COMPLETE_PROJECT_SUMMARY.md`, `UNIMPLEMENTED_FEATURES_ANALYSIS.md`, `VISUAL_COMPONENT_GUIDE.md` | Documentation packs for admin feature scope and remaining work. |
| `docs/` | Additional admin-panel specific documentation (component libraries, flows). |
| `EMULATOR_GUIDE.md` | Instructions for running the admin panel against Firebase emulators. |
| `eslint.config.mjs` | ESLint configuration (flat config). |
| `INTEGRATION_GUIDE.tsx` | Onboarding content rendered inside the app. |
| `next-env.d.ts` | Type declarations generated by Next.js. |
| `next.config.ts` | Application-level Next configuration. |
| `package.json`, `package-lock.json` | Dependency manifest and lock. |
| `public/` | Static assets served by Next.js (favicons, logos). |
| `quick-start.ps1`, `start-server.bat`, `start-with-emulator.ps1` | Helper scripts to launch the admin panel in different modes. |
| `QUICK_START.md`, `README.md` | Admin-panel specific setup guides. |
| `src/` | Application source: |
| • `app/` | Next.js App Router routes (`layout.tsx`, feature segments such as `login/`, dashboards, API proxies). |
| • `components/` | Reusable React components (UI primitives, charts, tables). |
| • `contexts/` | React context providers (auth, theme, layout). |
| • `lib/` | Shared utilities (firebase client, formatting helpers). |
| • `services/` | API client abstractions calling Firebase/HTTP endpoints. |
| • `theme/` | MUI theme customisation and tokens. |
| `test-proxy.html` | Simple HTML harness for proxy testing. |
| `tsconfig.json` | TypeScript configuration. |
| `vitest.config.ts`, `vitest.setup.ts` | Vitest configuration and test bootstrap (jsdom, global mocks). |

## cloud_functions/

| Path | Notes |
| --- | --- |
| `package.json`, `package-lock.json` | Dependencies for the legacy functions bundle. |
| `tsconfig.json` | TypeScript compiler options. |
| `src/index.ts` | Entry point for legacy Cloud Functions. |
| `lib/index.js`, `lib/index.js.map` | Compiled JavaScript output produced by `npm run build`. |
| `README.md` | Setup instructions for this deprecated-but-kept bundle. |

## firebase/

| Path | Notes |
| --- | --- |
| `.firebaserc` | Firebase project aliases. |
| `firebase.json` | Emulator and hosting configuration. |
| Rule files (`firestore/firestore.rules`, `storage/*.rules`) | Security rules for Firestore and Storage. |
| `firestore/firestore.indexes.json` | Composite index definitions. |
| `docs/` | Operations documentation (`01-FUNCTIONS-OVERVIEW.md`, etc.). |
| Utility scripts (`calculate-service-stats.js`, `generate-bookings.js`, …) | Node scripts used for maintenance, seeding, and verification. Each script name matches its intent (for example, `reset-and-import.js` wipes and reseeds Firestore from `seed-data/`). |
| `functions/` | Actively maintained Firebase Functions project: |
| • `package.json`, `package-lock.json`, `tsconfig.json` | Build metadata. |
| • `src/` | TypeScript sources grouped by domain (`analytics/`, `api/`, `notifications/`, `stripe/`, `triggers/`). `adminProxy.ts` and `mcp-server.ts` host special endpoints, while `index.ts` wires exports. |
| • `lib/` | Transpiled JavaScript output. |
| `public/` | Hosting assets for Firebase Hosting. |
| `saved/` | Persisted emulator state between runs. |
| `seed-data/` | JSON/CSV payloads used during import scripts. |
| `SYSTEM_SUMMARY.md`, `OPERATIONS_GUIDE.md` | Operational runbooks. |
| Platform helpers (`setup-*.bat/ps1/sh`, `start-emulator.*`, `restart-system.ps1`) | Scripts to automate emulator lifecycle and environment setup. |

## project_summary/

| Path | Notes |
| --- | --- |
| `REMAINING_WORK_PLAN.md` | Detailed backlog capturing outstanding tasks across apps. |
| `TECHNICAL_CHANGES.md` | Changelog describing architectural and dependency changes over time. |
| `PROJECT_STRUCTURE_DETAIL.md` | This document. |

## public/

| Path | Notes |
| --- | --- |
| `index.html` | Marketing/landing page served at the root of the hosted site. |

## scripts/

| Path | Notes |
| --- | --- |
| `import_services.dart` | Dart utility used to batch-import service metadata into Firestore. |
| `remove-demo-data.js` | Node script that cleans demo/test data sets. |
| `Services.csv` | Source CSV consumed by `import_services.dart`. |

## ss/

| Path | Notes |
| --- | --- |
| `Screenshot_1761604355.png` | Collected UI screenshot (timestamp-coded). |
| `Screenshot_1761604362.png` | Additional screenshot for documentation. |
| `Screenshot_1761604366.png` | Additional screenshot for documentation. |

---

### Notes on Generated Assets

- Directories such as `.next/`, `build/`, `node_modules/`, `.dart_tool/`, and platform-specific folders (`android/`, `ios/`, etc.) are generated by toolchains. They are documented here for completeness but should not be manually edited.
- When exploring feature code, start with `apps/homigoadmin/src/app/` for the web admin interface, `apps/customer_app/lib/` for the consumer mobile app, and `apps/provider_app/lib/` for the provider mobile app. Each follows a consistent layered architecture (config → core → data → domain → presentation/shared).
- Firebase automation scripts under the repository root and the `firebase/` folder can be chained with the `start-*.ps1`/`.bat` utilities or run individually with `node <script.js>` depending on the workflow described in `OPERATIONS_GUIDE.md`.
