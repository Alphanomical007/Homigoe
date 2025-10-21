# 🚀 How to Run Your Admin Panel in Firebase Emulator

## Quick Start (2 Steps)

### Step 1: Start Next.js Dev Server
**Open PowerShell Terminal 1:**
```powershell
cd "C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\apps\homigoadmin"
npm run dev
```

**Wait for:**
```
✓ Ready in 2.5s
○ Local: http://localhost:3000
```

### Step 2: Start Firebase Emulator
**Open PowerShell Terminal 2:**
```powershell
cd "C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"
firebase emulators:start
```

**Wait for:**
```
✔  All emulators ready! It is now safe to connect your app.
+  functions[asia-south1-adminProxy]: http function initialized
```

### Step 3: Access Your Admin Panel
**Open Browser:** http://127.0.0.1:5000

✅ **You should see your admin panel!**

---

## ⚠️ Important: Why NOT Static Export

**DO NOT** follow instructions asking you to:
- Add `output: 'export'` to `next.config.ts`
- Build to `homigoadmin/out` folder
- Point firebase.json to `../homigoadmin/out`

**Why?** Your admin panel has **8 API routes** that require a Node.js server:
- `/api/providers` & `/api/providers/[id]`
- `/api/users` & `/api/users/[id]`
- `/api/services` & `/api/services/[id]`
- `/api/disputes`, `/api/disputes/[id]`, `/api/disputes/[id]/refund`

Static export (`output: 'export'`) **cannot handle API routes**. The build will fail with:

```
Error: Page "/api/providers" is incompatible with "output: export".
```

See `WHY_STATIC_EXPORT_WONT_WORK.md` for detailed explanation.

---

## How It Works (Current Setup)

```
Browser (127.0.0.1:5000)
         ↓
Firebase Hosting Emulator
         ↓
adminProxy Cloud Function (asia-south1)
         ↓
Next.js Dev Server (localhost:3000)
         ↓ API routes work! ✓
Response to browser
```

### Configuration Files:

**`firebase/firebase.json`:**
```json
{
  "hosting": {
    "public": "public",
    "rewrites": [{
      "source": "**",
      "function": {
        "functionId": "adminProxy",
        "region": "asia-south1"
      }
    }]
  },
  "emulators": {
    "hosting": { "port": 5000 },
    "functions": { "port": 5001 },
    ...
  }
}
```

**`firebase/functions/src/adminProxy.ts`:**
```typescript
export const adminProxy = functions
  .region('asia-south1')  // ← Region matches firebase.json
  .https.onRequest(async (req, res) => {
    const targetOrigin = 'http://127.0.0.1:3000';  // ← Next.js dev server
    // ... proxy logic
  });
```

---

## Verification Steps

### 1. Check Next.js is Running
```powershell
Get-NetTCPConnection -LocalPort 3000 | Select-Object LocalPort,State
```
**Expected:** `LocalPort: 3000, State: Listen`

### 2. Check Emulator is Running
```powershell
Get-NetTCPConnection -LocalPort 5000 | Select-Object LocalPort,State
```
**Expected:** `LocalPort: 5000, State: Listen`

### 3. Check Emulator Logs
Look for this line:
```
+  functions[asia-south1-adminProxy]: http function initialized
```
**NOT:** `us-central1-adminProxy` ← Wrong region!

### 4. Test Direct Next.js Access
Open: http://localhost:3000
**Expected:** Admin panel loads

### 5. Test Proxied Access
Open: http://127.0.0.1:5000
**Expected:** Admin panel loads (same as localhost:3000)

---

## Troubleshooting

### Problem: "Blank page at 127.0.0.1:5000"

**Solution 1:** Make sure Next.js is running on port 3000
```powershell
cd apps/homigoadmin
npm run dev
```

**Solution 2:** Make sure emulator is running
```powershell
cd firebase
firebase emulators:start
```

**Solution 3:** Check emulator logs for errors
Look for `200 OK` in hosting logs (good) or `502/503` errors (bad)

**Solution 4:** Hard refresh browser
Press `Ctrl + Shift + R` to clear cache

### Problem: "TypeScript errors (red dots) in VS Code"

These are **false positives** caused by TS server cache.

**Solution:** Restart TypeScript Server
1. Press `Ctrl + Shift + P`
2. Type: `TypeScript: Restart TS Server`
3. Press Enter
4. Red dots will disappear

### Problem: "Functions not found" or "404 errors"

Check that function is in correct region:
```
# GOOD:
+  functions[asia-south1-adminProxy]: http function initialized

# BAD:
+  functions[us-central1-adminProxy]: http function initialized
```

If showing `us-central1`, the region mismatch is back. See `PROXY_REGION_FIX.md`.

---

## Services & Ports

| Service | Port | URL |
|---------|------|-----|
| **Admin Panel (via proxy)** | 5000 | http://127.0.0.1:5000 ← **USE THIS** |
| Next.js Dev (direct) | 3000 | http://localhost:3000 |
| Firebase Functions | 5001 | http://127.0.0.1:5001 |
| Firestore Emulator | 8080 | http://127.0.0.1:8080 |
| Auth Emulator | 9099 | http://127.0.0.1:9099 |
| Storage Emulator | 9199 | http://127.0.0.1:9199 |
| Emulator UI | 4000 | http://127.0.0.1:4000 |

---

## Development Workflow

### Starting Work:
```powershell
# Terminal 1:
cd apps/homigoadmin
npm run dev

# Terminal 2:
cd firebase
firebase emulators:start

# Browser:
# Open http://127.0.0.1:5000
```

### Making Changes:
1. Edit files in `apps/homigoadmin/src/`
2. Next.js hot reload updates automatically
3. Refresh browser if needed
4. No need to restart emulator

### Stopping:
- Press `Ctrl + C` in both terminals

---

## Key Features Working

✅ **All API routes functional** (`/api/providers`, `/api/users`, etc.)  
✅ **Firebase Admin SDK works** (server-side Firestore queries)  
✅ **Authentication logic works** (admin auth checks)  
✅ **Hot reload enabled** (fast development)  
✅ **Single URL access** (127.0.0.1:5000)  
✅ **All Firebase emulators integrated** (Auth, Firestore, Functions, Storage)  

---

## Documentation

- **`WHY_STATIC_EXPORT_WONT_WORK.md`** - Why you can't use static export
- **`PROXY_REGION_FIX.md`** - Technical details of region fix
- **`ADMIN_PANEL_FIXED.md`** - Summary of what was fixed
- **`FIREBASE_HOSTING_SETUP_COMPLETE.md`** - Complete setup guide

---

## Status: ✅ WORKING

**Last Verified:** October 21, 2025

**Emulator Logs Showing:**
```
i  hosting: 127.0.0.1 - - "GET / HTTP/1.1" 200
```
Status 200 = Success! 🎉

---

**🎯 Bottom Line:**
1. Run Next.js dev server (port 3000)
2. Run Firebase emulator (port 5000)
3. Access admin panel at http://127.0.0.1:5000
4. Everything works through the proxy!

**Do NOT try to use static export (`output: 'export'`) - it will fail due to API routes.**
