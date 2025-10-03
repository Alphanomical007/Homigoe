# Testing Location Onboarding - Guide

## 🧪 Test Plan for LocationLoadingScreen Integration

**Date:** October 4, 2025  
**Feature:** Location onboarding as app entry point  
**Status:** Ready for testing

---

## 🎯 Test Objectives

1. Verify LocationLoadingScreen appears on app launch
2. Test location fetching process
3. Validate navigation to home after success
4. Test error handling (permissions, services disabled)
5. Test skip functionality
6. Verify state persistence in providers

---

## 📋 Pre-Test Checklist

### ✅ Code Changes Verified
- [x] `main.dart` - home set to LocationLoadingScreen
- [x] `main.dart` - '/home' route added for AppShell
- [x] `location_loading_screen.dart` - Navigation added after success
- [x] `location_loading_screen.dart` - Skip button navigates to home
- [x] Flutter analyze passed (0 errors)

### ✅ Environment Setup
- [ ] Device/Emulator running
- [ ] Location services enabled on device
- [ ] Internet connection available (for geocoding)
- [ ] App permissions cleared (for fresh test)

---

## 🧪 Test Cases

### Test Case 1: Happy Path - Successful Location Fetch

**Steps:**
1. Launch the app
2. **Expected:** LocationLoadingScreen appears with Lottie animation
3. **Expected:** Status shows "Fetching your location..."
4. Grant location permission when prompted
5. **Expected:** Status progresses through:
   - "Checking location services..."
   - "Requesting location permission..."
   - "Getting your coordinates..."
   - "Converting to address..."
   - "Location found!" ✅
6. **Expected:** After 800ms, app navigates to AppShell (Home)
7. **Expected:** No back button to loading screen

**Verification:**
```dart
// Check provider in any screen:
final address = ref.watch(currentAddressProvider);
print(address); // Should show full address
```

**Pass Criteria:**
- ✅ Loading screen appears first
- ✅ Animation plays smoothly
- ✅ All status messages appear in sequence
- ✅ Address is fetched and displayed
- ✅ Navigation to home is smooth
- ✅ Back button doesn't return to loading screen
- ✅ Address is accessible in provider

---

### Test Case 2: Permission Denied (First Time)

**Steps:**
1. Launch the app
2. **Expected:** LocationLoadingScreen appears
3. When permission dialog appears, click "Deny"
4. **Expected:** Error screen appears with:
   - ❌ Error icon
   - Message: "Permission denied. Please grant permission to continue."
   - Two buttons: "Retry" and "Continue without location"

**Test 2a: Retry After Deny**
5. Click "Retry"
6. Grant permission this time
7. **Expected:** Location fetch succeeds
8. **Expected:** Navigate to home with address

**Test 2b: Skip After Deny**
5. Click "Continue without location"
6. **Expected:** Navigate to home immediately
7. **Expected:** Address in provider = "Location not available"

**Pass Criteria:**
- ✅ Error state shows correct message
- ✅ Both buttons work correctly
- ✅ Retry restarts the fetch process
- ✅ Skip navigates without error

---

### Test Case 3: Location Services Disabled

**Setup:**
1. Disable location services in device settings
2. Launch the app

**Steps:**
3. **Expected:** Error screen appears with:
   - Message: "Location services are disabled..."
4. Click "Retry" (without enabling services)
5. **Expected:** Same error appears
6. Enable location services in device settings
7. Return to app, click "Retry"
8. **Expected:** Location fetch succeeds

**Pass Criteria:**
- ✅ Detects disabled services
- ✅ Shows appropriate error message
- ✅ Retry works after enabling services

---

### Test Case 4: Network Error (Geocoding Failure)

**Setup:**
1. Enable airplane mode or disable internet
2. Launch the app

**Steps:**
3. Grant location permission
4. **Expected:** GPS coordinates fetched (no network needed)
5. **Expected:** Geocoding fails
6. **Expected:** Error screen with appropriate message
7. Enable internet, click "Retry"
8. **Expected:** Address successfully geocoded

**Pass Criteria:**
- ✅ Handles geocoding failure gracefully
- ✅ Retry works after network restored

---

### Test Case 5: Skip Without Attempting Fetch

**Steps:**
1. Launch the app
2. **Expected:** LocationLoadingScreen appears
3. Immediately deny permission
4. Click "Continue without location"
5. **Expected:** Navigate to home
6. Navigate to a screen that uses location (e.g., Search)
7. **Expected:** Address shows "Location not available"

**Pass Criteria:**
- ✅ Can skip immediately
- ✅ App functions without location
- ✅ Provider contains fallback value

---

### Test Case 6: State Persistence

**Steps:**
1. Complete successful location fetch
2. Navigate to different tabs in AppShell
3. Check if address is available in each tab
4. **Expected:** Address persists across navigation

**Verification:**
```dart
// In any ConsumerWidget:
final address = ref.watch(currentAddressProvider);
// Should show same address everywhere
```

**Pass Criteria:**
- ✅ Address persists across tabs
- ✅ No re-fetching on tab changes
- ✅ Provider maintains state

---

### Test Case 7: Back Button Behavior

**Steps:**
1. Launch the app
2. Wait for location fetch to complete
3. App navigates to home
4. Press device back button
5. **Expected:** Shows exit dialog OR minimizes app
6. **Expected:** Does NOT return to LocationLoadingScreen

**Pass Criteria:**
- ✅ Back button doesn't return to loading screen
- ✅ Navigation stack is clean

---

### Test Case 8: Rapid Retry

**Steps:**
1. Launch the app
2. Deny permission
3. Click "Retry" multiple times rapidly
4. **Expected:** No crashes or duplicate requests
5. Grant permission
6. **Expected:** Fetch completes successfully

**Pass Criteria:**
- ✅ No crashes on rapid retry
- ✅ No duplicate location requests
- ✅ Proper loading state management

---

## 🔍 Manual Testing Checklist

### Visual Testing
- [ ] Lottie animation displays correctly
- [ ] Animation loops smoothly
- [ ] Status text updates are visible
- [ ] Error icon displays properly
- [ ] Buttons are sized correctly
- [ ] Text is readable on all screen sizes

### Functional Testing
- [ ] Permission dialog appears at correct time
- [ ] Location fetch works on first launch
- [ ] Geocoding converts coordinates to address
- [ ] Address format is correct (street, city, state, etc.)
- [ ] Navigation to home is smooth (no flicker)
- [ ] Back button behavior is correct

### Performance Testing
- [ ] App launches within acceptable time (< 3 seconds to loading screen)
- [ ] Location fetch completes within acceptable time (< 5 seconds typical)
- [ ] No memory leaks
- [ ] Smooth animation during fetch

### Error Handling Testing
- [ ] Permission denied handled gracefully
- [ ] Services disabled handled gracefully
- [ ] Network errors handled gracefully
- [ ] GPS timeout handled gracefully
- [ ] All error messages are user-friendly

---

## 🐛 Known Issues to Watch For

1. **Web Platform Limitations:**
   - Geocoding may not work on web (check browser console)
   - Permission prompt may differ by browser
   - GPS accuracy may be lower

2. **iOS Simulator:**
   - Simulator may use default location (Cupertino)
   - May need to set custom location in simulator

3. **Android Emulator:**
   - May need to manually set location via emulator controls
   - First launch may be slower

---

## 📊 Test Results Template

### Test Execution Log

| Test Case | Date | Tester | Device | Result | Notes |
|-----------|------|--------|--------|--------|-------|
| TC1: Happy Path | | | | ⬜ Pass / ⬜ Fail | |
| TC2a: Retry After Deny | | | | ⬜ Pass / ⬜ Fail | |
| TC2b: Skip After Deny | | | | ⬜ Pass / ⬜ Fail | |
| TC3: Services Disabled | | | | ⬜ Pass / ⬜ Fail | |
| TC4: Network Error | | | | ⬜ Pass / ⬜ Fail | |
| TC5: Skip Without Fetch | | | | ⬜ Pass / ⬜ Fail | |
| TC6: State Persistence | | | | ⬜ Pass / ⬜ Fail | |
| TC7: Back Button | | | | ⬜ Pass / ⬜ Fail | |
| TC8: Rapid Retry | | | | ⬜ Pass / ⬜ Fail | |

---

## 🚀 Testing Commands

### Run on Android Emulator
```powershell
cd apps/customer_app
flutter emulators --launch <emulator_id>
flutter run -d emulator-5554
```

### Run on Web (Edge)
```powershell
cd apps/customer_app
flutter run -d edge
```

### Run on Windows
```powershell
cd apps/customer_app
flutter run -d windows
```

### Check Logs
```powershell
# In VS Code Terminal while app is running
# Watch for these debug prints:
# ✅ Location fetched successfully: <address>
# 📍 Coordinates: <lat>, <long>
# ⚠️ User skipped location
# ❌ Location error: <error message>
```

---

## 📱 Device-Specific Testing

### Android
- [ ] Test on physical device
- [ ] Test on emulator
- [ ] Verify permissions in app settings
- [ ] Test with location services disabled
- [ ] Test in airplane mode

### iOS
- [ ] Test on physical device
- [ ] Test on simulator
- [ ] Verify Info.plist permissions
- [ ] Test with location services disabled

### Web
- [ ] Test on Chrome
- [ ] Test on Edge
- [ ] Test on Firefox
- [ ] Check browser location permission
- [ ] Verify HTTPS (required for geolocation API)

---

## ✅ Acceptance Criteria

The feature is ready for production when:

1. ✅ All 8 test cases pass
2. ✅ No crashes or errors during testing
3. ✅ User experience is smooth and intuitive
4. ✅ Error messages are clear and actionable
5. ✅ Navigation flow is clean (no back to loading screen)
6. ✅ State persists correctly in providers
7. ✅ Works on all target platforms (Android, iOS, Web)
8. ✅ Performance is acceptable (< 5 seconds typical fetch)

---

## 🔧 Debugging Tips

### If location doesn't load:
```dart
// Check these debug prints:
debugPrint('Location services enabled: $serviceEnabled');
debugPrint('Permission status: $permission');
debugPrint('Position: ${position.latitude}, ${position.longitude}');
```

### If navigation doesn't work:
```dart
// Verify route is registered:
print(MaterialApp.routes); // Should include '/home'

// Check if context is mounted:
if (mounted) {
  Navigator.of(context).pushReplacementNamed('/home');
}
```

### If provider doesn't update:
```dart
// Verify provider value:
final address = ref.read(currentAddressProvider);
print('Provider value: $address');
```

---

## 📚 Related Files

- `lib/main.dart` - App entry point
- `lib/features/location/presentation/pages/location_loading_screen.dart` - Loading screen
- `lib/shared/providers/location_provider.dart` - State providers
- `assets/animations/location_pin.json` - Lottie animation

---

**Created:** October 4, 2025  
**Last Updated:** October 4, 2025  
**Status:** Ready for Testing 🧪
