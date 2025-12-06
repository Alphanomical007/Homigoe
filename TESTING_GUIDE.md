# 🔧 Emulator Testing Guide - UPDATED

## ✅ Current Status (Dec 6, 2025)

### Firebase Emulators Running
- **Project ID**: `homigoe`
- **Firestore**: `localhost:8085`
- **Auth**: `localhost:9099`
- **Storage**: `localhost:9199`
- **Functions**: `localhost:5001`
- **Emulator UI**: http://localhost:4000

### Data Status
✅ **11 Auth users created** (customers, providers, admin)
✅ **Firestore data loaded** (services, orders, bookings, notifications)
✅ **All collections populated**

---

## 🔑 Test Credentials

**Default Password for ALL users**: `password123`

### 👥 Customer Accounts

| Email | UID | Name |
|-------|-----|------|
| `amit.sen@example.in` | customer_001 | Amit Sen |
| `priya.banerjee@example.in` | customer_002 | Priya Banerjee |
| `rahul.ghosh@example.in` | customer_003 | Rahul Ghosh |
| `sneha.mukherjee@example.in` | customer_004 | Sneha Mukherjee |
| `arjun.dutta@example.in` | customer_005 | Arjun Dutta |

### 🔧 Provider Accounts

| Email | UID | Business Name |
|-------|-----|---------------|
| `hello@shuddhicleaners.in` | provider_001 | Shuddhi Cleaners |
| `contact@jalsathiplumbing.in` | provider_002 | JalSathi Plumbing |
| `support@easternelectric.in` | provider_003 | Eastern Electric |
| `team@heritagepainters.in` | provider_004 | Heritage Painters |
| `service@metrofix.in` | provider_005 | MetroFix Services |

### 👑 Admin Account

| Email | UID | Claims |
|-------|-----|--------|
| `admin@homigo.in` | admin_001 | Full admin permissions |

---

## 🚨 IMPORTANT: Fixing "INVALID_REFRESH_TOKEN" Error

### Problem
Apps show `INVALID_REFRESH_TOKEN` errors because they have stale auth sessions from previous emulator runs.

### Solution: Force Fresh Login

#### Option 1: Clear App Data (Recommended)
```powershell
# If adb is available
adb shell pm clear com.example.customer_app
adb shell pm clear com.example.provider_app
```

#### Option 2: Manual Logout
1. Open the app
2. Navigate to Profile/Settings
3. Click **Logout**
4. Login again with test credentials above

#### Option 3: Uninstall & Reinstall
```powershell
flutter run --uninstall-only
flutter run
```

---

## 📱 Testing Steps

### 1. Customer App
```powershell
cd apps/customer_app
flutter run
```

**Login with**:
- Email: `amit.sen@example.in`
- Password: `password123`

**Expected**:
- ✅ Login successful
- ✅ Home page shows services
- ✅ Can browse categories
- ✅ Can view bookings

### 2. Provider App
```powershell
cd apps/provider_app
flutter run
```

**Login with**:
- Email: `contact@jalsathiplumbing.in`
- Password: `password123`

**Expected**:
- ✅ Login successful  
- ✅ Dashboard shows jobs
- ✅ Earnings chart displays data
- ✅ Can view job requests

**Known Issue**: 
- ⚠️ Bell icon (notifications) throws routing error - fix in progress

### 3. Admin Panel
```powershell
cd apps/homigoeadmin
npm run dev
```

**Access**: http://localhost:3001

**Login with**:
- Email: `admin@homigo.in`
- Password: `password123`

**Expected**:
- ✅ Login successful
- ✅ Dashboard loads with stats
- ✅ Can manage users/providers
- ✅ Can view all orders

---

## 🔍 Verifying Emulator Connection

### Check Running Services
```powershell
netstat -ano | findstr "8085 9099 9199 4000"
```

### View Emulator UI
Open browser: http://localhost:4000
- View Auth users
- Browse Firestore collections
- Check Storage files

### Test Firestore Connection
```powershell
cd firebase
node check-data-quick.js
```

### List Auth Users
```powershell
cd firebase
node list-auth-users.js
```

---

## ⚠️ Troubleshooting

### Issue: "No services showing in customer app"
**Cause**: INVALID_REFRESH_TOKEN error
**Fix**: Clear app data and login fresh (see above)

### Issue: "Cannot login to admin panel"
**Cause**: Stale session cookies
**Fix**: 
1. Open browser DevTools
2. Application → Clear Storage
3. Click "Clear site data"
4. Login again

### Issue: "Provider app notifications crash"
**Cause**: CupertinoTabView routing bug
**Fix**: In progress - avoid clicking bell icon for now

### Issue: "Lost connection to device"
**Fix**: 
```powershell
flutter run
# Press 'r' for hot reload
# Press 'R' for hot restart
```

---

## 📊 Data Available in Emulator

- ✅ **5 Services** (cleaning, plumbing, electrical, etc.)
- ✅ **8+ Orders/Bookings** (various statuses)
- ✅ **11 Auth Users** (customers, providers, admin)
- ✅ **Notifications** for providers
- ✅ **Provider stats** (earnings, jobs, ratings)

---

## 🔄 Reset Emulator Data

To start fresh:

```powershell
# Stop emulators
# Kill all java/node processes

# Clear saved data
cd firebase
Remove-Item -Recurse -Force saved

# Restart and re-import
firebase emulators:start --project homigoe --import saved --export-on-exit saved

# Re-create auth users
node create-auth-users.js
```

---

## ✅ Success Checklist

- [ ] Emulators running on correct ports
- [ ] Auth users created (11 total)
- [ ] Customer app connects and shows login
- [ ] Provider app connects and shows dashboard
- [ ] Admin panel connects to emulators
- [ ] Services visible in customer app
- [ ] Jobs visible in provider app
- [ ] Can create new bookings
- [ ] Data persists after restart

---

**Last Updated**: December 6, 2025, 10:15 PM IST
