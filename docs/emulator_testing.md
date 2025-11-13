# Emulator Testing Guide

End-to-end runbook for validating notification fan-out, broadcast workflows, and UI modernization flows against the local Firebase emulator suite.

---

## 1. Prerequisites

- **Node.js** 18+ (`node --version`)
- **npm** 9+
- **Firebase CLI** (`firebase --version`, install via `npm install -g firebase-tools` if missing)
- **Flutter** 3.x (`flutter --version`)
- **Android emulator** set up (Pixel 6 / API 33 recommended)
- **PowerShell** execution policy that allows running local scripts (per-user bypass if needed)

Ensure the repository has run `npm install`/`flutter pub get` in each app at least once.

---

## 2. Start All Services

> Shortcut script: `powershell -ExecutionPolicy Bypass -File .\start-all.ps1`

The script will:

1. Check for `node`, `npm`, `firebase`, and `flutter` on PATH, emitting actionable errors if missing.
2. Launch the Firebase emulator suite from `firebase/` with the saved snapshot (`--import ./saved --export-on-exit ./saved`).
3. Start the customer Flutter app (`flutter run -t lib/main_emulator.dart`).
4. Start the provider Flutter app (`flutter run -t lib/main_emulator.dart`).
5. Start the admin panel (`npm run dev`) in `apps/homigoadmin`.

Keep the spawned windows open while testing:

- Firebase Emulator UI: <http://localhost:4000>
- Admin Panel: <http://localhost:3000>
- Customer app: Android emulator
- Provider app: Android emulator

If you need to run pieces manually, use:

```powershell
cd firebase
firebase emulators:start --project homigo-admin --import ./saved --export-on-exit ./saved

# separate terminals
cd ..\apps\homigoadmin
npm run dev

cd ..\customer_app
flutter run -t lib/main_emulator.dart

cd ..\provider_app
flutter run -t lib/main_emulator.dart
```

---

## 3. Seed & Verification Scripts

If the imported snapshot is stale, reseed with:

```powershell
cd firebase
node reset-and-import.js
```

After seeding, confirm Firestore rules still pass:

```powershell
npx firebase emulators:exec --only firestore "node tests/firestore_rules_test.js"
```

---

## 4. Admin Broadcast Smoke Test

1. Sign in to the admin panel using demo credentials (from `.env.local` or emulator seed).
2. Navigate to **Notifications** in the sidebar (`/admin/notifications`).
3. Send a **Providers**-only broadcast:
	- Title: `Provider Maintenance`
	- Message: `Maintenance window starts at 22:00 IST.`
	- Metadata (optional): `{"cta":"/app/maintenance"}`
4. Confirm success snackbar appears and form resets.
5. In Firestore Emulator UI, verify documents:
	- `/notifications/{id}` entries for provider users with `targetAudiences` containing `providers` and `isRead=false`.
	- `/adminNotifications/{id}` audit record capturing payload metadata.

Repeat for **Customers** and **All Users** audiences to ensure targeting logic works.

---

## 5. Customer App Validation

1. In the Android emulator, open the customer app (should auto-connect to emulator).
2. Navigate to the notification center.
3. Pull-to-refresh if needed; confirm the provider-targeted broadcast does **not** appear.
4. Send a customers-only broadcast from admin; confirm the new notification appears with correct title/body/metadata.
5. Tap the notification; ensure navigation works per app expectations.

Capture a screenshot of the notification center showing the new broadcast.

---

## 6. Provider App Validation

1. In the provider app, open the notification/feed view.
2. Confirm the providers broadcast appears with unread badge incremented.
3. Use “Mark all as read”; verify badge clears and Firestore updates `isRead=true`.
4. For “All Users” broadcasts, ensure provider feed receives the message once.

Capture a screenshot of the provider toast/feed.

---

## 7. Booking / Earnings Regression

1. Use the customer app to complete a booking flow (seed accounts support direct completion via demo buttons).
2. Confirm the provider app receives the job update and completion notification.
3. In the admin dashboard, check `dashboard_stats` reflects updated earnings count.

Document findings in `reports/implementation_verification.md` under Task 7.

---

## 8. Collect Evidence for PR

- Admin composer screenshot (success state + preview).
- Provider notification feed screenshot after broadcast.
- Customer notification center screenshot after broadcast.
- Emulator logs (copy notable lines from Firebase emulator console).

Attach artifacts to the PR and tick boxes in:

- `qa/PR_NOTIFY_AND_FIREBASE_CHECKLIST.md`
- `qa/UI_MODERNIZATION_CHECKLIST.md`

---

## 9. Shutdown

- Stop the admin panel (`Ctrl+C`).
- Stop both Flutter apps in their terminals (`q`).
- Stop the Firebase emulator (`Ctrl+C`).
- If start-all script was used, close each window manually.

The emulator export will automatically persist under `firebase/saved/` for the next run.
