# 🚀 Quick Reference - Firebase Emulator Development

## First Time Setup

### Step 1: Start Firebase Emulator
```bash
cd firebase
firebase emulators:start
```
Wait for emulator to be ready (you'll see the Emulator UI URL).

### Step 2: Setup Admin (in a new terminal)
```bash
cd firebase
setup-admin.bat      # Windows CMD
# OR
./setup-admin.ps1    # PowerShell
```

This will:
- Reset Firestore with seed data
- Create Auth users including admin@homigo.com
- Set admin claims for admin users

### Step 3: Start Admin Panel (in a new terminal)
```bash
cd apps/homigoadmin
npm run dev
```

## Quick Start (After First Setup)
```bash
start-all.bat        # Starts emulator + admin panel
```

## Access URLs
- **Firebase Emulator UI**: http://localhost:4000
- **Admin Panel**: http://localhost:3000  
- **Flutter App**: Opens in Chrome

## Admin Login Credentials
- **Email**: admin@homigo.com
- **Password**: password123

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

### Token Verification Error / Admin Privileges Required
**Problem**: Dashboard shows "Admin privileges required" or token errors

**Solution**:
1. Make sure you ran `setup-admin.bat` or `setup-admin.ps1`
2. Logout from admin panel (click logout button)
3. Login again with: admin@homigo.com / password123
4. The fresh token will have admin claims

**Why this happens**: Custom claims are set when creating users. If you logged in before running the setup script, your old token won't have admin claims.

### Still in demo mode?
- Check `.env.local` exists in `apps/homigoadmin`
- Verify `NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true`
- Restart admin panel

### Connection failed?
- Verify emulator running at http://localhost:4000
- Check `firebase.json` configuration
- For Flutter: use `-t lib/main_emulator.dart`

### "Firebase admin is not configured" error
- Make sure emulator is running first
- Check that `FIRESTORE_EMULATOR_HOST` is set correctly
- Restart the admin panel dev server

## Full Documentation
- **Complete Guide**: `FIREBASE_FULL_FEATURES_UNLOCKED.md` (289 lines)
- **Summary**: `FIREBASE_UNLOCK_SUMMARY.md` (this summary)
