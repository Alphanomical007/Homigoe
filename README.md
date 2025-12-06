# 🏠 Homigoe — Your Local Service Marketplace

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Next.js](https://img.shields.io/badge/Next.js-000000?style=for-the-badge&logo=next.js&logoColor=white)](https://nextjs.org)
[![TypeScript](https://img.shields.io/badge/TypeScript-007ACC?style=for-the-badge&logo=typescript&logoColor=white)](https://typescriptlang.org)

An on-demand, hyper‑local service platform connecting users with reliable local service providers.

[Features](#features) • [Architecture](#architecture) • [Apps & Run](#apps--how-to-run) • [Setup](#setup) • [Testing](#testing) • [Troubleshooting](#troubleshooting-windows) • [Docs](#documentation)

## Monorepo at a glance

```text
Homigoe/
├─ apps/
│  ├─ customer_app/      # Flutter (Customer)
│  ├─ provider_app/      # Flutter (Provider)
│  └─ homigoeadmin/      # Next.js (Admin Panel)
├─ project_summary/
│  └─ TECHNICAL_CHANGES.md
├─ scripts/
│  ├─ import_services.dart
│  └─ Services.csv
└─ start-admin.ps1       # Windows helper to launch Admin
```

Canonical docs: `project_summary/TECHNICAL_CHANGES.md`.

## Features

### Customer

- Service discovery and booking
- Chat, wallet, ratings & reviews
- Theming and modern UI

### Provider

- Job management dashboard
- Earnings tracking, job alerts
- On‑the‑go mobile UX

### Admin

- Analytics and user/provider management
- Service catalog and configuration
- Next.js App Router, TypeScript

## Architecture

```mermaid
graph TD
    A[Users] --> B[Flutter Apps]
    B --> C[Firebase Backend]
    C --> D[Next.js Admin]
    C --> E[Firestore]
    C --> F[Auth]
    C --> G[Functions]
    C --> H[Storage]
```

| Layer | Tech | Purpose |
|---|---|---|
| Mobile | Flutter + Dart | Customer & Provider apps |
| Admin | Next.js + TypeScript | Admin dashboard |
| Backend | Firebase | Serverless infra |
| Data | Firestore | Real‑time NoSQL |
| Auth | Firebase Auth | Authentication |
| Files | Cloud Storage | Media & files |

## Apps & How to run

Prereqs

- Windows + PowerShell
- Flutter 3.x, Android SDK/emulator
- Node.js 18+
- Git

Customer (Flutter)

```powershell
cd apps\customer_app
flutter pub get
flutter run -d emulator-5554 -t lib\main.dart --debug
```

Provider (Flutter)

```powershell
cd apps\provider_app
flutter pub get
flutter run -d emulator-5554 -t lib\main.dart --debug
```

Admin (Next.js)

```powershell
# Option A: helper script
./start-admin.ps1

# Option B: manual
cd apps\homigoeadmin
npm install
npm run dev
```

Notes

- Admin dev server prefers port 3000. If it’s taken, it will run on 3002.
- If Flutter loses connection to the emulator, rerun the last flutter command.

## Setup

Clone & initialize

```powershell
git clone https://github.com/Alphanomical007/Homigo.git
cd Homigo
```

Firebase configuration

- The Customer app has a demo/offline mode for placeholder Firebase options. When placeholder config is detected or init fails, it disables Firestore network to avoid noisy permission errors and allow UI exploration offline.
- To connect to your real Firebase project, provide valid Firebase options (Android/iOS/web) and remove the demo/placeholder config from `apps/customer_app/lib/main.dart`.

Admin build

```powershell
cd apps\homigoadmin
npm run build
```

## Testing

Run Flutter tests

```powershell
cd apps\customer_app
flutter test

cd ..\provider_app
flutter test
```

Notes

- Tests are isolated UI structure checks (no Firebase deps) to avoid flakes.

## Scripts

Import services seed data (example)

```powershell
cd scripts
dart run import_services.dart
```

Input file: `scripts/Services.csv`.

## Data seeding & reset (Firestore + Storage)

Quick one-liner (from repo root, PowerShell):

```powershell
./reset-and-seed.ps1
```

What it does:
- Runs optional `fix_json_urls.py` if present
- Wipes Storage (emulator) unless `SKIP_STORAGE_WIPE=1`
- Imports Firestore/Storage seed data via `firebase/seed-all.js` → `import-seed-data.js`

Manual run:

```powershell
cd firebase
node seed-all.js
```

Keep storage files:

```powershell
set SKIP_STORAGE_WIPE=1
node seed-all.js
```

Auth admin user (emulator):

```powershell
cd firebase
node create-auth-users.js
```

Defaults / env expectations (emulator):
- `FIRESTORE_EMULATOR_HOST=localhost:8085`
- `FIREBASE_STORAGE_EMULATOR_HOST=localhost:9199`

Prod safety: If `firebase/service-account-key.json` exists, seeding will target the real project/bucket. Remove or rename that file to stay in emulator mode.

Seed data location and precedence:
- `firebase/seed-data/`
- Prefers consolidated files when present (e.g., `services-consolidated.json`, `users-consolidated.json`) and falls back to legacy files.

More detail: `docs/seeding-reset-guide.md`.

## Troubleshooting (Windows)

- OneDrive file locks: If edits/deletes seem stuck, close open tabs and refresh the Explorer. OneDrive may delay file ops briefly.
- PowerShell script execution: If `start-admin.ps1` is blocked, run PowerShell as Administrator and temporarily allow scripts:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy Bypass
```
- Next.js port busy: If port 3000 is in use, the admin dev server will prompt and switch to 3002 automatically.
- Emulator disconnects: Re-run `flutter run ...`; ensure an emulator device is listed by `flutter devices`.

## Documentation

- Canonical technical notes: `project_summary/TECHNICAL_CHANGES.md`
- Security: `SECURITY.md`
- License: `LICENSE`

## Contributing

1. Fork → create a branch → commit → PR
2. Use clear commit messages and include repro steps for fixes
3. Keep UI tests isolated from backend services

## License

MIT — see [LICENSE](LICENSE).
Made with ❤️ for the local service community.
Made with ❤️ for the local service community.



