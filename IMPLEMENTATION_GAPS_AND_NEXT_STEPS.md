# Homigo – Implementation Gaps and Next Steps (as of 2025-09-24)

This document consolidates what’s already implemented vs. what’s pending across Customer, Provider, and Admin apps, and lists required API/Firebase work and other integration tasks. Sources: project summaries and in-repo status, including the Admin theme toggle and Provider local persistence changes done in this iteration.

## ✅ What’s implemented (high-level)

- Admin (Next.js):
  - Modernized Dashboard layout, animated sidebar, top app bar with menus/notifications, advanced loading. New dark/light theme toggle with persisted mode.
- Provider (Flutter):
  - Dashboard with prominent Online toggle, earnings summary, upcoming jobs, profile section, quick actions, job alert bottom sheet (demo), and “Jobs” access via FAB.
  - Profile page with trust signals and Stream-based view; local persistence added via SharedPreferences (demo mode).
  - “Mark as Complete” feature documented with Firestore workflow (needs validation against codebase).
- Customer (Flutter):
  - Bottom-tab shell, booking flow wired from service detail, search with category filters and deep-linking, rating UI restored, modernized shared buttons.
- Tooling/Docs: Extensive project summaries, folder structure, import script for services (Firestore), testing summary, design system notes.

## ⚠️ Gaps and pending items (by app)

### Provider app

- Features from summaries to verify/implement

- Multi-step Provider Onboarding flow
  - Ensure `features/onboarding/` pages exist (Personal Info → Services Selection → Verification → Profile Setup → Completion) and gate the dashboard until onboarding is complete.
  - Persist onboarding data to Firestore (draft → submitted); rehydrate on app start; allow edits from Profile later.
  - Link onboarding completion to an Admin verification flag consumed by the app.

- Active Job Details + Completion flow
  - Confirm presence of: `active_job_details_screen.dart`, `job_completion_dialog.dart`, `job_firestore_service.dart`, enhanced `job_card.dart`, and `my_jobs_screen.dart` (as described in MARK_AS_COMPLETE_FEATURE.md).
  - If missing, add these screens/services and wire navigation from Dashboard and Jobs list.
  - Use Firestore transactions for status changes; write `completedAt`, `updatedAt`, and `requiresRating: true`.

- Persistence and backend
  - Profile persistence currently local (SharedPreferences). Replace with Firestore or REST and keep local as cache.
  - Jobs backend: Ensure actual Job model, Firestore collections, and streams are implemented; current "Mark as Complete" feature doc references a `job_firestore_service.dart`—confirm file exists and wire it end-to-end (status transitions, timestamps, atomic updates).
  - Earnings: Implement data source (daily/weekly/monthly aggregates), with Firestore queries or server-side aggregation (Cloud Functions / scheduled jobs).
  - Services management: CRUD to manage provider services; connect to shared services catalog.
- Job lifecycle & alerts
  - Job Alert System currently simulates jobs; subscribe in real-time to provider-assigned jobs (e.g., Firestore query on providerId + status == assigned).
  - Accept/Reject job actions wired to backend; enforce status transitions and concurrency (transactions).
  - Background notifications via FCM for incoming jobs when app is backgrounded.
  - Deep link from push into Active Job Details; ensure navigation stacks correctly.
- Rating pipeline
  - On “Mark as Complete,” trigger rating prompt on customer side. Ensure completion writes include a "requiresRating" flag and notification/Cloud Function.
  - Prevent duplicate completion via transaction/idempotency key; show clear success/error feedback.
- Auth & identity
  - Replace demo auth with Firebase Auth or custom OAuth; link provider profiles to auth UIDs; secure routes/screens.
- Offline & caching
  - Implement local caching strategies for profile, jobs, and earnings (Hive/Sqflite or Firestore cache).
- Validation & error handling
  - Uniform error states and retry flows across job operations and profile updates.
- Testing
  - Unit: job service transitions, profile repo, earnings calculations.
  - Widget: job alert bottom sheet, dashboard sections; golden tests.

### Customer app

- Features from summaries to verify/implement

- Home screen (CustomScrollView + Slivers)
  - Ensure Sliver-based home is implemented with Featured Services grid, "More Services" horizontal list, shimmer loading, and robust empty/error states.
  - Wire dynamic data loading from Firestore with pagination.

- Authentication
  - Implement full login/signup flows with Firebase Auth; provide a dev flag to bypass login for demos.
  - Persist user profile and addresses; add favorites (wish list) management.

- Booking & payments
  - Connect booking flow to backend: create bookings in Firestore/REST; manage status updates, reschedules, cancellations.
  - Payments integration (Stripe/Paytm/Razorpay): client and server parts, secure webhook handling.
- Search & data
  - Search should query live services/providers; add filters (price range, rating, distance) with backend support and pagination.
  - Implement distance filtering via geohash queries or external search (Algolia). Add required Firestore composite indexes.
- Ratings & reviews
  - Persist ratings and reviews; connect to job completion; prevent duplicate ratings; moderation flags.

- Chat & messaging
  - Implement real-time chat between customer and provider (rooms keyed by jobId or providerId), with push notifications for new messages.
- Auth & profile
  - Complete auth (Firebase Auth or API); persist user profile; address management; saved favorites.
- Notifications
  - FCM integration for booking updates and rating prompts.
- Offline, caching, and performance
  - Image caching, shimmer placeholders, pagination for long lists, analytics of frame drops.
- Testing
  - Unit: booking data mappers, validators.
  - Widget: booking steps, service detail to booking deep-link, search filters.

### Admin (Next.js)

- Real data integration
  - Wire Users/Providers/Services CRUD to backend (Firestore/REST). Current UI is modernized but data is demo.
  - Implement authentication/authorization (Firebase Auth + Admin claims, or custom backend session).
  - Add data grids (MUI X DataGrid) with sorting, filtering, pagination; edit/create dialogs with validation.
- Management features
  - Provider verification workflow (approve/reject), dispute handling, refund controls.
  - Job monitoring console (live and historical), earnings and payouts dashboards.
  - Review provider onboarding submissions; set verification flags the Provider app consumes.
- Theme and UX polish
  - Theme toggle done; extend theme tokens across all components; add persisted layout preferences.
- Testing & CI
  - Component tests (React Testing Library), e2e tests (Playwright) for core flows.

## 🔌 Backend/API and Firebase work

- Firebase project setup
  - Create and link Firebase projects for environments (dev/prod); add configuration to Customer and Provider (Android: google-services.json, iOS: GoogleService-Info.plist, Web: config in index.html); Admin uses Firebase client SDK or secure API.
- Firestore data model (proposed minimal schema)
  - collections/services: { name, description, pricing, category, isActive, metrics, createdAt, updatedAt }
  - collections/providers: { uid, profile fields, services[], rating, stats, isOnline, createdAt, updatedAt }
  - collections/jobs: { id, customerId, providerId, serviceId, schedule, price, status ['assigned','confirmed','inProgress','completed','cancelled'], timestamps, ratingRequired }
  - collections/earnings: { providerId, date, totals, jobRefs }
  - collections/notifications: { userId, type, title, message, action, readAt, createdAt }
- Security rules (Firestore)
  - Lock down read/write by role (customer/provider/admin); allow lists via indexed, scoped queries; validate status transitions in rules or functions.
- Cloud Functions
  - On job completion: create "rate_service" notification for customer; optionally auto-calc earnings and update aggregates.
  - On assignment: send FCM push to provider.
  - Admin workflows: verification, dispute resolutions (if using functions to enforce).
- FCM integration
  - Token registration in both apps; topic/user targeting; background handlers; permission prompts on iOS; foreground listeners.
- Payments backend
  - Create payment intents and verify webhooks (Stripe/Paytm/Razorpay). Secure client → server flow, store results tied to bookings.
- Search/filters
  - If using Firestore: compound indexes, geoqueries (GeoFireX/Firestore + geohashes) for distance; or move search to a service (Algolia/Elasticsearch).

## 🧪 Testing, CI/CD, and quality

- Testing
  - Flutter unit/widget tests for critical flows (booking, job lifecycle, profile edit, alerts).
  - Admin component and e2e tests (Playwright) for CRUD and auth flows.
- CI/CD
  - GitHub Actions: lint, analyze, test, and build for Flutter apps; build for Admin.
  - Optional: releases to Play Store/TestFlight pipelines.
- Observability
  - Firebase Analytics, Crashlytics; log structured events (job accepted, completed, rated, booking created/cancelled).

## 🔐 Security and compliance

- Secrets management
  - .env templates; avoid committing Firebase keys for admin credentials; use runtime config for Admin.
- PII and auth
  - Verify authentication everywhere; minimize PII exposure; add consent for notifications and analytics.
- Validation
  - Server-side validation of all price/booking amounts; reconcile with payments.

## 🧭 Data seeding and scripts

- `scripts/import_services.dart` currently expects Firestore packages; either:
  - Convert to a small Dart project with a `pubspec.yaml` and run with proper dependencies; or
  - Port to Node.js (Firebase Admin SDK) to run from Admin folder; or
  - Integrate as a Flutter "tool" package inside one app with appropriate dependencies.
- Provide sample CSV and a runbook for seeding dev.

## 🗺️ Prioritized next steps (90/30/7)

- Next 7 days
  - Enable Firebase in both Flutter apps (Android/iOS), add configs, and initialize safely.
  - Replace Provider profile local storage with Firestore; keep SharedPreferences as cache.
  - Implement real Job stream (assigned → completed) with Firestore; wire Accept/Reject and “Mark as Complete.”
  - Add FCM token registration and foreground/background handlers for Provider.
- Next 30 days
  - Customer: backend booking creation and status updates; rating persistence; basic payments (test mode).
  - Admin: Users/Providers/Services CRUD backed by Firestore; auth guarding.
  - Security rules and minimal Cloud Functions (job assignment/complete notifications).
  - Unit/widget tests for critical flows; set up GitHub Actions for analyze/test.
- Next 90 days
  - Earnings aggregation and provider payouts dashboard.
  - Search with distance and advanced filters.
  - Full payments integration and receipts; dispute workflows.
  - E2E coverage and performance tuning; accessibility sweep.

## 📌 Environment reminders (Windows)

- Flutter desktop plugins (like shared_preferences) may require Developer Mode on Windows desktop targets.
- Android/iOS runs unaffected; ensure proper Firebase config files per platform.

---

If you’d like, I can start by setting up Firebase configs (dev), wiring Provider profile to Firestore, and implementing the Job lifecycle end-to-end with tests.
