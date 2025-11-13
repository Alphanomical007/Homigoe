# Firebase Emulator Test Credentials

## Emulator Status
✅ **Firebase Emulator Suite Running**
- Project ID: `homigo-admin`
- Firestore: `localhost:8080`
- Auth: `localhost:9099`
- Emulator UI: `http://localhost:4000`

## Test Users (Password: `password123` for all)

### Customer Accounts
1. **Primary Customer**
   - Email: `customer001@example.com`
   - UID: `customer_001`
   - Role: `customer`
   - Bookings: 17 active bookings

2. **Other Customers**
   - `customer002@example.com` (customer_002)
   - `customer003@example.com` (customer_003)
   - `customer004@example.com` (customer_004)
   - `customer005@example.com` (customer_005)
   - `customer006@example.com` (customer_006)

### Provider Accounts
1. **Shuddhi Home Cleaners** (Primary)
   - Email: `hello@shuddhicleaners.in`
   - UID: `provider_001`
   - Role: `provider`
   - Services: Deep Cleaning, Regular Housekeeping
   - Rating: 4.7 ⭐
   - Jobs: 5 upcoming jobs

2. **Other Providers**
   - `provider002@example.com` - Plumbing services
   - `provider003@example.com` - Electrical services
   - `provider004@example.com` - Carpentry
   - `provider005@example.com` - Painting
   - `provider006@example.com` - AC Repair
   - `provider007@example.com` - Washing Machine Repair
   - `provider008@example.com` - Refrigerator Repair
   - `provider009@example.com` - General Pest Control
   - `provider010@example.com` - Termite Control
   - `provider011@example.com` - Rodent Control
   - `provider012@example.com` - Hair Services

### Admin Account
- Email: `admin@homigo.com`
- UID: `admin_001`
- Role: `admin`
- Custom Claims: Full admin permissions

## Firestore Collections Summary

### Service Categories (8 main categories, 19 subcategories)
1. **Home Cleaning** - Deep Cleaning, Regular Housekeeping
2. **Plumbing Services** - Repairs, Installation
3. **Electrical Services** - Installation, Repairs
4. **Carpentry & Furniture** - Furniture Services, Doors & Windows
5. **Painting Services** - Interior, Exterior
6. **Appliance Repair** - AC Repair, Washing Machine, Refrigerator
7. **Pest Control** - General Pest, Termite, Rodent
8. **Salon at Home** - Hair Services, Skin & Beauty, Mehendi & Makeup

### Data Statistics
- **Users**: 18 total (6 customers + 12 providers)
- **Services**: 14 active services
- **Bookings**: 81 bookings (25 completed, 17 in progress, 11 confirmed, 20 pending, 7 cancelled)
- **Providers**: 12 provider profiles with portfolios
- **Notifications**: 48 provider notifications
- **Disputes**: 3 active disputes
- **Dashboard Stats**: ₹53,542.5 total revenue

## App Testing

### Customer App ✅
**Status**: Successfully tested and working
- Categories loading: 7 main categories, 8 headings, 14 services
- Subcategory navigation: Working properly
- Real-time Firestore sync: Confirmed
- Location services: Functional
- Launch command: 
  ```
  cd apps/customer_app
  flutter run -t lib/main_emulator.dart
  ```

### Provider App 🔄
**Status**: Launched, requires manual login
- App started successfully
- Core functionality working (fetched 5 upcoming jobs)
- Requires sign-in with provider credentials
- Permission errors expected before login
- Launch command:
  ```
  cd apps/provider_app
  flutter run -t lib/main_emulator.dart
  ```

**To Test Provider App:**
1. Launch app with command above
2. Sign in with: `hello@shuddhicleaners.in` / `password123`
3. Verify dashboard displays:
   - 5 upcoming bookings
   - Provider profile with portfolio (5 work samples)
   - Earnings graph
   - Notification feed (48 notifications)

## Known Issues
- Firebase Messaging errors in emulator (expected - FCM not available in emulator)
- Permission denied errors before authentication (expected behavior)
- Firestore rules require proper role claims (provider/customer/admin)

## Next Steps
1. ✅ Enhanced service categories imported (8 categories with detailed info)
2. ⏳ Manual login test in provider app required
3. ⏳ Test provider earnings graph with real data
4. ⏳ UI polish (snackbars, banners, spacing)
5. ⏳ End-to-end QA: customer booking → provider accepts → notifications
