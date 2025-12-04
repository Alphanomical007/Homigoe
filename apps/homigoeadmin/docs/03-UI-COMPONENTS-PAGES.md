# UI, Components & Pages — Homigoe Admin

This doc describes the main UI building blocks, layout, and important pages in the admin app.

Layout
- `src/components/layout/DashboardLayout.tsx` — primary layout used by most pages. It contains:
  - responsive drawer/sidebar
  - top app bar (status, profile, theme toggle)
  - logout flow (clears auth and redirects to /login)

Top bar and sidebar
- `src/components/TopAppBar.tsx` — app-level actions: theme toggle, live badge, notifications, profile menu
- `src/components/Sidebar.tsx` — navigation and compact/drawer behavior for mobile

Reusable components
- `KPICard.tsx` — small metric card used on Dashboard
- `Loading.tsx` — shared loading skeleton and progress UI
- `ProtectedRoute.tsx` — guards client pages based on AuthContext

Primary pages
- `src/app/dashboard/page.tsx` — KPIs and overview (uses `dashboardService`)
- `src/app/users/page.tsx` — user list and actions (uses `UserService`)
- `src/app/providers/page.tsx` — providers management, approval flow (uses `ProviderService`)
- `src/app/bookings/page.tsx` — bookings list, assign providers, status changes (uses `BookingService`)
- `src/app/disputes/page.tsx` — dispute lifecycle management (uses `DisputeService`)
- `src/app/services/page.tsx` — create/read/update services (server API `api/services`)

Maps and real-time
- `src/components/MapPage.tsx` — Google Maps wrapper for provider/live map views. Uses `@googlemaps/react-wrapper` and provider locations. The map requires `NEXT_PUBLIC_GOOGLE_MAPS_API_KEY` in env for non-demo use.
- Bookings page may use realtime Firestore subscriptions (via `BookingService.subscribeToBookings`) when client Firebase is initialized.

Styling & theme
- `src/theme/theme.ts` — central MUI theme definition
- `src/contexts/ThemeContext.tsx` — persists theme preference to localStorage and exposes toggle

Notes for contributors
- Small UI/behavior patterns are centralized in the components folder; prefer composing pages from these small, tested primitives.
# UI Components & Pages — homigoeadmin

This document describes major UI components and pages in the admin panel and how they interact.

## Layout & Global wrappers

- `src/app/layout.tsx` — Root layout. Wraps app with:
  - `ErrorBoundary` — catches render errors
  - `ThemeModeProvider` — provides theme toggling (dark/light)
  - `AuthProvider` — authentication state context

## Important components

- `src/components/layout/DashboardLayout.tsx` — Page wrapper that composes `TopAppBar`, `Sidebar` or `PersistentSidebar`, and the main content area.
- `src/components/ProtectedRoute.tsx` — Component-level guard used in client pages to enforce authentication and admin role.
- `src/components/Loading.tsx` — Animated spinner and loading visuals used across the app.
- `src/components/dashboard/KPICard.tsx` — Reusable KPI card used on the dashboard to show stats, trends and value.

## Pages (App Router)

- `src/app/dashboard/page.tsx` — Dashboard page. Fetches data from `src/services/dashboardService.ts`:
  - `getDashboardStats()` — KPIs
  - `getBookingsTrend()` — Trend data for charts
  - `getServiceDistribution()` — Pie chart data

- `src/app/providers/[id]/page.tsx` — Provider details page
- `src/app/services/page.tsx` — List of services; `add` route uses `AddServiceForm` component
- `src/app/bookings/page.tsx` — Bookings list
- `src/app/login/page.tsx` — Login page for admin users (bypassed in demo mode)

## API routes (client-server boundary)

- Located under `src/app/api/*/route.ts` for `users`, `services`, `providers`, `disputes`.
- These handlers implement server-side operations and are used by the client services (e.g., `src/services/userService.ts`).

## Styling & Theme

- Global CSS: `src/app/globals.css` for base styles.
- MUI theme configuration: `src/theme/theme.ts`.
