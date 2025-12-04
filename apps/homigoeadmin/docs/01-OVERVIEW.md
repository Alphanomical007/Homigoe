# Homigoe Admin Panel — Overview

This document summarizes the structure and runtime behavior of the `homigoeadmin` Next.js admin panel.

## Project layout (key folders)

- `src/app/` — App Router pages (dashboard, providers, services, bookings, API routes)
- `src/components/` — UI components (layout, sidebar, cards, modals)
- `src/contexts/` — React contexts (AuthContext, ThemeContext)
- `src/lib/` — Firebase integration helpers
- `src/services/` — Client-side services that call Firestore / API routes

## Runtime flow

1. The top-level `RootLayout` (`src/app/layout.tsx`) wraps the app with `ThemeModeProvider`, `AuthProvider` and `ErrorBoundary`.
2. `AuthProvider` determines demo mode or real Firebase authentication and sets `loading`, `user`, and `isAdmin` flags.
3. Protected pages use `ProtectedRoute` (or server APIs) to guard access. In demo mode, a demo user is used.
4. When running locally with the Firebase emulator, requests go through the `adminProxy` function (see firebase docs) which forwards to the Next.js server on port 3000.

## Build & run (dev vs emulator)

- Development (hot reload): `npm run dev` — direct access: `http://localhost:3000`
- Production-like (for emulator proxy):
  - `npm run build`
  - `npm run start` (starts production server on port 3000)
  - Start Firebase emulators and access via `http://127.0.0.1:5000`

## Files of interest

- `src/contexts/AuthContext.tsx` — Demo mode & auth initialization
- `src/lib/firebase.ts` — Firebase client initialization and `checkDemoMode`
- `src/components/ProtectedRoute.tsx` — Renders `Loading` and guards access
- `src/app/api/*` — Server API routes (bookings, users, providers, services)

---

See the other docs in this folder for page-level and Firebase function details.
