# 🚀 Homigo - Quick Start Guide# 🚀 HOMIGO - Quick Start Guide



Everything is configured and ready to run! Follow these steps to get started.## ✅ Everything is Running!



---### Access Your Admin Panel



## ⚡ 5-Minute Quick Start**URL:** http://localhost:3001  

**Login Email:** `admin@homigo.com`  

### Step 1: Start Firebase Emulator (Terminal 1)**Password:** `admin123`



```powershell---

cd firebase

npm run emulator:start## 🔐 IMPORTANT: First-Time Setup

```

### After Your First Login:

**Expected Output:**

```1. **Sign in** at http://localhost:3001/login

✔ Emulator UI running on http://localhost:40002. **Open a terminal** and run:

   ```powershell

┌─────────────────────────────────┬──────────┐   cd "C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"

│ Emulator       │ Host           │   node set-admin-claims.js

├────────────────────────────────┤   ```

│ Authentication │ localhost:9099 │3. **Refresh** the admin panel (Ctrl+Shift+R)

│ Firestore      │ localhost:8080 │4. **Done!** You now have full admin access ✅

│ Storage        │ localhost:9199 │

│ Functions      │ localhost:5001 │

└─────────────────────────────────┴──────────┘---

```

## 📊 System Status

**Keep this terminal open** - emulator runs in foreground.

| Service | Port | Status | Access URL |

---|---------|------|--------|------------|

| **Admin Panel** | 3001 | ✅ Running | http://localhost:3001 |

### Step 2: Import Seed Data (Terminal 2)| **Emulator UI** | 4000 | ✅ Running | http://localhost:4000 |

| **Firestore** | 8080 | ✅ Running | http://localhost:4000/firestore |

```powershell| **Storage** | 9199 | ✅ Running | http://localhost:4000/storage |

cd firebase| **Auth** | 9099 | ✅ Running | http://localhost:4000/auth |

node import-seed-data.js| **Functions** | 5001 | ✅ Running | http://localhost:4000/functions |

node upload-storage-samples.js

node create-admin-users.js---

```

## 📚 Documentation

**Expected Output:**

```**Complete Guide:** `COMPLETE_DOCUMENTATION.md`  

✅ Imported 7 users, 3 providers, 5 services, 4 orders...**Auth Fixes:** `AUTHENTICATION_FIXES.md`  

✅ Uploaded 18+ files**This File:** `QUICK_START.md`

✅ Created admin user: mallyajit@homigoe.com

```---



---## ✅ What's Fixed



### Step 3: Start Admin Panel (Terminal 3)### Authentication

- ✅ **Login Persistence** - You stay logged in after closing browser

```powershell- ✅ **No Auth Errors** - Console is clean

cd apps/homigoadmin- ✅ **Admin Claims** - Full access with custom claims

npm run dev- ✅ **Security Rules** - Updated to check tokens properly

```

### Documentation

**Expected Output:**- ✅ **Single Guide** - All docs consolidated into `COMPLETE_DOCUMENTATION.md`

```- ✅ **Removed 15+ Files** - No more scattered .md files

  ▲ Next.js 15.5.4- ✅ **Easy to Maintain** - One source of truth

  - Local:        http://localhost:3000

✓ Ready in 2.5s### System

```- ✅ **Firestore Data** - 20+ documents imported

- ✅ **Storage Files** - 18+ sample files uploaded

---- ✅ **All Services** - Running on emulator

- ✅ **Admin Panel** - Fully functional

### Step 4: Access Admin Panel

---

1. Open: **http://localhost:3000**

2. Click "Sign In"## 🎯 Next Steps

3. Enter credentials:

   - **Email**: `mallyajit@homigoe.com`### 1. Login to Admin Panel

   - **Password**: `admin123`Visit: http://localhost:3001/login

4. Click "Sign In" ✅

### 2. Set Admin Claims (First Time Only)

**You're logged in!** Dashboard will load with user/provider counts.```powershell

cd firebase

---node set-admin-claims.js

```

## 🎯 Admin Panel Operations

### 3. Verify Everything Works

### Manage Users- ✅ Dashboard shows data

- ✅ Navigate to Users page

**Path:** Dashboard → Users- ✅ Navigate to Providers page

- ✅ Navigate to Services page

- ✅ View all users with pagination- ✅ Navigate to Orders page

- ✅ Filter by status (Active, Inactive, Verified)- ✅ No errors in console (F12)

- ✅ Click user to view profile

- ✅ See avatars and verification status### 4. Check Browser Console

Press F12, you should see:

---```

✅ Connected to Firestore Emulator: localhost:8080

### Manage Providers (Most Important)✅ Connected to Storage Emulator: localhost:9199

✅ Connected to Functions Emulator: localhost:5001

**Path:** Dashboard → Providers✅ Connected to Auth Emulator: localhost:9099

```

**Three Main Admin Actions:**

---

#### 1️⃣ Approve Provider

```## 🔄 To Restart System

1. Click provider row

2. Click "Approve" buttonIf you need to restart everything:

3. Confirm

4. Provider status → "Approved" ✅**Terminal 1 - Emulator:**

5. Changes sync to Firestore immediately```powershell

```cd "C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"

firebase emulators:start --project demo-homigo

#### 2️⃣ Reject Provider```

```

1. Click provider row**Terminal 2 - Import Data (after emulator starts):**

2. Click "Reject" button```powershell

3. (Optional) Enter reasoncd "C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"

4. Confirmnode import-seed-data.js

5. Provider status → "Rejected" ❌node upload-storage-samples.js

``````



#### 3️⃣ Suspend Provider**Terminal 3 - Admin Panel:**

``````powershell

1. Click provider rowcd "C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\apps\homigoadmin"

2. Click "Suspend" buttonnpm run dev

3. Confirm```

4. Provider cannot receive orders 🚫

```---



---## 🆘 Troubleshooting



### View Provider Details### Still Getting Auth Errors?



- Business information1. Make sure you've signed in at least once

- Contact details (email, phone)2. Run: `node set-admin-claims.js`

- Rating and reviews3. Hard refresh: Ctrl+Shift+R

- Service categories4. Check `AUTHENTICATION_FIXES.md` for detailed help

- Portfolio images

- Verification status### Admin Panel Not Loading?

- Operating hours

1. Check emulator is running: http://localhost:4000

---2. Check admin panel is running: http://localhost:3001

3. Clear browser cache: Ctrl+Shift+Delete

### Manage Services4. Restart admin panel:

   ```powershell

**Path:** Dashboard → Services   cd apps\homigoadmin

   Remove-Item -Recurse -Force .next

- View all services by category   npm run dev

- See base pricing   ```

- View provider associations

---

---

## 📖 Full Documentation

### Manage Orders

For complete system documentation, see:  

**Path:** Dashboard → Orders**`COMPLETE_DOCUMENTATION.md`**



- View all orders with status (Pending, Accepted, Completed)This includes:

- Filter by status- Complete setup instructions

- Track order timeline- All API endpoints

- See customer and provider details- Data models

- Security rules

---- Storage structure

- Troubleshooting guide

## 🔍 Testing & Verification- Test accounts



### Test Approve Action (cURL)---



```bash## 🎉 You're All Set!

curl -X PATCH http://localhost:3000/api/providers/provider-1 \

  -H "Content-Type: application/json" \**System Status:** ✅ Fully Operational  

  -H "Authorization: Bearer {idToken}" \**Authentication:** ✅ Working with Persistence  

  -d '{"verificationStatus": "approved"}'**Documentation:** ✅ Consolidated  

```**Ready to Use:** ✅ Yes!



**Response** (200 OK):**Login now:** http://localhost:3001  

```json**Email:** admin@homigo.com  

{**Password:** admin123

  "success": true,

  "message": "Provider updated successfully",Don't forget to run `node set-admin-claims.js` after first login! 🚀

  "data": {
    "id": "provider-1",
    "verificationStatus": "approved",
    "updatedAt": "2025-10-26T10:35:00Z"
  }
}
```

---

### Get ID Token for cURL

1. Open browser DevTools: **F12**
2. Go to **Application** tab
3. Click **Local Storage** → `http://localhost:3000`
4. Find key `firebase:authUser:...`
5. Copy the `stsTokenManager.accessToken`
6. Use as `{idToken}` in cURL commands

---

### Verify Firestore Updates

1. Open Emulator UI: **http://localhost:4000**
2. Click **Firestore** tab
3. Navigate to `providers` collection
4. Click provider you just updated
5. Check:
   - `verificationStatus` field changed ✅
   - `updatedAt` timestamp updated ✅

---

### Test Other API Endpoints

**Get All Users:**
```bash
curl http://localhost:3000/api/users \
  -H "Authorization: Bearer {idToken}"
```

**Get All Providers:**
```bash
curl http://localhost:3000/api/providers \
  -H "Authorization: Bearer {idToken}"
```

**Get Specific Provider:**
```bash
curl http://localhost:3000/api/providers/provider-1 \
  -H "Authorization: Bearer {idToken}"
```

---

## 🛠️ Troubleshooting

### Issue: "Admin privileges required"

**Solution:**
```powershell
cd firebase
node set-admin-claims.js
```
Then refresh browser (Ctrl+Shift+R).

---

### Issue: "Connection refused: localhost:9099"

**Solution:**
- Ensure Firebase Emulator is running in Terminal 1
- Check it didn't crash
- Restart: `npm run emulator:start`

---

### Issue: Provider approve/reject buttons don't work

**Solution:**
1. Check browser Console (F12) for errors
2. Verify you're signed in as admin
3. Ensure ID token is valid (run `set-admin-claims.js`)
4. Check Next.js server logs for errors
5. Restart emulator: `npm run emulator:start`

---

### Issue: "Port 3000 already in use"

**Solution:**
```powershell
netstat -ano | findstr "3000"
taskkill /PID {PID} /F
cd apps/homigoadmin
npm run dev
```

---

### Issue: Seed data not appearing

**Solution:**
```powershell
cd firebase
node import-seed-data.js
```
Then refresh admin panel (F5).

---

## 📊 Emulator UI

### Access Emulator Dashboard

Open: **http://localhost:4000**

### Browse Data

- **Authentication Tab**
  - View all created users
  - Check custom admin claims
  - Create test users

- **Firestore Tab**
  - Browse collections: users, providers, services, orders
  - View full document structure
  - See real-time updates

- **Storage Tab**
  - View all uploaded files
  - Download sample images
  - Browse folder structure

---

## 📁 Admin Accounts Available

All three accounts have full admin access:

| Email | Password | Use Case |
|-------|----------|----------|
| `mallyajit@homigoe.com` | `admin123` | Main admin |
| `superadmin@homigo.com` | `admin123` | Super admin |
| `john.admin@homigo.com` | `admin123` | Admin officer |

**Switch accounts:**
1. Click profile icon (top-right)
2. Click "Sign Out"
3. Sign in with different account

---

## ✅ Pre-Loaded Test Data

**7 Users:**
- Mix of customers and providers
- Various verification statuses
- Different service preferences

**3 Providers:**
- Different service categories
- Various ratings and statuses
- Complete profiles with documents

**5 Services:**
- Different categories
- Various pricing tiers
- Linked to providers

**4 Orders:**
- Different statuses (pending, completed, etc.)
- Multiple providers and customers
- Real pricing and dates

**18+ Storage Files:**
- Customer avatars
- Provider logos and portfolios
- Service images
- Order receipts
- Dispute evidence

---

## 🔄 Full Restart

If you need to reset everything:

**Option 1: Keep data (Quick Restart)**
```powershell
# Just restart Next.js
cd apps/homigoadmin
npm run dev
```

**Option 2: Full Reset**
```powershell
# Stop emulator (Ctrl+C in terminal 1)
# Delete emulator state
cd firebase
rm -r auth firestore storage
npm run emulator:start
# Re-run setup scripts
node import-seed-data.js
node create-admin-users.js
node upload-storage-samples.js
```

---

## 📋 Checklist

- [ ] Firebase Emulator running (Terminal 1)
- [ ] Seed data imported (`import-seed-data.js`)
- [ ] Admin users created (`create-admin-users.js`)
- [ ] Admin panel running (Terminal 3)
- [ ] Can login with admin@homigo.com
- [ ] Admin claims are set (verified in Emulator UI)
- [ ] Dashboard shows user/provider counts
- [ ] Can navigate to Users page
- [ ] Can navigate to Providers page
- [ ] Can approve a provider
- [ ] Firestore updates show in Emulator UI
- [ ] No errors in browser Console (F12)

---

## 🎯 Next Steps After Setup

1. **Explore Admin Dashboard**
   - Check user list
   - Check provider list
   - View order history

2. **Test Approval Workflow**
   - Click a pending provider
   - Click "Approve"
   - Verify Firestore update

3. **Check Emulator UI**
   - Open http://localhost:4000
   - Verify data is there
   - Browse collections

4. **Review Logs**
   - Check Next.js server logs (Terminal 3)
   - Check browser console (F12)
   - Look for errors

5. **Read API Documentation**
   - See **API_REFERENCE.md** for all endpoints
   - Try cURL examples

---

## 🆘 Need Help?

| What | Where |
|------|-------|
| API Documentation | **API_REFERENCE.md** |
| Security Info | **SECURITY.md** |
| System Architecture | **README.md** |
| Firebase Setup | **firebase/README.md** |
| Detailed System Info | **firebase/SYSTEM_SUMMARY.md** |
| Firebase Operations | **firebase/OPERATIONS_GUIDE.md** |

---

## 📞 Common Commands

| Task | Command |
|------|---------|
| Start Emulator | `cd firebase && npm run emulator:start` |
| Import Data | `cd firebase && node import-seed-data.js` |
| Setup Admins | `cd firebase && node create-admin-users.js` |
| Set Claims | `cd firebase && node set-admin-claims.js` |
| Start Admin | `cd apps/homigoadmin && npm run dev` |
| Open Emulator UI | http://localhost:4000 |
| Access Admin | http://localhost:3000 |

---

**Status**: ✅ Ready to use  
**Last Updated**: October 26, 2025  
**Version**: 1.0

👉 **Start with Step 1 above!**
