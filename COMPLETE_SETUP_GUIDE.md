# 🚀 Complete Homigo Setup Guide - All Apps Connected

## Overview

This guide will help you set up and test all three Homigo applications (Customer App, Provider App, and Admin Panel) connected through Firebase Emulator with working authentication, notifications, and real-time data sync.

---

## 🔥 Prerequisites

Before starting, ensure you have:

- ✅ **Firebase CLI** installed: `npm install -g firebase-tools`
- ✅ **Flutter** installed and in PATH
- ✅ **Node.js** and npm installed
- ✅ **Chrome** browser for Flutter web apps

---

## 🎯 Quick Start (One Command)

From the project root directory:

```bash
start-all.bat
```

This will launch **4 terminals**:
1. **Firebase Emulator Suite** (15 second initialization)
2. **Customer App** (Flutter web)
3. **Provider App** (Flutter web)
4. **Admin Panel** (Next.js)

---

## 🔐 Test User Accounts

### Creating Test Users

Once the Firebase Emulator is running, you'll need to create test users. Here's how:

#### Method 1: Using Firebase Emulator UI (Recommended)

1. Open Firebase Emulator UI: **http://localhost:4000**
2. Go to **Authentication** tab
3. Click **Add user** and create these accounts:

**Admin User**:
```
Email: admin@homigo.com
Password: Admin123!
User ID: admin-001
```
After creating, you need to add custom claim:
- Click on the user
- Go to "Custom claims" 
- Add: `{ "admin": true }`

**Provider User** (Service Provider):
```
Email: provider@homigo.com
Password: Provider123!
User ID: provider-001
Display Name: John's Cleaning Services
```
After creating, add custom claim:
- Add: `{ "provider": true, "providerId": "provider-001" }`

**Customer User**:
```
Email: customer@homigo.com
Password: Customer123!
User ID: customer-001
Display Name: Jane Doe
```

#### Method 2: Using Firebase CLI

Create a script file `setup-users.js` in project root:

```javascript
const admin = require('firebase-admin');

// Connect to emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({ projectId: 'demo-homigo' });

async function setupUsers() {
  const auth = admin.auth();
  
  // Create Admin
  const admin User = await auth.createUser({
    email: 'admin@homigo.com',
    password: 'Admin123!',
    uid: 'admin-001',
    displayName: 'Admin User',
  });
  await auth.setCustomUserClaims('admin-001', { admin: true });
  console.log('✅ Admin user created');
  
  // Create Provider
  const providerUser = await auth.createUser({
    email: 'provider@homigo.com',
    password: 'Provider123!',
    uid: 'provider-001',
    displayName: "John's Cleaning Services",
  });
  await auth.setCustomUserClaims('provider-001', { provider: true, providerId: 'provider-001' });
  console.log('✅ Provider user created');
  
  // Create Customer
  await auth.createUser({
    email: 'customer@homigo.com',
    password: 'Customer123!',
    uid: 'customer-001',
    displayName: 'Jane Doe',
  });
  console.log('✅ Customer user created');
}

setupUsers().then(() => process.exit(0));
```

Run with: `node setup-users.js`

---

## 📱 Testing Each App

### 1. Customer App (http://localhost:XXXX - port assigned by Flutter)

**Purpose**: Customers browse and book services

**How to Test**:

1. **Launch**: Opens automatically when you run `start-all.bat`
2. **Visual Indicator**: You'll see an orange "EMULATOR" badge in the top-right
3. **Login**: 
   - Since `kDemoMode = true`, the app skips the login screen
   - But all Firebase operations work fully through the emulator!
4. **Test Features**:
   - ✅ **Browse Services**: View available cleaning services
   - ✅ **Profile Management**: Edit name, phone, upload photo → Saved to Firestore
   - ✅ **Address Management**: Add, edit, delete addresses → Saved to Firestore
   - ✅ **Book Service**: Create a booking → Triggers notification to provider
   - ✅ **View Bookings**: See booking history
   - ✅ **Chat with Provider**: Real-time messaging

**Verify Data**:
- Open **http://localhost:4000** (Emulator UI)
- Go to **Firestore** tab
- Check `users` collection for customer profile
- Check `bookings` collection for new bookings

---

### 2. Provider App (http://localhost:YYYY - port assigned by Flutter)

**Purpose**: Service providers manage bookings and services

**How to Test**:

1. **Launch**: Opens automatically when you run `start-all.bat`
2. **Visual Indicator**: You'll see an orange "EMULATOR" badge
3. **Login**:
   - Same as customer app: `kDemoMode = true` skips login
   - Firebase operations work fully
4. **Test Features**:
   - ✅ **Dashboard**: View analytics and earnings
   - ✅ **Manage Services**: Add, edit, delete services you offer
   - ✅ **View Bookings**: See incoming booking requests
   - ✅ **Accept/Reject Bookings**: Update booking status → Customer gets notified
   - ✅ **Schedule**: Manage your calendar
   - ✅ **Chat with Customers**: Real-time messaging

**Verify Data**:
- Open **http://localhost:4000** (Emulator UI)
- Go to **Firestore** tab
- Check `providers` collection for provider profile
- Check `services` collection for offered services
- Check `bookings` collection for status updates

---

### 3. Admin Panel (http://localhost:3000)

**Purpose**: Admins manage the platform, users, and monitor activity

**How to Test**:

1. **Launch**: Opens at **http://localhost:3000**
2. **Login**:
   - **WITH Emulator** (current setup with `.env.local`):
     - Email: `admin@homigo.com`
     - Password: `Admin123!`
     - Uses real Firebase Auth Emulator
   - **WITHOUT Emulator** (demo mode):
     - Auto-login with demo credentials
3. **Test Features**:
   - ✅ **Dashboard**: View KPIs (total users, bookings, revenue)
   - ✅ **User Management**: View all customers and providers
   - ✅ **Booking Management**: View all bookings, filter by status
   - ✅ **Provider Verification**: Approve/reject provider applications
   - ✅ **Analytics**: View charts and reports
   - ✅ **Settings**: Configure platform settings

**Verify Data**:
- All data is read from **Firestore Emulator**
- Open **http://localhost:4000** to see the same data
- Create a booking in Customer App → See it appear in Admin Panel immediately

---

## 🔔 Testing Notifications

### Firebase Cloud Messaging (FCM) Setup

**Note**: FCM notifications work differently in emulator vs production:

- ✅ **Emulator**: Notification data is stored in Firestore
- ✅ **Production**: Real push notifications to devices

### Test Notification Flow:

1. **Customer books service** in Customer App:
   ```
   Customer App → Creates booking in Firestore
                → Firestore trigger (Cloud Function)
                → Creates notification document
                → Provider App listens to notifications
   ```

2. **Provider accepts booking** in Provider App:
   ```
   Provider App → Updates booking status
                → Firestore trigger
                → Creates notification document
                → Customer App listens to notifications
   ```

3. **Check Notifications in Emulator UI**:
   - Go to **http://localhost:4000**
   - Navigate to **Firestore** tab
   - Check `notifications` collection
   - Each notification document has: `{ userId, type, title, body, data, timestamp }`

---

## 🧪 End-to-End Testing Workflow

### Complete Booking Flow:

#### Step 1: Customer Books Service

1. Open **Customer App**
2. Go to **Home** → Browse services
3. Select a service (e.g., "Deep Cleaning")
4. Choose date and time
5. Select saved address or add new one
6. Click **Book Now**
7. **Verify**: 
   - Booking appears in Customer App → **My Bookings**
   - Open Emulator UI → Check `bookings` collection
   - Booking status = `pending`

#### Step 2: Provider Receives Notification

1. Open **Provider App**
2. Go to **Bookings** tab
3. **Verify**:
   - New booking request appears
   - Status shows "Pending"
   - Customer details visible
4. Click **Accept Booking**
5. **Verify**:
   - Booking status changes to `confirmed`
   - Open Emulator UI → Check booking status updated

#### Step 3: Admin Monitors Activity

1. Open **Admin Panel** (http://localhost:3000)
2. Go to **Dashboard**
3. **Verify**:
   - Total bookings count increased
   - New booking appears in recent activity
4. Go to **Bookings** page
5. Filter by "Confirmed"
6. **Verify**: New booking visible

#### Step 4: Provider Completes Service

1. Back to **Provider App**
2. Go to **Bookings** → Find the booking
3. Click **Mark as Completed**
4. **Verify**:
   - Status changes to `completed`
   - Customer receives notification

#### Step 5: Customer Reviews

1. Back to **Customer App**
2. Go to **My Bookings**
3. Click on completed booking
4. **Verify**:
   - "Leave Review" button appears
5. Add rating (1-5 stars) and review text
6. Submit
7. **Verify**:
   - Review saved to Firestore
   - Provider rating updated

---

## 📊 Monitoring and Debugging

### Firebase Emulator UI (http://localhost:4000)

The Emulator UI is your best friend for debugging:

#### 1. Authentication Tab
- **View All Users**: See all test accounts
- **Create Users**: Add new test users
- **Custom Claims**: Add admin, provider claims
- **Delete Users**: Clean up test data

#### 2. Firestore Tab
- **Browse Collections**: `users`, `providers`, `services`, `bookings`, `notifications`
- **View Documents**: Click any document to see its data
- **Edit Data**: Modify documents for testing
- **Delete Data**: Clean up test data
- **Export/Import**: Save/restore emulator data

#### 3. Storage Tab
- **View Uploaded Files**: Profile pictures, service images
- **Download Files**: Save files locally
- **Delete Files**: Clean up storage

#### 4. Functions Tab
- **View Function Logs**: See Cloud Function execution logs
- **Debug Triggers**: Monitor Firestore triggers

#### 5. Logs Tab
- **Real-time Logs**: All emulator logs in one place
- **Filter by Service**: Auth, Firestore, Storage, Functions

---

## 🔧 Configuration Files

### Customer App
- **Entry Point**: `apps/customer_app/lib/main_emulator.dart`
- **Config**: `kDemoMode = true`, `kUseEmulator = true`
- **Platform Detection**: Automatic (localhost for web, 10.0.2.2 for Android)

### Provider App
- **Entry Point**: `apps/provider_app/lib/main_emulator.dart`
- **Config**: `kDemoMode = true`, `kUseEmulator = true`
- **Platform Detection**: Automatic

### Admin Panel
- **Entry Point**: `apps/homigoadmin/src/app/page.tsx`
- **Config**: `apps/homigoadmin/.env.local`
- **Environment Variables**:
  ```
  NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true
  NEXT_PUBLIC_FIRESTORE_EMULATOR_HOST=127.0.0.1:8080
  NEXT_PUBLIC_AUTH_EMULATOR_HOST=127.0.0.1:9099
  NEXT_PUBLIC_STORAGE_EMULATOR_HOST=127.0.0.1:9199
  ```

### Firebase Emulator
- **Config**: `firebase.json` (root directory)
- **Ports**:
  - Auth: 9099
  - Firestore: 8080
  - Storage: 9199
  - Functions: 5001
  - UI: 4000

---

## 🐛 Troubleshooting

### Issue: Apps not connecting to emulator

**Symptoms**: Data not saving, authentication fails

**Solution**:
1. Check Firebase Emulator is running: http://localhost:4000
2. Verify emulator ports are not blocked
3. Check console logs in each app for connection errors
4. For Android emulator, verify it's using `10.0.2.2`

### Issue: Admin panel still in demo mode

**Symptoms**: Cannot login, shows "demo@homigo.com"

**Solution**:
1. Check `.env.local` exists in `apps/homigoadmin/`
2. Verify `NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true`
3. Restart admin panel: Stop and run `npm run dev` again
4. Clear browser cache and refresh

### Issue: Flutter apps show errors

**Symptoms**: Red screen, compilation errors

**Solution**:
1. Run `flutter pub get` in app directory
2. Check all Firebase packages are installed
3. Verify `main_emulator.dart` exists
4. Check console for specific error messages

### Issue: Notifications not working

**Symptoms**: Bookings created but no notifications

**Solution**:
1. Check `notifications` collection in Emulator UI
2. Verify Cloud Functions are deployed to emulator
3. Check Functions logs in Emulator UI
4. Ensure Firestore triggers are working

### Issue: Port already in use

**Symptoms**: "EADDRINUSE" error

**Solution**:
1. Stop all running processes
2. Change ports in `firebase.json`
3. Or kill process using the port:
   ```bash
   # Windows
   netstat -ano | findstr :4000
   taskkill /PID <PID> /F
   ```

---

## 💾 Data Persistence

### Keeping Emulator Data Between Runs

By default, emulator data is stored in memory and lost when you restart.

To persist data:

```bash
# First time: Start and export on exit
firebase emulators:start --project demo-homigo --export-on-exit=./emulator-data

# Subsequent runs: Import previous data
firebase emulators:start --project demo-homigo --import=./emulator-data --export-on-exit=./emulator-data
```

This creates an `emulator-data/` folder with:
- `auth_export/` - User accounts
- `firestore_export/` - Firestore data
- `storage_export/` - Uploaded files

---

## 🚀 Production Deployment (Future)

When ready to deploy to production Firebase:

### 1. Customer App
- Update `lib/main.dart` with production Firebase config
- Set `kDemoMode = false`
- Build: `flutter build web/apk/ios`

### 2. Provider App
- Update `lib/main.dart` with production Firebase config
- Set `kDemoMode = false`
- Build: `flutter build web/apk/ios`

### 3. Admin Panel
- Create `.env.production`:
  ```
  NEXT_PUBLIC_USE_FIREBASE_EMULATOR=false
  NEXT_PUBLIC_FIREBASE_API_KEY=<production-key>
  NEXT_PUBLIC_FIREBASE_PROJECT_ID=<production-project>
  # ... other production keys
  ```
- Build: `npm run build`
- Deploy: `firebase deploy`

---

## 📚 Additional Resources

- **Firebase Emulator Suite**: https://firebase.google.com/docs/emulator-suite
- **Flutter Firebase**: https://firebase.flutter.dev/
- **Next.js + Firebase**: https://firebase.google.com/docs/web/setup

---

## ✅ Verification Checklist

Before starting development, verify:

- [ ] Firebase Emulator running at http://localhost:4000
- [ ] Test users created (admin, provider, customer)
- [ ] Customer App launched with emulator badge visible
- [ ] Provider App launched with emulator badge visible
- [ ] Admin Panel accessible at http://localhost:3000
- [ ] Can login to Admin Panel with test credentials
- [ ] Customer App can save profile data
- [ ] Provider App can create services
- [ ] Admin Panel shows real data from Firestore
- [ ] Can create booking in Customer App
- [ ] Booking appears in Provider App
- [ ] Booking visible in Admin Panel
- [ ] All data persists in Emulator UI

---

## 🎉 You're Ready!

All three Homigo applications are now connected and working with:
- ✅ **Firebase Authentication** (real login system)
- ✅ **Cloud Firestore** (real-time database)
- ✅ **Cloud Storage** (file uploads)
- ✅ **Cloud Functions** (notifications & triggers)
- ✅ **Real-time sync** between all apps
- ✅ **Visual Emulator UI** for debugging

**Start developing**: Run `start-all.bat` and build amazing features! 🚀

---

**Need Help?** Check the troubleshooting section or refer to individual app documentation:
- `apps/customer_app/README.md`
- `apps/provider_app/README.md`
- `apps/homigoadmin/README.md`
