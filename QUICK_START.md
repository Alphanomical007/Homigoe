# 🚀 Homigo - Quick Start Guide

This guide will help you start everything up in the correct order with proper port configuration.

---

## ✅ Prerequisites

Make sure you have installed:

- Node.js (v20 or higher)
- Firebase CLI (`npm install -g firebase-tools`)
- Java Runtime (for Firebase Emulator)

---

## 📋 Important: Port Configuration (DO NOT CHANGE)

These ports are **critical** and should NOT be modified as your data depends on them:

| Service | Port | URL |
|---------|------|-----|
| **Emulator UI** | 4000 | http://localhost:4000 |
| **Firestore** | 8080 | *(internal)* |
| **Authentication** | 9099 | *(internal)* |
| **Functions** | 5001 | *(internal)* |
| **Storage** | 9199 | *(internal)* |
| **Admin Panel** | 3000 | **http://localhost:3000** ✅ |

---

## 🚀 Startup Steps (4 Easy Steps)

### Step 1: Clear Old Data (Optional - First Time Only)

If you want a completely fresh start:

```powershell
cd "c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"
Remove-Item -Path ".\saved" -Recurse -Force -ErrorAction SilentlyContinue
```

---

### Step 2: Start Firebase Emulator (Terminal 1 - Keep Running)

**Open Terminal 1 and run:**

```powershell
cd "c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"
firebase emulators:start --export-on-exit=./saved
```

**Expected Output:**

```
✔ All emulators ready! It is now safe to connect your app.
i View Emulator UI at http://127.0.0.1:4000/

┌────────────────┬────────────────┬──────────────────────────────────┐
│ Emulator       │ Host:Port      │ View in Emulator UI              │
├────────────────┼────────────────┼──────────────────────────────────┤
│ Authentication │ 0.0.0.0:9099   │ http://127.0.0.1:4000/auth       │
│ Functions      │ 127.0.0.1:5001 │ http://127.0.0.1:4000/functions  │
│ Firestore      │ 127.0.0.1:8080 │ http://127.0.0.1:4000/firestore  │
│ Storage        │ 127.0.0.1:9199 │ http://127.0.0.1:4000/storage    │
└────────────────┴────────────────┴──────────────────────────────────┘
```

✅ **Keep this terminal open** - do NOT close it while working.

---

### Step 3: Import Test Data (Terminal 2 - Runs Once)

**Open Terminal 2 and run:**

```powershell
cd "c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"
node reset-and-import.js
```

**Expected Output:**

```
✅ Imported 60 bookings:
   • Completed: 20
   • In Progress: 15
   • Confirmed: 3
   • Pending: 20
   • Cancelled: 2

✅ RESET & IMPORT COMPLETE!
```

✅ This terminal will close automatically after import completes.

---

### Step 4: Start Admin Panel (Terminal 3 - Keep Running)

**Open Terminal 3 and run:**

```powershell
cd "c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\apps\homigoadmin"
npm run dev
```

**Expected Output:**

```
▲ Next.js 15.5.4
  - Local:        http://localhost:3000
  ✓ Ready in 2.5s
```

✅ **Keep this terminal open** - do NOT close it while working.

---

## 🔐 Login to Admin Panel

1. Open your browser
2. Go to: **http://localhost:3000**
3. Enter credentials:
   - **Email**: `mallyajit@homigoe.com`
   - **Password**: `admin123`
4. Click "Sign In" ✅

**You should now see the dashboard!**

---

## ✅ Verify Everything Works

After following all steps above, you should have:

1. ✅ **Firebase Emulator** running at: http://localhost:4000
2. ✅ **Admin Panel** running at: http://localhost:3000
3. ✅ **Firestore** with clean data (users, services, orders, disputes)
4. ✅ **Logged in** as admin user

---

## 📊 Check Firestore Data

Visit: **http://localhost:4000/firestore**

You should see:
- ✅ `users`: 9 documents (3 customers + 6 providers)
- ✅ `services`: 5 documents
- ✅ `orders`: 60 bookings with varied statuses
- ✅ `disputes`: 10 documents

---

## 🔄 Restarting the System

### To Restart with Fresh Data

1. Stop all three terminals (Ctrl+C in each)
2. Run Step 1 to clear saved data
3. Follow Steps 2-4 again

### To Restart Keeping Existing Data

1. Stop all three terminals (Ctrl+C in each)
2. Skip Step 1
3. Follow Steps 2-4 again (emulator will load from saved data)

---

## 🐛 Troubleshooting

### "No data in Firestore UI"

**Solution:**
1. Hard refresh the browser: `Ctrl+Shift+R`
2. Or open incognito window and go to http://localhost:4000
3. If still empty, ensure Terminal 1 (emulator) is still running
4. Run Step 3 again to import data

### "Connection refused on port 8080" or "Port already in use"

**Solution:**

```powershell
# Find process using port 8080 (Firestore)
netstat -ano | findstr ":8080" | findstr "LISTENING"

# Kill the process (replace 12345 with actual PID)
taskkill /PID 12345 /F

# Then restart emulator
cd firebase
firebase emulators:start --export-on-exit=./saved
```

### "Admin panel shows 401 errors"

**Solution:**
- This is normal during first load
- Once data is imported (Step 3), refresh the admin panel
- The API should start working after login

### "Port 3000 already in use"

**Solution:**

```powershell
# Find process using port 3000
netstat -ano | findstr ":3000" | findstr "LISTENING"

# Kill the process
taskkill /PID <PID> /F

# Restart admin panel
cd apps/homigoadmin
npm run dev
```

---

## 📚 Documentation References

- **Complete Guide**: `COMPLETE_DOCUMENTATION.md`
- **Auth Fixes**: `AUTHENTICATION_FIXES.md`
- **This File**: `QUICK_START.md`

---

## 📞 Quick Commands Reference

| Task | Command |
|------|---------|
| **Start Emulator** | `cd firebase && firebase emulators:start --export-on-exit=./saved` |
| **Import Data** | `cd firebase && node reset-and-import.js` |
| **Start Admin Panel** | `cd apps/homigoadmin && npm run dev` |
| **Open Emulator UI** | http://localhost:4000 |
| **Open Admin Panel** | http://localhost:3000 |
| **Open Firestore** | http://localhost:4000/firestore |
| **Open Auth Console** | http://localhost:4000/auth |

---

## 🔗 Useful Links

- **Firestore Console**: http://localhost:4000/firestore
- **Auth Console**: http://localhost:4000/auth
- **Storage Console**: http://localhost:4000/storage
- **Admin Panel**: http://localhost:3000
- **Emulator UI**: http://localhost:4000

---

## 📝 Notes

- ✅ All data is stored **in memory** during emulation
- ✅ Use `--export-on-exit` flag to save data between sessions
- ✅ Data persists in `./firebase/saved` folder
- ✅ Each time you import data, it **replaces existing data**
- ✅ **Admin Claims** - Full access with custom claims
- ✅ **Security Rules** - Updated to check tokens properly

---

**Status**: ✅ Ready to use  
**Last Updated**: October 28, 2025  
**Version**: 2.0 (Ports Fixed)

👉 **Start with Step 1 above!** 🚀

Happy coding! 🎉
