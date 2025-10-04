# Homigo Customer App - Complete Overhaul

## Overview
This document tracks the comprehensive redesign of the Homigo customer app, transforming it into a modern, engaging service discovery platform.

## Phase 1: HomePage Overhaul ✅ COMPLETED

### Implemented Features

#### 1. Rich Service Discovery Hub
- **Location Header**: Displays user's city (e.g., "Kolkata") with location pin icon
- **Professional Search Bar**: Pill-shaped, tappable search bar with shadow and hint text
- **Service Grid**: 2-column grid layout with professional cards
- **Promotional Banners**: Horizontal PageView carousel with indicators

#### 2. New Models Created
- **ServiceCategory** (`lib/features/home/domain/models/service_category.dart`)
  - Supports Firestore integration
  - Contains: id, name, description, imageUrl, icon, gradient, displayOrder, isPopular
  - Includes demo data for 8 services (cleaning, AC, plumbing, electrical, painting, carpentry, furniture, laundry)

- **PromotionalBanner** (`lib/features/home/domain/models/promotional_banner.dart`)
  - Firestore-ready model
  - Contains: title, subtitle, imageUrl, actionUrl, actionType, displayOrder, isActive, date range
  - Includes 3 demo banners (50% off cleaning, AC servicing, referral program)

#### 3. New Widgets Created
- **ServiceCategoryCard** (`lib/features/home/presentation/widgets/service_category_card.dart`)
  - High-quality image display with CachedNetworkImage
  - Gradient overlay for readability
  - "Popular" badge for trending services
  - Service name, description, and arrow indicator
  - Shadow and rounded corners for depth

- **PromotionalBannerCard** (`lib/features/home/presentation/widgets/promotional_banner_card.dart`)
  - Full-width banner with image background
  - Dark gradient overlay
  - Title, subtitle, and "Explore" CTA button
  - Tap handling for different action types

#### 4. Enhanced HomePage
- **New Implementation**: `lib/features/home/presentation/pages/home_page_v2.dart`
- **Features**:
  - Pinned location header with profile icon
  - Hero-animated search bar
  - Auto-scrolling promotional carousel with dot indicators
  - "Services Near You" section header with city name
  - 2-column service grid (8 services)
  - Responsive padding and spacing
  - Haptic feedback on interactions
  - Service detail page navigation

#### 5. Service Images
All services use Unsplash placeholder images:
- **Home Cleaning**: Modern cleaning workspace
- **AC Repair**: Air conditioning unit
- **Plumbing**: Plumbing tools and pipes
- **Electrical**: Electrical work/tools
- **Painting**: Painting supplies
- **Carpentry**: Woodworking setup
- **Furniture**: Modern furniture
- **Laundry**: Laundry equipment

### Integration Points
- Uses existing `LocationHeader` widget
- Integrates with existing `ProfilePage`
- Connects to existing `SearchScreen`
- Links to existing `ServiceDetailPage`
- Uses `HomigoHaptics` for feedback

### To Activate Phase 1
Replace the import in your main navigation file:
```dart
// Old
import 'package:customer_app/features/home/presentation/pages/home_page.dart';

// New
import 'package:customer_app/features/home/presentation/pages/home_page_v2.dart';
```

---

## Phase 2: Service Detail & Cart Flow 🚧 IN PROGRESS

### Planned Features

#### 1. Enhanced ServiceDetailPage
- Service title with rating/booking count
- List of selectable sub-services with:
  - Title, price, description
  - "Add" button for each item
- Image gallery
- Provider information
- Service features list

#### 2. Floating Cart Button
- `ExtendedFloatingActionButton` in bottom-right
- Shows: Cart icon, item count, total price
- Example: "View Cart (2) • ₹899"
- Animated entry when first item added
- Managed by `CartProvider` (Riverpod)

#### 3. Cart Models
- **CartItem**: Service ID, name, price, quantity
- **Cart**: List of items, total calculation
- **CartProvider**: State management

#### 4. CartScreen
- Full item list with quantities
- Price breakdown:
  - Subtotal
  - Taxes
  - Service charges
  - Total
- "Proceed to Book" button → Booking flow

### Files to Create
- `lib/features/cart/domain/models/cart_item.dart`
- `lib/features/cart/domain/models/cart.dart`
- `lib/features/cart/application/cart_provider.dart`
- `lib/features/cart/presentation/widgets/floating_cart_button.dart`
- `lib/features/cart/presentation/pages/cart_screen.dart`
- `lib/features/services/domain/models/sub_service.dart`
- Update `lib/features/services/presentation/pages/service_detail_page.dart`

---

## Phase 3: Bookings Redesign 📋 PLANNED

### Planned Features

#### 1. Redesigned MyBookingsScreen
- Tab bar: "Upcoming" / "Past"
- Enhanced booking cards showing:
  - Service name with icon
  - Provider photo, name, rating
  - Date/time in readable format
  - Status badge
  - Action buttons: "Reschedule", "Need Help?"
  - Quick call button

#### 2. BookingDetailScreen (New)
- **Top Section**: Service header with status
- **Map View**: Small map showing service address
- **Provider Card**:
  - Photo, name, rating
  - Phone number with call button
  - "Chat" button
- **OTP Display**:
  - Large, prominent 6-digit code
  - "Share this code with provider to start job"
  - Copy button
- **Service Details**:
  - What's included
  - Date/time
  - Address
- **Payment Summary**:
  - Service charges
  - Additional charges
  - Total paid
  - Payment method
- **Action Buttons**:
  - "Reschedule Booking"
  - "Cancel Booking"
  - "Need Help?"

#### 3. OTP System
- Generated when booking is confirmed
- Stored in Firestore booking document
- Provider verifies to start job
- Expires after job completion

### Files to Create
- `lib/features/bookings/presentation/pages/booking_detail_screen.dart`
- `lib/features/bookings/presentation/widgets/booking_card_enhanced.dart`
- `lib/features/bookings/presentation/widgets/provider_card.dart`
- `lib/features/bookings/presentation/widgets/otp_display.dart`
- `lib/features/bookings/presentation/widgets/payment_summary_card.dart`
- Update `lib/features/bookings/models/booking.dart` (add OTP field)

---

## Phase 4: Profile & Account Hub 👤 PLANNED

### Planned Features

#### 1. Enhanced ProfileScreen
- Clean list-based navigation
- Sections:
  - **Account**: My Profile, My Bookings, Manage Addresses
  - **Payments**: Payment Options, Homigo Wallet
  - **Rewards**: Refer & Earn
  - **Support**: Help Center, About, Settings
  - **Actions**: Logout

#### 2. ReferralScreen (New)
- Hero section: "Invite & Earn ₹200"
- How it works (3 steps)
- User's unique referral code (large display)
- "Share Now" button (opens native share sheet)
- Referral history:
  - Friend's name
  - Status (Pending/Completed)
  - Reward earned
- Total earnings summary

#### 3. Enhanced WalletScreen
- Current balance (large, prominent)
- Quick actions: "Add Money", "Withdraw"
- Transaction list with:
  - Type (Credit/Debit)
  - Description
  - Amount
  - Date/time
  - Running balance
- Filter by date range
- "All Transactions" button

#### 4. Additional Screens
- **EditProfileScreen**: Name, birthday, email, phone
- **ManageAddressesScreen**: List, add, edit, delete, set default
- **PaymentOptionsScreen**: Saved cards, UPI, wallets
- **HelpCenterScreen**: FAQs, contact support, chat

### Files to Create
- `lib/features/referral/presentation/pages/referral_screen.dart`
- `lib/features/referral/domain/models/referral.dart`
- `lib/features/referral/application/referral_provider.dart`
- `lib/features/profile/presentation/pages/edit_profile_screen.dart`
- `lib/features/profile/presentation/pages/manage_addresses_screen.dart`
- `lib/features/wallet/presentation/widgets/transaction_list_item.dart`
- Update `lib/features/wallet/screens/wallet_screen.dart`
- Update `lib/features/profile/presentation/pages/profile_page.dart`

---

## Firestore Collections (For Production)

### `/services` Collection
```json
{
  "id": "cleaning",
  "name": "Home Cleaning",
  "description": "Professional deep cleaning for your home",
  "imageUrl": "https://...",
  "iconName": "cleaning_services",
  "gradientStart": "#667eea",
  "gradientEnd": "#764ba2",
  "displayOrder": 1,
  "isPopular": true,
  "subServices": [
    {
      "id": "basic-clean",
      "name": "Basic Cleaning",
      "description": "Essential cleaning for all rooms",
      "price": 899,
      "duration": 60
    }
  ]
}
```

### `/promotions` Collection
```json
{
  "title": "50% OFF",
  "subtitle": "First Cleaning Service",
  "imageUrl": "https://...",
  "actionUrl": "cleaning",
  "actionType": "service",
  "displayOrder": 1,
  "isActive": true,
  "startDate": "2025-01-01T00:00:00Z",
  "endDate": "2025-03-31T23:59:59Z"
}
```

### `/referrals` Collection
```json
{
  "referrerId": "user123",
  "referredUserId": "user456",
  "referredEmail": "friend@example.com",
  "status": "pending", // pending, completed, expired
  "rewardAmount": 200,
  "createdAt": "2025-01-15T10:30:00Z",
  "completedAt": null
}
```

---

## Design System

### Colors (from existing theme)
- Primary: #667eea → #764ba2 (Purple gradient)
- Success: #4CAF50 (Green)
- Error: #F44336 (Red)
- Surface: Theme-based (light/dark)

### Typography
- Headlines: Bold, 24-32px
- Titles: Semi-bold, 18-20px
- Body: Regular, 14-16px
- Captions: Regular, 12-14px

### Spacing
- xs: 4px
- sm: 8px
- md: 16px
- lg: 24px
- xl: 32px
- xxl: 48px

### Border Radius
- Small: 8px
- Medium: 12px
- Large: 16px
- XL: 20px
- Pill: 999px

---

## Current Status

✅ **Phase 1 COMPLETED**: HomePage with service grid and promotional banners  
🚧 **Phase 2 IN PROGRESS**: Cart system and enhanced service details  
📋 **Phase 3 PLANNED**: Bookings redesign with detail screen and OTP  
👤 **Phase 4 PLANNED**: Profile hub with referral and wallet features  

## Next Steps

1. Review Phase 1 implementation
2. Test new HomePage on device
3. Implement Phase 2 (Cart system)
4. Continue with Phases 3 and 4
5. Connect to real Firestore collections
6. Add loading states and error handling
7. Implement search functionality
8. Add analytics tracking
