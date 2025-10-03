# LocationLoadingScreen - Quick Reference

## 🚀 Quick Start

### Import and Use
```dart
import 'package:customer_app/features/location/presentation/pages/location_loading_screen.dart';

// Navigate to screen
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => LocationLoadingScreen()),
);
```

### Access Address
```dart
import 'package:customer_app/shared/providers/location_provider.dart';

// In any ConsumerWidget
final address = ref.watch(currentAddressProvider);
```

## 📁 File Locations

```
lib/
├── features/
│   └── location/
│       └── presentation/
│           └── pages/
│               └── location_loading_screen.dart  ← Main widget
├── shared/
│   └── providers/
│       └── location_provider.dart  ← State providers
└── demo/
    └── location_demo_page.dart  ← Example usage

assets/
└── animations/
    └── location_pin.json  ← Lottie animation
```

## 🎯 Three Simple Steps

1. **Navigate to screen:**
   ```dart
   Navigator.push(context, MaterialPageRoute(
     builder: (context) => LocationLoadingScreen(),
   ));
   ```

2. **Screen fetches location automatically** (in `initState`)

3. **Access address anywhere:**
   ```dart
   final address = ref.watch(currentAddressProvider);
   ```

## 🔧 Providers

| Provider | Type | Purpose |
|----------|------|---------|
| `currentAddressProvider` | `StateProvider<String>` | Stores fetched address |
| `locationErrorProvider` | `StateProvider<String?>` | Stores error message |
| `locationLoadingProvider` | `StateProvider<bool>` | Tracks loading state |

## 📦 Dependencies

```yaml
geolocator: ^13.0.2   # GPS
geocoding: ^3.0.0     # Address conversion
lottie: ^3.1.3       # Animation
```

## ⚙️ Configuration

### Android
`android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

### iOS
`ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to show nearby services.</string>
```

## 🎨 Features

- ✅ Lottie animation
- ✅ Auto-fetches on load
- ✅ Permission handling
- ✅ Error handling
- ✅ Retry button
- ✅ Skip option
- ✅ Global state

## 🔍 Common Tasks

### Check if location is set
```dart
final address = ref.watch(currentAddressProvider);
if (address.isEmpty) {
  // No location
}
```

### Check for errors
```dart
final error = ref.watch(locationErrorProvider);
if (error != null) {
  // Handle error
}
```

### Clear location
```dart
ref.read(currentAddressProvider.notifier).state = '';
```

### Check loading state
```dart
final isLoading = ref.watch(locationLoadingProvider);
```

## 📚 Full Documentation

- **Implementation Guide:** `LOCATION_LOADING_SCREEN_GUIDE.md`
- **Summary:** `LOCATION_LOADING_SCREEN_SUMMARY.md`
- **Demo:** `lib/demo/location_demo_page.dart`

## ✅ Status

- **Packages:** Installed ✅
- **Platform config:** Done ✅
- **Analysis:** No errors ✅
- **Ready:** Production ✅

---

**Created:** October 4, 2025  
**Version:** 1.0.0
