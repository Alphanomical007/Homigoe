# 🔥 Running Homigoe Admin with Firebase Emulator

## 🎯 Quick Start (Easiest Method)

### Option 1: Automated Script (Recommended)

```powershell
cd apps\homigoeadmin
.\start-with-emulator.ps1
```

This script will:
- ✅ Check prerequisites
- ✅ Clear any blocking ports
- ✅ Build Firebase Functions
- ✅ Start Firebase Emulator
- ✅ Import seed data
- ✅ Start Admin Panel at http://localhost:3000

### Option 2: Quick Start (Manual Steps in 2 Terminals)

**Terminal 1 - Firebase Emulator:**
```powershell
cd firebase
firebase emulators:start --project demo-homigoe
```

**Terminal 2 - Admin Panel:**
```powershell
# Wait for emulator to start (15-20 seconds)
cd firebase
node import-seed-data.js

cd ..\apps\homigoeadmin
npm run dev
```

---

## 📊 What You Get

### Firebase Emulator Services
- **Emulator UI**: http://localhost:4000
  - View and manage all emulated services
  - Inspect Firestore data
  - Monitor function calls
  - View storage files

- **Firestore**: http://localhost:8080
  - Full database with seed data
  - 7 users (customers, providers, admin)
  - 3 provider profiles
  - 5 services
  - 4 orders
  - 1 dispute

- **Authentication**: http://localhost:9099
  - User authentication
  - Test login/signup

- **Storage**: http://localhost:9199
  - File uploads/downloads
  - Profile images
  - Service photos
  - Order attachments

- **Functions**: http://localhost:5001
  - 10+ API endpoints
  - Order management
  - Service queries
  - Provider management

### Admin Panel Features
- **Dashboard**: http://localhost:3000
  - Real-time statistics
  - Recent orders
  - Revenue charts
  - User activity

- **Orders Management**
  - View all orders
  - Update order status
  - Track payments
  - Handle disputes

- **Service Management**
  - Add/edit services
  - Set pricing
  - Manage categories
  - Upload images

- **Provider Management**
  - Verify providers
  - View ratings
  - Approve/reject applications
  - Monitor performance

- **User Management**
  - View customers
  - Manage accounts
  - Handle support tickets

---

## 🔧 Configuration

The admin panel is configured via `.env.local`:

```env
# Firebase Emulator Configuration
NEXT_PUBLIC_DEMO_MODE=false
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true

# Firebase Project Configuration
NEXT_PUBLIC_FIREBASE_PROJECT_ID=demo-homigoe

# Emulator Hosts
NEXT_PUBLIC_FIRESTORE_EMULATOR_HOST=localhost:8080
NEXT_PUBLIC_AUTH_EMULATOR_HOST=localhost:9099
NEXT_PUBLIC_STORAGE_EMULATOR_HOST=localhost:9199
NEXT_PUBLIC_FUNCTIONS_EMULATOR_HOST=localhost:5001
```

### Switch to Production

To use real Firebase (not emulator):

1. Update `.env.local`:
```env
NEXT_PUBLIC_DEMO_MODE=false
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=false

# Add your real Firebase config
NEXT_PUBLIC_FIREBASE_API_KEY=your-api-key
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your-project-id
# ... other real credentials
```

2. Remove emulator host variables

---

## 📦 Seed Data Details

### Users (7 total)

**Customers (3):**
- john.smith@example.com
- sarah.johnson@example.com
- mike.wilson@example.com

**Providers (3):**
- contact@cleanpro.com
- info@sparkleclean.com
- hello@handyhelpers.com

**Admin (1):**
- admin@homigoe.com

### Services (5 total)

1. **Standard House Cleaning** - $120
2. **Deep Cleaning Service** - $250
3. **Office Cleaning** - $180
4. **Plumbing Repair** - $95/hr
5. **Electrical Repairs** - $110/hr

### Orders (4 total)

- 1 Completed (with 5-star rating)
- 1 In-Progress
- 1 Confirmed (upcoming)
- 1 Cancelled

---

## 🧪 Testing the Integration

### 1. View Data in Emulator UI

Visit http://localhost:4000 and navigate to:
- **Firestore** tab → See all collections
- **Authentication** tab → View test users
- **Storage** tab → Browse uploaded files
- **Functions** tab → Monitor API calls

### 2. Test Admin Panel Features

1. **Dashboard**
   ```
   http://localhost:3000
   ```
   - Should show statistics from seed data
   - 7 total users
   - 4 orders
   - Revenue charts

2. **Orders Page**
   ```
   http://localhost:3000/orders
   ```
   - View 4 sample orders
   - Click to see order details
   - Try updating order status

3. **Services Page**
   ```
   http://localhost:3000/services
   ```
   - Browse 5 services
   - Try adding a new service
   - Upload service images to Storage

4. **Providers Page**
   ```
   http://localhost:3000/providers
   ```
   - View 3 provider profiles
   - See ratings and reviews
   - Check verification status

### 3. Test API Functions

Open browser console at http://localhost:3000 and try:

```javascript
// Get all services
const response = await fetch('http://localhost:5001/demo-homigoe/us-central1/getServices', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ data: { limit: 10 } })
});
const data = await response.json();
console.log('Services:', data);
```

### 4. Test File Upload

1. Go to Services page
2. Click "Add Service"
3. Upload an image
4. Check in Firebase Emulator UI → Storage tab
5. Image should appear in `/services/` bucket

---

## 🐛 Troubleshooting

### Emulator Won't Start

**Problem**: Ports already in use

**Solution**:
```powershell
# Kill blocking processes
npx kill-port 4000 5001 8080 9099 9199

# Or use the automated script which does this automatically
.\start-with-emulator.ps1
```

### Admin Panel Shows "Demo Mode"

**Problem**: Firebase not connecting

**Solution**: Check `.env.local`:
```env
NEXT_PUBLIC_DEMO_MODE=false  # Must be false
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true
```

Restart the dev server:
```powershell
npm run dev
```

### No Data Showing

**Problem**: Seed data not imported

**Solution**:
```powershell
cd firebase
node import-seed-data.js
```

Refresh admin panel.

### Functions Not Working

**Problem**: Functions not deployed to emulator

**Solution**:
```powershell
cd firebase\functions
npm install
npm run build

# Restart emulator
cd ..
firebase emulators:start --project demo-homigoe
```

### Storage Upload Fails

**Problem**: Storage emulator not connected

**Check**:
1. Emulator is running (http://localhost:9199)
2. `.env.local` has correct storage host
3. Browser console shows connection to emulator

---

## 📱 Connect Flutter Apps

Your Flutter apps (customer_app and provider_app) can also connect to the emulator:

```dart
// In main.dart, before runApp():
if (kDebugMode) {
  FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
  FirebaseStorage.instance.useStorageEmulator('localhost', 9199);
  FirebaseFunctions.instance.useFunctionsEmulator('localhost', 5001);
}
```

---

## 🚀 Deployment to Production

When ready to deploy:

### 1. Deploy Firebase Backend

```powershell
cd firebase
firebase use --add  # Select your real project
firebase deploy
```

### 2. Update Admin Panel Config

Update `.env.local` with production credentials:
```env
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=false
NEXT_PUBLIC_FIREBASE_API_KEY=your-production-key
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your-project-id
# ... other production config
```

### 3. Build and Deploy Admin Panel

```powershell
cd apps\homigoeadmin
npm run build
npm start  # Production server

# Or deploy to Vercel/Netlify
```

---

## 💡 Tips & Best Practices

### Development Workflow

1. **Always start emulator first**
   - Wait for it to fully start (15-20 seconds)
   - Check http://localhost:4000 to confirm

2. **Import seed data after emulator starts**
   - Run `node import-seed-data.js`
   - Verify data in Emulator UI

3. **Start admin panel last**
   - Run `npm run dev`
   - Should automatically connect to emulator

### Data Persistence

- **Emulator data is temporary** - Lost when you restart
- To persist: Use `firebase emulators:start --export-on-exit=./saved-data`
- To restore: Use `firebase emulators:start --import=./saved-data`

### Hot Reload

- Admin panel supports hot reload
- Changes to components update instantly
- No need to restart for code changes

---

## 📚 Additional Resources

- **Firebase Emulator Suite**: https://firebase.google.com/docs/emulator-suite
- **Next.js Documentation**: https://nextjs.org/docs
- **Firebase Web SDK**: https://firebase.google.com/docs/web/setup

---

## ✅ Success Checklist

Before considering setup complete:

- [ ] Firebase Emulator starts without errors
- [ ] Emulator UI accessible at http://localhost:4000
- [ ] Seed data imported successfully (7 users, 5 services, etc.)
- [ ] Admin panel starts at http://localhost:3000
- [ ] Dashboard shows statistics from seed data
- [ ] Can view orders, services, providers in admin panel
- [ ] Browser console shows "Connected to [Service] Emulator"
- [ ] Can upload files to Storage
- [ ] API functions work (test in browser console)

---

## 🎉 You're Ready!

Your complete Homigoe admin panel is now running with a fully functional Firebase backend!

- 🔥 Firebase Emulator with all services
- 📊 Admin panel with real-time data
- 🗄️ Complete database with seed data
- 📁 File storage system
- ⚡ Cloud Functions API

Start building and testing! 🚀
