# Homigoe Admin — Architecture & Quick Start

This document summarizes the Homigoe Admin (Next.js) app architecture and the minimal steps to run it locally and in the Firebase emulator flow.

Contents
- Purpose and boundaries
- Runtime & ports
- Build / start (dev vs production)
- Demo mode
- Key folders/files to inspect

Purpose
The `homigoeadmin` app is a Next.js (App Router) TypeScript admin dashboard. It is designed to run both standalone (localhost:3000) and proxied through the Firebase Hosting -> Functions emulator (hosting:5000 -> functions:5001 -> Next.js:3000).

Runtime & ports
- Next.js (dev): localhost:3000 (next dev)
- Next.js (production): localhost:3000 (after `npm run build` + `npm run start`)
- Firebase Hosting emulator: 5000
- Firebase Functions emulator: 5001
- Firestore emulator: 8080 (project default)
- Auth emulator: 9099

Build / start
- Development (fast iteration):
  - cd `apps/homigoeadmin`
  - npm install
  - npm run dev (runs Next.js in dev mode on :3000)

- Production-like (recommended when proxying through emulator):
  - cd `apps/homigoeadmin`
  - npm run build
  - npm run start (starts production server on :3000)

Notes:
- The Firebase Hosting emulator proxies to a Functions endpoint (`adminProxy`) that forwards requests to Next.js. For reliable behavior through the emulator, run the Next.js server in production mode to avoid compilation timeouts.

Demo mode
- `apps/homigoeadmin/.env.local` may contain `NEXT_PUBLIC_DEMO_MODE=true`.
- In demo mode the app avoids real Firebase client initialization and returns mock/demo data for major services. Useful for quick local testing and documentation snapshots.

Key files & folders
- `src/app/layout.tsx` — application root, wraps providers
- `src/contexts/AuthContext.tsx` — client auth logic, demo-mode handling
- `src/contexts/ThemeContext.tsx` — theme mode provider
- `src/lib/firebase.ts` — firebase client initialization (demo-aware)
- `src/components/layout/*` — DashboardLayout, Sidebar, TopAppBar
- `src/services/*` — client services (UserService, ProviderService, BookingService, DashboardService)
- `src/app/api/*/route.ts` — server-side API routes (users, providers, services, disputes)

When to use this doc
- Use this doc as the single-file entry for how the admin app is organized and how to run it locally (especially when testing through Firebase emulator). For implementation details see the per-topic docs in this folder.
