# 🚀 START HOMIGO ADMIN WITH FIREBASE EMULATOR

## Simple 3-Step Process

### STEP 1: Start Firebase Emulator (Terminal 1)

```powershell
cd C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase
firebase emulators:start --project demo-homigo
```

**Wait for this output:**
```
✔  All emulators ready! It is now safe to connect.
┌─────────────────────────────────────────────────────────────┐
│ ✔  All emulators started, it is now safe to connect!        │
└─────────────────────────────────────────────────────────────┘

┌───────────┬────────────────┬─────────────────────────────────┐
│ Emulator  │ Host:Port      │ View in Emulator UI             │
├───────────┼────────────────┼─────────────────────────────────┤
│ Auth      │ localhost:9099 │ http://localhost:4000/auth      │
├───────────┼────────────────┼─────────────────────────────────┤
│ Functions │ localhost:5001 │ http://localhost:4000/functions │
├───────────┼────────────────┼─────────────────────────────────┤
│ Firestore │ localhost:8080 │ http://localhost:4000/firestore │
├───────────┼────────────────┼─────────────────────────────────┤
│ Storage   │ localhost:9199 │ http://localhost:4000/storage   │
└───────────┴────────────────┴─────────────────────────────────┘
  Emulator Hub running at localhost:4400
  Other reserved ports: 4500

Issues? Report them at https://github.com/firebase/firebase-tools/issues
```

### STEP 2: Import Seed Data (Terminal 2)

**Once emulator is running, open a NEW terminal:**

```powershell
cd C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase
node import-seed-data.js
```

**You should see:**
```
Starting Firebase seed data import...
============================================================

📦 Importing users...
✓ Imported 7 documents to users

👑 Creating admin users...
✓ Created 1 admin users

📦 Importing providers...
✓ Imported 3 documents to providers

📦 Importing services...
✓ Imported 5 documents to services

📦 Importing orders...
✓ Imported 4 documents to orders

📦 Importing disputes...
✓ Imported 1 documents to disputes

⭐ Creating sample reviews...
✓ Created 3 sample reviews

============================================================

✅ All seed data imported successfully!

Summary:
  • 7 users
  • 3 providers
  • 5 services
  • 4 orders
  • 1 disputes
  • 3 sample reviews

💡 Tip: Visit http://localhost:4000/firestore to view the data
```

### STEP 3: Start Admin Panel (Terminal 3 or same as Step 2)

```powershell
cd C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\apps\homigoadmin
npm run dev
```

**You should see:**
```
   ▲ Next.js 15.5.4
   - Local:        http://localhost:3000
   - Environments: .env.local

 ✓ Starting...
 ✓ Ready in 2.3s
 ○ Compiling / ...
 ✓ Compiled / in 3.5s
 🔧 Initializing Firebase with EMULATOR...
 ✅ Connected to Auth Emulator: localhost:9099
 ✅ Connected to Firestore Emulator: localhost:8080
 ✅ Connected to Storage Emulator: localhost:9199
 ✅ Connected to Functions Emulator: localhost:5001
 ✅ All Firebase Emulators connected successfully
 ✅ Firebase initialized successfully
```

---

## ✅ Verify Everything is Working

### 1. Check Emulator UI
Visit: **http://localhost:4000**

You should see:
- **Firestore** tab with data (users, providers, services, orders, disputes)
- **Authentication** tab (users can be added)
- **Storage** tab (files can be uploaded)
- **Functions** tab (API calls will appear here)

### 2. Check Admin Panel
Visit: **http://localhost:3000**

You should see:
- Dashboard with statistics
- Navigation menu working
- Data loaded from Firestore emulator

### 3. Check Browser Console
Press F12 → Console tab

You should see:
```
🔧 Initializing Firebase with EMULATOR...
✅ Connected to Auth Emulator: localhost:9099
✅ Connected to Firestore Emulator: localhost:8080  
✅ Connected to Storage Emulator: localhost:9199
✅ Connected to Functions Emulator: localhost:5001
✅ All Firebase Emulators connected successfully
✅ Firebase initialized successfully
```

---

## 🎯 Quick URLs

| Service | URL |
|---------|-----|
| **Admin Panel** | http://localhost:3000 |
| **Firebase Emulator UI** | http://localhost:4000 |
| **Firestore Data** | http://localhost:4000/firestore |
| **Auth Users** | http://localhost:4000/auth |
| **Storage Files** | http://localhost:4000/storage |
| **Functions Logs** | http://localhost:4000/functions |

---

## 🐛 Troubleshooting

### Problem: Port already in use

**Solution:**
```powershell
npx kill-port 3000 4000 5001 8080 9099 9199
```

Then restart from Step 1.

### Problem: Emulator not starting

**Check:**
1. Java installed? (Firebase emulator needs Java)
2. Firebase CLI installed? `firebase --version`
3. Run: `npm install -g firebase-tools`

### Problem: No data in admin panel

**Solution:**
1. Check emulator is running (Step 1)
2. Re-run seed data import (Step 2)
3. Refresh admin panel (Step 3)

### Problem: Admin panel shows "Demo Mode"

**Check `.env.local` file has:**
```env
NEXT_PUBLIC_DEMO_MODE=false
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true
```

Restart admin panel (npm run dev).

---

## 🎉 Success!

When everything is working, you'll have:

✅ Firebase Emulator running with:
- 7 users
- 3 providers  
- 5 services
- 4 orders
- 1 dispute

✅ Admin Panel connected to emulator with:
- Real-time data sync
- Working CRUD operations
- File upload capability
- API function calls

✅ Full development environment ready for testing!

---

## 📝 Next Steps

1. **Explore the Admin Panel**
   - View dashboard statistics
   - Browse orders, services, providers
   - Try updating order status
   - Upload service images

2. **Test API Functions**
   - Open browser console
   - Try calling functions (see EMULATOR_GUIDE.md)

3. **Make Changes**
   - Edit admin panel code
   - Changes hot-reload automatically
   - Test immediately in browser

4. **Deploy When Ready**
   - See DEPLOYMENT_GUIDE.md in firebase folder
   - Deploy to real Firebase project

---

**Need help? Check the detailed guide:** `EMULATOR_GUIDE.md`
