# 🚀 Quick Start & Operations Guide

## ⚡ 5-Minute Quick Start

### Prerequisites
- Node.js 22+ installed
- Workspace: `c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo`

### Step 1: Start Firebase Emulator Suite

**Option A - PowerShell (Recommended)**:
```powershell
cd firebase
npm run emulator:start
```

**Option B - Manual Start**:
```powershell
cd firebase
npx firebase emulators:start
```

**Expected Output**:
```
✔  Emulator UI logging to emulator-debug.log
i  Starting Emulator UI with command ["java", "-jar", "ui-latest.jar", "--port", "4000"]
⚠  Where to find the Emulator UI logs? At: [path]\firebase\emulator-debug.log

Starting emulators...
i  emulator suite version 0.0.0
i  auth emulator version x.x.x
i  firestore emulator version x.x.x
i  storage emulator version x.x.x
i  functions emulator version x.x.x

┌─────────────────────────────────┬──────────┬─────────────────┐
│ Emulator       │ Host           │ Download │
├────────────────────────────────────────────────────────────┤
│ Authentication │ localhost:9099 │ ✔        │
│ Firestore      │ localhost:8080 │ ✔        │
│ Storage        │ localhost:9199 │ ✔        │
│ Functions      │ localhost:5001 │ ✔        │
│ Pub/Sub        │ localhost:8085 │ ✔        │
└────────────────────────────────────────────────────────────┘

✔ Emulator UI running on http://localhost:4000

Emulators started, it is now safe to connect your app. Commands:

  other-project: firebase use other-project

```

**Keep this terminal open** - the emulator runs in the foreground.

---

### Step 2: Import Seed Data (New Terminal)

```powershell
cd firebase
node import-seed-data.js
```

**Expected Output**:
```
✅ Imported 7 users, 3 providers, 5 services, 4 orders, 1 dispute, 3 sample reviews
```

---

### Step 3: Upload Storage Files

```powershell
cd firebase
node upload-storage-samples.js
```

**Expected Output**:
```
✅ Uploaded 18+ files including avatars, logos, service images, portfolios, provider docs, order files, dispute evidence, app assets
```

---

### Step 4: Create Admin Users & Set Claims

```powershell
cd firebase
node create-admin-users.js
```

**Expected Output**:
```
✅ Created admin user: mallyajit@homigoe.com
✅ Created admin user: superadmin@homigo.com
✅ Created admin user: john.admin@homigo.com
```

If users already exist, run:
```powershell
node set-admin-claims.js
```

---

### Step 5: Start Admin Panel

**In a new terminal**:
```powershell
cd apps/homigoadmin
npm run dev
```

**Expected Output**:
```
  ▲ Next.js 15.5.4
  - Local:        http://localhost:3000
  - Environments: .env.local

✓ Ready in 2.5s
```

The admin panel is now ready! Visit: **http://localhost:3000**

---

### Step 6: Login to Admin Panel

1. Open http://localhost:3000 in your browser
2. Click "Sign In"
3. Enter credentials:
   - **Email**: `mallyajit@homigoe.com`
   - **Password**: `admin123`
4. Click "Sign In"

**Expected**: Dashboard loads with user/provider counts

---

## 📊 Admin Panel Operations

### Dashboard Navigation

After login, you'll see the main dashboard with:
- **Users**: Total user count
- **Providers**: Total provider count
- **Services**: Total service count
- **Pending Approvals**: Providers awaiting approval

### 1️⃣ Manage Users

**Path**: Dashboard → Users

**Features**:
- View all users with pagination
- Filter by status: Active, Inactive, Verified, Rejected
- Sort by name, email, or signup date
- Click user row to view detailed profile
- See user avatar, address, verification status

**User Actions**:
- View profile documents
- Change verification status
- Deactivate/reactivate user
- View user's orders

---

### 2️⃣ Manage Providers

**Path**: Dashboard → Providers

**Features**:
- List all providers with rating and status
- View provider approval status (Pending, Approved, Rejected)
- Pagination support
- Sort by name, rating, or signup date

**Provider Actions**:

#### Approve Provider
```
1. Click on provider row
2. In detail view, click "Approve" button
3. Confirm action
4. Provider status changes to "Approved" immediately
5. Changes sync to Firestore
```

**API Call Equivalent**:
```bash
curl -X PATCH http://localhost:3000/api/providers/{providerId} \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{"verificationStatus": "approved"}'
```

#### Reject Provider
```
1. Click on provider row
2. In detail view, click "Reject" button
3. Enter rejection reason
4. Confirm
5. Provider status changes to "Rejected"
```

**API Call Equivalent**:
```bash
curl -X PATCH http://localhost:3000/api/providers/{providerId} \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{"verificationStatus": "rejected"}'
```

#### Suspend Provider
```
1. Click on provider row
2. In detail view, click "Suspend" button
3. Suspension takes effect immediately
4. Provider cannot receive new orders
```

**API Call Equivalent**:
```bash
curl -X PATCH http://localhost:3000/api/providers/{providerId} \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{"verificationStatus": "suspended"}'
```

**View Provider Details**:
- Business information
- Contact details
- Rating and reviews
- Service categories offered
- Portfolio images
- Verification documents
- Operating hours

---

### 3️⃣ Manage Services

**Path**: Dashboard → Services

**Features**:
- View all available services
- See service categories
- Base pricing
- Provider associations

**Service Management**:
- Add new service category
- Update service pricing
- Manage service descriptions
- Assign services to providers

---

### 4️⃣ Manage Orders

**Path**: Dashboard → Orders

**Features**:
- View all orders with status
- Filter by status: Pending, Accepted, Completed, Cancelled
- See order timeline
- Customer and provider details

**Order Actions**:
- View order history
- Track service completion
- Handle order disputes
- View payment status

---

## 🔍 Monitoring & Debugging

### Check Admin Claims via Emulator UI

1. Open http://localhost:4000 (Emulator UI)
2. Go to **Authentication** tab
3. Click on admin user (mallyajit@homigoe.com)
4. Scroll to **Custom claims** section

**Expected Claims**:
```json
{
  "admin": true,
  "role": "admin",
  "permissions": [
    "read",
    "write",
    "delete",
    "manage_users",
    "manage_providers",
    "manage_services",
    "manage_orders"
  ]
}
```

### Inspect Firestore Data

1. Open http://localhost:4000
2. Click **Firestore** tab
3. Browse collections: users, providers, services, orders, disputes
4. Click any document to see full details

### View Firestore Updates in Real-time

When you approve/reject/suspend a provider:
1. Open Emulator UI → Firestore
2. Navigate to `providers` collection
3. Find the provider you just modified
4. Click to view updated document
5. Check `verificationStatus` and `updatedAt` fields

**Example Document Structure**:
```json
{
  "uid": "provider-123",
  "businessName": "ABC Services",
  "name": "ABC Services",
  "contactInfo": {
    "email": "abc@example.com",
    "phone": "555-0123"
  },
  "verificationStatus": "approved",
  "rating": 4.5,
  "updatedAt": "2025-10-26T10:30:00Z",
  ...
}
```

### Check Storage Files

1. Open http://localhost:4000
2. Click **Storage** tab
3. Browse folder structure:
   - `profiles/customers/` - Customer avatars
   - `profiles/providers/` - Provider logos
   - `services/` - Service icons
   - `portfolios/` - Provider portfolio images
   - `orders/` - Order documents
   - `disputes/` - Dispute evidence

---

## 🧪 Testing with cURL

### Get All Users

```bash
curl http://localhost:3000/api/users \
  -H "Authorization: Bearer {idToken}"
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "id": "user-1",
      "email": "customer1@example.com",
      "firstName": "John",
      "lastName": "Doe",
      "userType": "customer",
      "verificationStatus": "verified"
    }
  ],
  "total": 7,
  "page": 1,
  "limit": 10
}
```

### Get All Providers

```bash
curl http://localhost:3000/api/providers \
  -H "Authorization: Bearer {idToken}"
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "id": "provider-1",
      "name": "ABC Services",
      "email": "abc@example.com",
      "serviceCategory": "Cleaning",
      "rating": 4.5,
      "verificationStatus": "pending"
    }
  ],
  "total": 3,
  "page": 1,
  "limit": 10
}
```

### Update Provider Status (Approve)

```bash
curl -X PATCH http://localhost:3000/api/providers/provider-1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{
    "verificationStatus": "approved"
  }'
```

**Response** (200 OK):
```json
{
  "success": true,
  "message": "Provider updated successfully",
  "data": {
    "id": "provider-1",
    "verificationStatus": "approved",
    "updatedAt": "2025-10-26T10:35:00Z"
  }
}
```

### How to Get ID Token for cURL

1. Open browser DevTools (F12)
2. Go to **Application** tab
3. Click **Local Storage** → `http://localhost:3000`
4. Look for key `firebase:authUser:...`
5. Copy the `stsTokenManager.accessToken` value
6. Use it as `{idToken}` in cURL commands

---

## 📱 Different Admin Accounts to Test

All three accounts have full admin access:

| Email | Password | Purpose |
|-------|----------|---------|
| `mallyajit@homigoe.com` | `admin123` | Main admin |
| `superadmin@homigo.com` | `admin123` | Super admin |
| `john.admin@homigo.com` | `admin123` | Admin officer |

Switch accounts:
1. Click profile icon (top-right)
2. Click "Sign Out"
3. Sign in with different account

---

## 🛠️ Common Operations

### How to Add a New Test User

1. Open Emulator UI: http://localhost:4000
2. Click **Authentication**
3. Click **Add user**
4. Enter email and password
5. Click **Add user**
6. (Optionally set custom claims in **set-admin-claims.js**)

### How to Reset Everything

**Option 1 - Keep Emulator Data**:
```powershell
# Just restart Next.js admin panel
cd apps/homigoadmin
npm run dev
```

**Option 2 - Full Reset**:
```powershell
# Stop emulator (Ctrl+C in emulator terminal)
# In emulator folder:
cd firebase
rm -r auth firestore storage  # Delete emulator state
npm run emulator:start        # Restart fresh
# Run setup scripts again
node import-seed-data.js
node create-admin-users.js
node upload-storage-samples.js
```

### How to View Server Logs

In terminal where Next.js is running, you'll see:
```
GET /api/providers?page=1&limit=10 200 in 45ms
PATCH /api/providers/provider-1 200 in 123ms
POST /api/users 400 - Invalid request body
```

---

## ⚠️ Troubleshooting

### Problem: "Admin privileges required"
**Solution**: 
1. Sign out and sign back in
2. Emulator may need admin claims reapplied:
   ```powershell
   cd firebase
   node set-admin-claims.js
   ```

### Problem: Provider approve/reject buttons don't work
**Solution**:
1. Check browser Console (F12) for errors
2. Verify ID token is being sent in API calls
3. Check server logs for API errors
4. Restart emulator:
   ```powershell
   # Ctrl+C in emulator terminal
   npm run emulator:start
   ```

### Problem: "Firebase Admin SDK not initialized"
**Solution**: 
1. Ensure emulator environment variables are set
2. Check `firebaseAdmin.ts` file is updated
3. Restart Next.js dev server:
   ```powershell
   cd apps/homigoadmin
   npm run dev
   ```

### Problem: "Connection refused: localhost:9099"
**Solution**: 
1. Ensure Firebase Emulator is running
2. Check no port conflicts:
   ```powershell
   netstat -ano | findstr "9099"
   ```
3. Restart emulator in first terminal

### Problem: Seed data not appearing
**Solution**:
1. Run import script again:
   ```powershell
   cd firebase
   node import-seed-data.js
   ```
2. Check Emulator UI → Firestore to verify data is there
3. Refresh admin panel (F5)

### Problem: "Port 3000 already in use"
**Solution**:
```powershell
# Find process using port 3000
netstat -ano | findstr "3000"
# Kill process (replace PID)
taskkill /PID {PID} /F
# Start Next.js again
npm run dev
```

---

## 📋 Checklist Before Going Live

- [ ] Start Firebase Emulator Suite
- [ ] Import seed data
- [ ] Upload storage files
- [ ] Create admin users
- [ ] Start admin panel
- [ ] Verify login works
- [ ] Test approve provider
- [ ] Test reject provider
- [ ] Test suspend provider
- [ ] Verify Firestore updates
- [ ] Check Emulator UI shows changes
- [ ] Test cURL API calls
- [ ] Verify custom claims are set

---

## 🎯 Quick Command Reference

| Task | Command |
|------|---------|
| Start Emulator | `cd firebase` → `npm run emulator:start` |
| Import Data | `cd firebase` → `node import-seed-data.js` |
| Upload Files | `cd firebase` → `node upload-storage-samples.js` |
| Setup Admin Users | `cd firebase` → `node create-admin-users.js` |
| Set Admin Claims | `cd firebase` → `node set-admin-claims.js` |
| Start Admin Panel | `cd apps/homigoadmin` → `npm run dev` |
| View Emulator UI | Open `http://localhost:4000` |
| Access Admin | Open `http://localhost:3000` |
| View Firestore | Emulator UI → Firestore tab |
| View Auth | Emulator UI → Authentication tab |
| View Storage | Emulator UI → Storage tab |

---

## 🔐 Environment Setup

### Auto-configured Files

**.env.local** (auto-generated):
```env
NEXT_PUBLIC_FIREBASE_API_KEY=AIzaSyC...
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=homigo-emulator
NEXT_PUBLIC_FIREBASE_DATABASE_URL=http://127.0.0.1:9199
NEXT_PUBLIC_FIREBASE_PROJECT_ID=homigo
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=homigo-storage
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true
FIREBASE_AUTH_EMULATOR_HOST=localhost:9099
FIRESTORE_EMULATOR_HOST=localhost:8080
FIREBASE_STORAGE_EMULATOR_HOST=localhost:9199
```

**firebase.json**:
```json
{
  "projects": {
    "default": "homigo"
  },
  "emulators": {
    "auth": { "port": 9099 },
    "firestore": { "port": 8080 },
    "storage": { "port": 9199 },
    "functions": { "port": 5001 },
    "pubsub": { "port": 8085 },
    "ui": { "enabled": true, "port": 4000 }
  }
}
```

---

## 📚 Full Documentation

For comprehensive system information, see: **SYSTEM_SUMMARY.md**

For data models, API details, and architecture: **SYSTEM_SUMMARY.md**

---

**Last Updated**: October 26, 2025  
**Status**: ✅ Ready for Production Development  
**Next**: Start the emulator and admin panel using commands above!
