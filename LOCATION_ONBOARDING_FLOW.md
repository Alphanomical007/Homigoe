# Location Onboarding Flow - Visual Guide

## 🎬 Complete User Journey

```
┌──────────────────────────────────────────────────────────────┐
│                    APP LAUNCH                                 │
│                         ↓                                     │
│              LocationLoadingScreen                            │
│  ┌─────────────────────────────────────────────────────┐    │
│  │  🎨 Lottie Animation (bouncing pin)                 │    │
│  │  📝 "Fetching your location..."                     │    │
│  │  ⚪ Loading indicator                                │    │
│  └─────────────────────────────────────────────────────┘    │
│                         ↓                                     │
│              Location Fetch Process                           │
│  ┌─────────────────────────────────────────────────────┐    │
│  │  1️⃣  Check location services                        │    │
│  │  2️⃣  Request permissions                            │    │
│  │  3️⃣  Get GPS coordinates                            │    │
│  │  4️⃣  Convert to address (geocoding)                 │    │
│  │  5️⃣  Store in currentAddressProvider                │    │
│  │  6️⃣  Show "Location found!" ✅                       │    │
│  └─────────────────────────────────────────────────────┘    │
│                         ↓                                     │
│              Wait 800ms (smooth UX)                           │
│                         ↓                                     │
│   Navigator.of(context).pushReplacementNamed('/home')        │
│                         ↓                                     │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              AppShell (Main App)                     │    │
│  │  🏠 Home Tab                                         │    │
│  │  🔍 Search Tab                                       │    │
│  │  📖 Bookings Tab                                     │    │
│  │  👤 Profile Tab                                      │    │
│  └─────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────┘
```

## ❌ Error Handling Flow

```
┌──────────────────────────────────────────────────────────────┐
│              LocationLoadingScreen                            │
│  ┌─────────────────────────────────────────────────────┐    │
│  │  🎨 Lottie Animation                                 │    │
│  │  📝 "Checking location services..."                 │    │
│  └─────────────────────────────────────────────────────┘    │
│                         ↓                                     │
│              ERROR OCCURS                                     │
│  ┌─────────────────────────────────────────────────────┐    │
│  │  ❌ Error Icon                                       │    │
│  │  📝 "Permission denied" / "Services disabled"       │    │
│  │                                                       │    │
│  │  [ 🔄 Retry ]     [ ⏭️ Continue without location ]  │    │
│  └─────────────────────────────────────────────────────┘    │
│           ↓                              ↓                    │
│      Retry Fetch              Navigate to Home               │
│           ↓                              ↓                    │
│    (Back to step 1)            currentAddressProvider =      │
│                                "Location not available"       │
│                                         ↓                     │
│                                    AppShell                   │
└──────────────────────────────────────────────────────────────┘
```

## 🎯 State Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    App State Management                      │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  📦 currentAddressProvider (StateProvider<String>)           │
│  ├─ Initial: ""                                              │
│  ├─ Success: "123 Main St, City, State, ZIP, Country"       │
│  └─ Skipped: "Location not available"                        │
│                                                               │
│  📦 locationErrorProvider (StateProvider<String?>)           │
│  ├─ Initial: null                                            │
│  ├─ Error: "Permission denied. Please grant..."             │
│  └─ Success: null                                            │
│                                                               │
│  📦 locationLoadingProvider (StateProvider<bool>)            │
│  ├─ Initial: false                                           │
│  ├─ Fetching: true                                           │
│  └─ Complete: false                                          │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## 🗺️ Navigation Stack

### Before Location Fetch
```
┌─────────────────────┐
│ LocationLoadingScreen│  ← Current
└─────────────────────┘
```

### After Successful Fetch (pushReplacementNamed)
```
┌─────────────────────┐
│      AppShell       │  ← Current (Home Tab)
└─────────────────────┘

✅ LocationLoadingScreen removed from stack
✅ Back button returns to device home, not loading screen
```

## ⏱️ Timeline

```
0ms     ┌──────────────────────────────────────┐
        │  App Launch                          │
        └──────────────────────────────────────┘
        ↓
100ms   ┌──────────────────────────────────────┐
        │  LocationLoadingScreen mounted       │
        │  initState() → _fetchLocation()      │
        └──────────────────────────────────────┘
        ↓
200ms   ┌──────────────────────────────────────┐
        │  "Checking location services..."     │
        └──────────────────────────────────────┘
        ↓
500ms   ┌──────────────────────────────────────┐
        │  "Requesting location permission..."  │
        │  (User sees permission dialog)        │
        └──────────────────────────────────────┘
        ↓
1000ms  ┌──────────────────────────────────────┐
        │  "Getting your coordinates..."       │
        │  (GPS fixing position)                │
        └──────────────────────────────────────┘
        ↓
2500ms  ┌──────────────────────────────────────┐
        │  "Converting to address..."          │
        │  (Geocoding API call)                 │
        └──────────────────────────────────────┘
        ↓
3500ms  ┌──────────────────────────────────────┐
        │  "Location found!" ✅                 │
        │  Address stored in provider           │
        └──────────────────────────────────────┘
        ↓
4300ms  ┌──────────────────────────────────────┐
        │  Navigate to home                    │
        │  (800ms delay for UX)                 │
        └──────────────────────────────────────┘
        ↓
4400ms  ┌──────────────────────────────────────┐
        │  AppShell rendered                   │
        │  User can use app                     │
        └──────────────────────────────────────┘
```

**Total Time:** ~4.4 seconds (typical scenario)

## 📱 Screen States

### Loading State
```
┌─────────────────────────────┐
│                             │
│      🗺️                      │
│   (Lottie Animation)        │
│   Bouncing location pin     │
│                             │
│  Fetching your location...  │
│                             │
│         ⚪                   │
│   (Circular Progress)       │
│                             │
└─────────────────────────────┘
```

### Success State (800ms)
```
┌─────────────────────────────┐
│                             │
│      🗺️                      │
│   (Lottie Animation)        │
│                             │
│    Location found! ✅       │
│                             │
│  (Navigating to home...)    │
│                             │
└─────────────────────────────┘
```

### Error State
```
┌─────────────────────────────┐
│                             │
│      ❌                      │
│   (Error Icon)              │
│                             │
│  Permission denied. Please  │
│  grant permission to        │
│  continue.                  │
│                             │
│   ┌─────────┐  ┌─────────┐ │
│   │ 🔄 Retry│  │⏭️ Skip  │ │
│   └─────────┘  └─────────┘ │
│                             │
└─────────────────────────────┘
```

## 🔗 Integration Points

### Access Location Anywhere
```dart
// In any screen (ConsumerWidget):
import 'package:customer_app/shared/providers/location_provider.dart';

final address = ref.watch(currentAddressProvider);
// Use: "123 Main St, City..." or "Location not available"
```

### Update Location Later
```dart
// Navigate back to location screen:
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => LocationLoadingScreen(),
  ),
);
```

### Check if Location Available
```dart
final address = ref.watch(currentAddressProvider);
if (address.isEmpty || address == 'Location not available') {
  // Prompt user to set location
} else {
  // Use location for filtering, etc.
}
```

## 🎨 Design Tokens

| Element | Value | Description |
|---------|-------|-------------|
| Animation | `location_pin.json` | Custom Lottie (2s loop) |
| Primary Color | `#2196F3` | Blue theme |
| Success Icon | `✅` | Green checkmark |
| Error Icon | `❌` | Red error |
| Retry Icon | `🔄` | Refresh/retry |
| Skip Icon | `⏭️` | Forward/skip |
| Delay | `800ms` | Success message duration |
| Animation Duration | `2000ms` | Lottie loop |

## 🚦 Status Indicators

| Status | Message | UI State |
|--------|---------|----------|
| Init | "Fetching your location..." | Loading |
| Services Check | "Checking location services..." | Loading |
| Permission | "Requesting location permission..." | Loading + Dialog |
| GPS Fix | "Getting your coordinates..." | Loading |
| Geocoding | "Converting to address..." | Loading |
| Success | "Location found!" ✅ | Success (800ms) |
| Error | Custom error message | Error + Buttons |

---

**Created:** October 4, 2025  
**Purpose:** Visual reference for location onboarding flow  
**Status:** Production Ready 🚀
