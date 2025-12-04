# Services & API — homigoadmin

This doc explains the client-side services in `src/services/*` and their server/API interactions.

## Key service files

- `src/services/dashboardService.ts` — Aggregates Firestore queries for dashboard KPIs, bookings trend and service distribution. Behavior:
  - If `db` (Firestore) is unavailable (demo mode), returns mock/demo values.
  - Otherwise, runs Firestore queries using `collection`, `query`, `where`, `orderBy`, and `getDocs`.
  - Includes error handling and falls back to demo data on query errors.

- `src/services/userService.ts` — (not listed in detail here) provides user provider APIs used by the admin UI. See source for pagination and filtering behaviors.

## Server API routes (App Router)

- `src/app/api/*/route.ts` — The server routes provide a boundary where server-only logic can run (auth checks, Firestore admin reads via callable endpoints, etc.). They should be used to implement operations that require secrets or admin privileges.

## How to extend

- Add a new service: create `src/services/<name>.ts` and export typed functions.
- Use `db` from `src/lib/firebase.ts` for Firestore access. Respect `checkDemoMode()` in services to provide fallback/demo data for local testing.
