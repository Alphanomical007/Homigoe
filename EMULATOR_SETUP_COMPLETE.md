# 🚀 Homigo Development Environment Setup Complete!

## ✅ What Was Setup

### 1. Firebase Emulator Configuration
Created `firebase.json` with emulator configuration for:
- **Firestore** (port 8080)
- **Authentication** (port 9099)
- **Storage** (port 9199)
- **Functions** (port 5001)
- **Emulator UI** (port 4000)

### 2. Flutter App with Emulator Support
Created `apps/customer_app/lib/main_emulator.dart` with:
- ✅ Firebase Emulator connection (auto-detects platform)
- ✅ Platform-specific host configuration:
  - Web: `localhost`
  - Android Emulator: `10.0.2.2`
  - iOS Simulator: `localhost`
- ✅ Visual "EMULATOR" badge on app
- ✅ Automatic emulator detection and connection

### 3. Startup Scripts
Created multiple startup options:
- **`start-all.bat`** - Simple batch script (RECOMMENDED)
- **`start-all.ps1`** - PowerShell alternative
- **`start-emulator-dev.ps1`** - Full-featured script

## 🎯 How to Run

### Quick Start (Recommended)
```bash
# From project root
.\start-all.bat
```

This will open 3 separate terminal windows:
1. **Firebase Emulator** - Backend services
2. **Flutter Customer App** - Mobile app in Chrome
3. **Admin Panel** - Next.js web app

### Manual Start (If you prefer step-by-step)

**Terminal 1 - Firebase Emulator:**
```bash
firebase emulators:start --project demo-homigo
```

**Terminal 2 - Flutter App:**
```bash
cd apps/customer_app
flutter run -d chrome -t lib/main_emulator.dart
```

**Terminal 3 - Admin Panel:**
```bash
cd apps/homigoadmin
npm run dev
```

## 🌐 Access Points

| Service | URL | Description |
|---------|-----|-------------|
| **Firebase Emulator UI** | http://localhost:4000 | View/manage emulator data |
| **Firestore Emulator** | http://localhost:8080 | Database |
| **Auth Emulator** | http://localhost:9099 | Authentication |
| **Storage Emulator** | http://localhost:9199 | File storage |
| **Functions Emulator** | http://localhost:5001 | Cloud functions |
| **Admin Panel** | http://localhost:3000 | Admin dashboard |
| **Flutter App** | Auto-opens in Chrome | Customer app |

## 🔗 Emulator Connection Verified

### Flutter App (`main_emulator.dart`)
```dart
const bool kUseEmulator = true;  // ✅ Enabled

// Connects to:
- Firestore: localhost:8080 (10.0.2.2:8080 on Android)
- Auth: localhost:9099
- Storage: localhost:9199
```

### Admin Panel (Environment Variables)
```env
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true
NEXT_PUBLIC_FIRESTORE_EMULATOR_HOST=127.0.0.1:8080
NEXT_PUBLIC_AUTH_EMULATOR_HOST=127.0.0.1:9099
NEXT_PUBLIC_STORAGE_EMULATOR_HOST=127.0.0.1:9199
```

## 🎨 Visual Indicators

### Flutter App
- **Orange "EMULATOR" badge** appears in top-right corner
- **Title shows**: "Homigo (Emulator)"
- Console logs emulator connection status

### Admin Panel
- Can be configured to show emulator status
- All Firebase operations use local emulator

## 📱 Testing with Android Emulator

If you want to use Android emulator instead of web:

1. **Launch Android Emulator:**
   ```bash
   flutter emulators
   flutter emulators --launch <emulator-name>
   ```

2. **Run Flutter App:**
   ```bash
   cd apps/customer_app
   flutter run -t lib/main_emulator.dart
   ```
   (It will auto-detect Android emulator and use `10.0.2.2` as host)

## 🔥 Firebase Emulator Features

- **Data Persistence**: Emulator data is stored locally
- **Reset Data**: Stop emulator and restart to clear
- **Import/Export**: Use Firebase CLI to import seed data
- **Real-time Updates**: Changes reflect immediately across all apps

## 🛑 Stopping Services

### If using start-all.bat:
- Close each terminal window individually
- Or press Ctrl+C in each window

### Quick Kill All:
```bash
# Stop all processes on emulator ports
Get-Process | Where-Object {$_.MainWindowTitle -like "*Firebase*" -or $_.MainWindowTitle -like "*Flutter*" -or $_.MainWindowTitle -like "*Admin*"} | Stop-Process
```

## 💡 Development Tips

1. **Hot Reload**: Press `r` in Flutter terminal for hot reload
2. **Hot Restart**: Press `R` in Flutter terminal for hot restart
3. **View Emulator Data**: Go to http://localhost:4000
4. **Clear Firestore**: Use Emulator UI to delete collections
5. **Test Auth**: Use Emulator UI to add test users

## 🐛 Troubleshooting

### Issue: "Port already in use"
**Solution**: Kill existing processes:
```bash
# Find process on port (e.g., 8080)
netstat -ano | findstr :8080
# Kill process by PID
taskkill /PID <pid> /F
```

### Issue: "Flutter can't connect to emulator"
**Solution**: Check emulator is running at http://localhost:4000

### Issue: "Admin panel can't find Firestore"
**Solution**: Verify emulator environment variables are set

## ✅ Current Status

- ✅ **Firebase Emulator**: Configured and ready
- ✅ **Flutter App**: Emulator-enabled version created
- ✅ **Admin Panel**: Has emulator startup script
- ✅ **Startup Scripts**: 3 options created
- ✅ **Documentation**: Complete guide created

## 🎉 You're Ready to Develop!

All services are now connected to the Firebase Emulator. Any changes you make in:
- Flutter app
- Admin panel
- Firebase Emulator UI

Will sync across all connected applications in real-time!

---

**Last Updated**: October 27, 2025
**Environment**: Windows with PowerShell
**Project**: Homigo - Service Booking Platform
