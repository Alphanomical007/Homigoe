# 🚀 Quick Reference - Firebase Emulator Development

## Start Everything
```bash
start-all.bat
```

## Access URLs
- **Firebase Emulator UI**: http://localhost:4000
- **Admin Panel**: http://localhost:3000  
- **Flutter App**: Opens in Chrome

## What Works Now
✅ Firebase Authentication (sign up, sign in, custom claims)
✅ Cloud Firestore (CRUD, queries, real-time)
✅ Cloud Storage (upload, download files)
✅ Cloud Functions (HTTP & triggers)
✅ Visual Emulator Dashboard

## Key Changes
- **Flutter**: Uses `main_emulator.dart` with `kUseEmulator = true`
- **Admin**: Uses `.env.local` with emulator hosts configured
- **Demo Mode**: Only active when emulator is NOT running

## Testing Tips
1. Start emulator first (15 second wait in script)
2. All data saved to emulator (view in UI at :4000)
3. Profile edits → Firestore
4. Photo uploads → Storage
5. Auth operations → Auth emulator

## Files Changed
- `apps/customer_app/lib/main_emulator.dart` (emulator connection)
- `apps/customer_app/lib/features/profile/data/user_profile_repository.dart` (real ops)
- `apps/homigoadmin/.env.local` (NEW - emulator config)
- `apps/homigoadmin/src/contexts/AuthContext.tsx` (emulator detection)

## Troubleshooting
**Still in demo mode?**
- Check `.env.local` exists in `apps/homigoadmin`
- Verify `NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true`
- Restart admin panel

**Connection failed?**
- Verify emulator running at http://localhost:4000
- Check `firebase.json` configuration
- For Flutter: use `-t lib/main_emulator.dart`

## Full Documentation
- **Complete Guide**: `FIREBASE_FULL_FEATURES_UNLOCKED.md` (289 lines)
- **Summary**: `FIREBASE_UNLOCK_SUMMARY.md` (this summary)
