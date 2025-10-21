# Firebase — Summary & How it works

This file consolidates the project's Firebase-related documentation into a single reference. The rest of the repository's Markdown files were removed at your request.

## Overview

The `firebase/` folder contains configuration, Cloud Functions and emulator settings used to run the Homigo backend locally and in production.

Top-level files and folders in `firebase/`:

- `firebase.json` — hosting rewrites, emulator ports and general Firebase config
- `functions/` — Cloud Functions (TypeScript source in `src/`, compiled JS in `lib/`)
- `firestore/` — indexes and security rules
- `public/` — static hosting content
- `storage/` — storage rules

## Architecture (local/emulator)

Request flow (local emulators):

User Browser -> Firebase Hosting Emulator (5000) -> `adminProxy` Cloud Function (Functions emulator 5001) -> Next.js server (3000)

Supporting emulators:

- Hosting emulator: 5000
- Functions emulator: 5001
- Firestore emulator: 8080
- Auth emulator: 9099
- Storage emulator: 9199
- Emulator UI: 4000

These ports are defined in `firebase/firebase.json` under `emulators`.

## `functions/` folder

- `src/index.ts` — functions entrypoint (exports deployed functions)
- `src/adminProxy.ts` — proxy that forwards Hosting requests to the local Next.js server while in emulator. Important notes:
  - The proxy strips `Content-Encoding` and `Content-Length` headers before forwarding the body. That avoids a double-compression issue which resulted in `ERR_CONTENT_DECODING_FAILED` in the browser.
  - A 30s request timeout with AbortController is used to prevent long waits when Next.js is not available.
- `src/mcp-server.ts` — optional MCP workspace server used for local tooling

Build step (inside `firebase/functions`):

```powershell
cd firebase/functions
npm install
npm run build
```

This compiles TypeScript into `lib/` ready for the Functions emulator.

## Running locally (recommended workflow)

1. Build Next.js admin app and start it (production mode recommended when using the hosting proxy):

```powershell
cd apps/homigoadmin
npm install
npm run build
npm run start     # starts Next.js on :3000
```

2. Build functions and start emulators:

```powershell
cd firebase/functions
npm install
npm run build

cd ../
firebase emulators:start
```

Open:

- Admin (via emulator): http://127.0.0.1:5000
- Direct Next.js (bypass emulator): http://localhost:3000
- Emulator UI: http://localhost:4000

## Deploying

1. Build functions and Next.js (as described above)
2. Deploy functions and hosting (or hosting only if using static export):

```powershell
cd firebase
firebase deploy --only functions,hosting
```

Notes:

- For production, either host a static export or point production hosting to a deployed Next.js site. The `adminProxy` pattern is mainly useful in the emulator or when proxying to an externally hosted Next.js site.

## Troubleshooting

- ERR_CONTENT_DECODING_FAILED: caused by forwarding `Content-Encoding` header from upstream; fixed by stripping compression headers in `adminProxy`.
- 502/504 from emulator: ensure Next.js is running on port 3000 and the Functions emulator has been rebuilt after code changes.
- If content looks unstyled but background loads: check that JS bundles are served successfully through the emulator (Network tab) and that `adminProxy` is returning 200 and the correct body.

## Useful commands

```powershell
# Start Next.js (prod)
cd apps/homigoadmin
npm run build
npm run start

# Build functions
cd firebase/functions
npm run build

# Start emulators
cd firebase
firebase emulators:start

# Quick status checks (PowerShell)
Get-NetTCPConnection -State Listen -LocalPort 3000,5000,5001,8080,9099 | Select-Object LocalPort, State
Get-Job -Name "NextJS","FirebaseEmulators" -ErrorAction SilentlyContinue
```

## What was removed

Per request, repository Markdown files (project-level documentation files across the workspace) were removed and consolidated into this single summary for the `firebase/` area. If you want a different consolidation (e.g., single repo README) I can create that as well.

---

If you want me to keep specific `.md` files instead of removing them, tell me which ones to preserve and I will restore them from the git history or stop deleting them.
