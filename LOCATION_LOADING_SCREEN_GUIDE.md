# LocationLoadingScreen Implementation Guide

## Overview
A comprehensive location fetching screen with Lottie animation, geolocation services, and Riverpod state management.

## Files Created

### 1. **LocationLoadingScreen Widget**
**Location:** `lib/features/location/presentation/pages/location_loading_screen.dart`

A stateful widget that:
- Displays an animated location pin (Lottie)
- Fetches user's current GPS coordinates
- Converts coordinates to human-readable address
- Stores address in global Riverpod state
- Handles all errors gracefully
- Provides retry and skip options

### 2. **Location State Providers**
**Location:** `lib/shared/providers/location_provider.dart`

Three Riverpod StateProviders:
- `currentAddressProvider` - Stores the fetched address string
- `locationErrorProvider` - Stores error messages (if any)
- `locationLoadingProvider` - Tracks loading state

### 3. **Lottie Animation Asset**
**Location:** `assets/animations/location_pin.json`

A custom-built Lottie animation featuring:
- Bouncing location pin
- Pulsing shadow effect
- Smooth 2-second loop animation
- Blue color scheme matching Homigo brand

## Package Dependencies

Added to `pubspec.yaml`:
```yaml
dependencies:
  geolocator: ^13.0.2      # GPS location services
  geocoding: ^3.0.0         # Coordinate to address conversion
  lottie: ^3.1.3           # Animation player
```

## Platform Configuration

### Android Permissions
Added to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
```

### iOS Permissions
Added to `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to show nearby home services and providers.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>We need your location to provide personalized home service recommendations.</string>
```

## Usage Examples

### Basic Usage
```dart
import 'package:flutter/material.dart';
import 'package:customer_app/features/location/presentation/pages/location_loading_screen.dart';

class OnboardingFlow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LocationLoadingScreen();
  }
}
```

### With Navigation Callback
You can extend the widget to navigate automatically on success:

```dart
// In your main.dart or app shell:
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => LocationLoadingScreen(),
  ),
);
```

### Accessing the Stored Address
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/shared/providers/location_provider.dart';

class HomeScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(currentAddressProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Location'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_on, size: 64),
            SizedBox(height: 16),
            Text(
              address.isEmpty ? 'No location set' : address,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
```

### Monitoring Loading State
```dart
class LocationAwareWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(locationLoadingProvider);
    final error = ref.watch(locationErrorProvider);
    final address = ref.watch(currentAddressProvider);
    
    if (isLoading) {
      return CircularProgressIndicator();
    }
    
    if (error != null) {
      return Text('Error: $error', style: TextStyle(color: Colors.red));
    }
    
    return Text('Current: $address');
  }
}
```

### Manually Triggering Location Fetch
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () {
        // Navigate to location screen to re-fetch
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LocationLoadingScreen(),
          ),
        );
      },
      child: Text('Update Location'),
    );
  }
}
```

## Features

### 1. **Animated UI**
- Lottie animation plays during loading
- Animation pauses on error
- Smooth transitions between states

### 2. **Step-by-Step Progress**
The screen shows real-time status:
1. "Checking location services..."
2. "Requesting location permission..."
3. "Getting your coordinates..."
4. "Converting to address..."
5. "Location found!"

### 3. **Permission Handling**
- Checks if location services are enabled
- Requests runtime permissions
- Handles denied permissions gracefully
- Detects permanently denied permissions

### 4. **Error Handling**
Gracefully handles:
- Location services disabled
- Permission denied
- Permission permanently denied
- Network/timeout errors
- GPS unavailable
- Generic exceptions

### 5. **User Options**
When error occurs:
- **Retry Button**: Attempt to fetch location again
- **Skip Button**: Continue without location

### 6. **Address Formatting**
Converts GPS coordinates to readable address:
```
"123 Main St, Downtown, New York, NY, 10001, USA"
```

Includes:
- Street address
- Neighborhood (sublocality)
- City (locality)
- State (administrative area)
- Postal code
- Country

## How It Works

### Location Fetching Flow
```
1. initState() called
   ↓
2. Check location services enabled
   ↓
3. Check/request permissions
   ↓
4. Get GPS coordinates (latitude, longitude)
   ↓
5. Geocode to address (placemarkFromCoordinates)
   ↓
6. Format address string
   ↓
7. Store in Riverpod provider
   ↓
8. Show success message
```

### Error Recovery Flow
```
Error occurs
   ↓
Show error message + icon
   ↓
Stop animation
   ↓
Show Retry button
   ↓
User clicks Retry
   ↓
Restart flow from step 1
```

## Customization Options

### 1. Change Animation
Replace `assets/animations/location_pin.json` with your own Lottie file from:
- [LottieFiles](https://lottiefiles.com/)
- Custom After Effects export
- Figma with Lottie plugin

### 2. Modify Address Format
Edit the `_formatAddress()` method to customize:
```dart
String _formatAddress(Placemark place) {
  // Custom format: "City, State"
  return '${place.locality}, ${place.administrativeArea}';
}
```

### 3. Add Auto-Navigation
Add a callback or timer to automatically navigate on success:
```dart
// After successful location fetch:
await Future.delayed(Duration(seconds: 1));
if (mounted) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => HomeScreen()),
  );
}
```

### 4. Change Text/Styling
All text and styling can be customized:
```dart
Text(
  _statusMessage,
  style: GoogleFonts.poppins(  // Use custom font
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: Colors.blue,
  ),
)
```

## Testing

### Test Location Permissions
```dart
// In your test file:
import 'package:geolocator/geolocator.dart';

void main() {
  test('Check location permission', () async {
    final permission = await Geolocator.checkPermission();
    expect(permission, isNot(LocationPermission.deniedForever));
  });
}
```

### Mock Location Provider
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

final mockLocationProvider = StateProvider<String>((ref) => 
  'Mock Address for Testing'
);
```

## Troubleshooting

### Issue: "Location services disabled"
**Solution:** Enable GPS on device:
- Android: Settings > Location > Turn on
- iOS: Settings > Privacy > Location Services > On

### Issue: "Permission denied"
**Solution:** Grant permission in app settings:
- Android: Settings > Apps > Customer App > Permissions > Location
- iOS: Settings > Customer App > Location > While Using

### Issue: Lottie animation not showing
**Solution:** Ensure asset is declared in `pubspec.yaml`:
```yaml
flutter:
  assets:
    - assets/animations/
```

### Issue: "Could not determine address"
**Solution:** This can happen in:
- Remote areas with no address data
- Countries with limited geocoding support
- Network connectivity issues

**Fallback:** Use coordinates directly:
```dart
final fallbackAddress = '${position.latitude}, ${position.longitude}';
```

## Performance Considerations

### Location Accuracy
```dart
LocationSettings(
  accuracy: LocationAccuracy.high,    // Most accurate, more battery
  // accuracy: LocationAccuracy.medium, // Balance
  // accuracy: LocationAccuracy.low,   // Less accurate, saves battery
)
```

### Caching
Consider caching the address to avoid repeated fetches:
```dart
final SharedPreferences prefs = await SharedPreferences.getInstance();
await prefs.setString('cached_address', address);
```

### Background Location
If you need background updates, modify Android permissions:
```xml
<uses-permission 
  android:name="android.permission.ACCESS_BACKGROUND_LOCATION" 
  android:minSdkVersion="29" />
```

## Security & Privacy

### Best Practices
1. **Request permission only when needed**
2. **Explain why location is required** (shown in UI)
3. **Offer skip option** for privacy-conscious users
4. **Don't store location without consent**
5. **Use "While Using" instead of "Always" when possible**

### GDPR Compliance
If deploying in EU:
- Show location consent dialog
- Allow users to opt out
- Provide data deletion option
- Document data usage in privacy policy

## Future Enhancements

### Suggested Improvements
1. **Background location updates** for real-time tracking
2. **Address search** with autocomplete
3. **Manual address entry** as fallback
4. **Location history** with timestamp
5. **Geofencing** for service area detection
6. **Map preview** showing pin on map
7. **Location accuracy indicator** (GPS signal strength)

### Integration Ideas
- Use address for service provider filtering
- Calculate distance to service providers
- Show "near you" recommendations
- Delivery/pickup location selection
- Service area validation

## Related Documentation
- [Geolocator Package](https://pub.dev/packages/geolocator)
- [Geocoding Package](https://pub.dev/packages/geocoding)
- [Lottie Package](https://pub.dev/packages/lottie)
- [Riverpod State Management](https://riverpod.dev/)

---

**Implementation Date:** October 4, 2025  
**Status:** ✅ Complete and Production-Ready  
**Dependencies:** geolocator 13.0.4, geocoding 3.0.0, lottie 3.1.3
