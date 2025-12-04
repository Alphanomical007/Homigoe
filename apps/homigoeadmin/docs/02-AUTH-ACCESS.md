# Auth & Access — homigoeadmin

This document explains authentication, demo mode, and access control used by the admin panel.

## Auth initialization (`src/contexts/AuthContext.tsx`)

- On mount, `AuthProvider` calls `initializeAuth()`.
- If `checkDemoMode()` returns true or Firebase is not configured, the provider enters **demo mode** and sets:
  - `isDemo = true`
  - `user = { email: 'demo@homigoe.com', uid: 'demo-user-id', displayName: 'Demo Admin' }`
  - `token = 'demo-token'`
  - `isAdmin = true`
  - `loading = false`

- If Firebase is configured, `onAuthStateChanged` is used to monitor auth state:
  - When a user signs in, it requests ID token (`getIdTokenResult(true)`) and checks `claims.admin`.
  - If the `admin` claim is missing, the user is signed out and an `Admin privileges required` error is set.
  - All errors set `loading = false` and populate `error` for the UI.

## Hook: `useAuth()`

- Returns `{ user, loading, isDemo, token, isAdmin, refreshToken, error }`.
- Throws if used outside `AuthProvider`.

## Protected pages (`src/components/ProtectedRoute.tsx`)

- Uses `useAuth()` to decide rendering:
  - If `loading` is true → renders `<Loading message="Authenticating..." />`.
  - If `error` is present → shows MUI `Alert` with error details.
  - If `!user` and not loading → redirects to `/login`.
  - If `!isDemo && !isAdmin` → displays an access-required message.
  - Otherwise, renders children.

## Token refresh

- `AuthContext.refreshToken()` attempts to get a fresh ID token and update `token` and `isAdmin`.
- In demo mode it simply returns `'demo-token'`.

## Important notes for local development

- Ensure `.env.local` contains `NEXT_PUBLIC_DEMO_MODE=true` to avoid Firebase initialization during local testing.
- When switching to real Firebase, set the `NEXT_PUBLIC_FIREBASE_*` env vars and rebuild the app.
