# Notifications & Firebase Verification Checklist

> Attach this checklist to pull requests that touch notification fan-out, Firebase configuration, or admin broadcast workflows.
>
> Emulator runbook: [`docs/emulator_testing.md`](../docs/emulator_testing.md)

- [x] Emulator suite started via `firebase/start-emulator.ps1` or equivalent shell script
- [x] `tests/firestore_rules_test.js` executed against Firestore emulator (`npx firebase emulators:exec --only firestore "node tests/firestore_rules_test.js"`)
- [ ] Admin composer broadcast exercised against emulator (providers, customers, all)
- [ ] Customer app (`flutter run -t lib/main_emulator.dart`) received provider-targeted broadcast in notification center
- [ ] Provider app (`flutter run -t lib/main_emulator.dart -d <device>`) received provider-targeted broadcast with feed update
- [ ] Booking completion emitted `earnings` document and notification counts reflected in admin dashboard
- [ ] Screenshots of admin composer, provider toast, and customer toast attached in PR
- [x] `reports/implementation_verification.md` updated with manual steps and outcomes
- [ ] QA sign-off recorded in `qa/UI_MODERNIZATION_CHECKLIST.md`
