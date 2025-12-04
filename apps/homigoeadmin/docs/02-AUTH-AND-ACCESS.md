# Authentication & Access — Homigoe Admin

This file explains authentication flows, demo-mode behavior, and server-side admin checks used by the admin app.

Client auth (AuthContext)
- `src/contexts/AuthContext.tsx` manages client-side state. It:
  - reads `NEXT_PUBLIC_DEMO_MODE` and falls back to a demo user when set
  - subscribes to Firebase `onAuthStateChanged` when not in demo
  - obtains ID tokens for API calls
  - exposes: { user, loading, token, isAdmin, isDemo }

Demo mode
- When `NEXT_PUBLIC_DEMO_MODE=true`:
  - `src/lib/firebase.ts` does not initialize Firebase SDK
  - Services return demo/mock data (e.g., `dashboardService`, `userService`)
  - ProtectedRoute allows a demo admin through so you can explore the UI without Firebase.

Protected routes (client)
- `src/components/ProtectedRoute.tsx`:
  - Shows a Loading skeleton while `AuthContext.loading === true`
  - If unauthenticated, redirects to `/login`
  - If authenticated but not an admin, shows an access denied UI

Server-side admin checks (API routes)
- Server (Next.js server routes under `src/app/api/*/route.ts`) uses `src/lib/firebaseAdmin.ts` and `src/lib/adminAuth.ts` to enforce admin-only access:
  - `firebaseAdmin` is initialized from env vars (service account) when available
  - `requireAdminAuth` expects an Authorization: Bearer <id-token> header, verifies the ID token via Firebase Admin SDK, and ensures `decoded.admin === true`
  - If admin SDK is not configured the endpoints return 503

Best practices and notes
- For local testing through emulator: either run Next.js in production (build+start) and set `NEXT_PUBLIC_DEMO_MODE=true` for UI exploration, or run dev mode and access Next.js directly on :3000 (not via hosting emulator) to avoid dev compilation timeouts.
- Keep admin credentials secure — server-side admin SDK requires a private key in env vars (never commit keys).
