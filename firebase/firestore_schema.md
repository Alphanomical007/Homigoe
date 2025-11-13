# Firestore Schema (Stub)

> DEBUG: This stub was generated during implementation verification on 2025-11-11.
> Replace with the authoritative schema documentation before production rollout.

## Collections Overview

- `users` — expected to store profile, role, and `fcmToken` fields.
- `bookings` — captures booking lifecycle; verify required fields per booking flow.
- `earnings` — created by Cloud Functions when bookings complete.
- `admin/notifications` — administrative broadcast notifications.
- `notifications` — per-user notification documents created via fan-out processors.

## Action Items

- [ ] Document field constraints and indexes.
- [ ] Produce ERD or JSON schema export from latest emulator data.
- [ ] Cross-check rules coverage in `firebase/firestore.rules`.
