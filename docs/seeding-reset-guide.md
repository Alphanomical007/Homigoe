# Seed & Reset Guide (Firestore + Storage)

This guide explains how to wipe emulator data and reseed everything (Firestore + Storage) in one command, plus how to run the steps manually if needed.

## What the unified seed does
- Wipes the Storage bucket (emulator) unless you set `SKIP_STORAGE_WIPE=1`.
- Imports all Firestore documents from the consolidated seed JSONs when present.
- Works with emulator defaults; can also target production if a `service-account-key.json` is present in `firebase/` (use with caution).

Key scripts:
- `reset-and-seed.ps1` (root): convenience wrapper; runs the unified seed from PowerShell.
- `firebase/seed-all.js`: sets emulator hosts and invokes `import-seed-data.js`.
- `firebase/import-seed-data.js`: wipes storage (unless skipped) and imports all seed collections.

## Quick start (recommended)
Run from the repo root in PowerShell:
```powershell
./reset-and-seed.ps1
```
This will:
1) Change into `firebase/`
2) Optionally run `fix_json_urls.py` if it exists
3) Run `node seed-all.js` (which clears storage and imports seed data)

## Manual run
From the repo root:
```powershell
cd firebase
node seed-all.js
```
- To keep existing storage files, set: `set SKIP_STORAGE_WIPE=1` (PowerShell) before running.
- `seed-all.js` defaults to `localhost:8085` for Firestore and `localhost:9199` for Storage if not already set via env.

## Auth users
If you also need the admin auth user in the emulator:
```powershell
cd firebase
node create-auth-users.js
```
Default emulator creds: `admin@homigo.com` / `Admin123!` (adjust in the script or env if needed).

## Environment expectations
- For emulator mode, ensure these match your setup (defaults are auto-set in `seed-all.js`):
  - `FIRESTORE_EMULATOR_HOST=localhost:8085`
  - `FIREBASE_STORAGE_EMULATOR_HOST=localhost:9199`
- If `service-account-key.json` exists in `firebase/`, the scripts will target the real project and its storage bucket. Remove or rename that file to stay in emulator mode.

## Seed data location
- Files live in `firebase/seed-data/`
- The importer prefers consolidated variants when present (e.g., `services-consolidated.json`, `users-consolidated.json`) and falls back to legacy files if missing.

## Troubleshooting
- **Storage wipe is slow**: set `SKIP_STORAGE_WIPE=1` to skip, or ensure the bucket is not holding large test artifacts.
- **Auth errors**: rerun `node create-auth-users.js` so the admin account exists with the correct custom claims.
- **Wrong host/port**: set `FIRESTORE_EMULATOR_HOST` / `FIREBASE_STORAGE_EMULATOR_HOST` before running to match your emulator ports.
- **Production safety**: double-check that `service-account-key.json` is not present if you only intend to seed the emulator.

## Minimal checklist
- [ ] Emulators running (or desired target ready)
- [ ] In repo root: run `./reset-and-seed.ps1` (or `cd firebase; node seed-all.js`)
- [ ] (If needed) run `node create-auth-users.js`
- [ ] Restart apps to see refreshed data
