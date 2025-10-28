# 🚀 Homigo Complete Implementation Roadmap

**Created**: December 2024  
**Status**: Ready for Execution  
**Purpose**: Step-by-step guide to complete all missing features and modernize Homigo apps

---

## 📊 Current Status

### ✅ **Completed & Activated**
- [x] Modern Theme System (AppColors, AppSpacing, AppDimensions)
- [x] Location Loading Screen (exists, needs activation)
- [x] Profile Page with Wallet Integration (just added)
- [x] Address Management Feature (exists, linked to profile)
- [x] Wallet Screen (exists, now accessible from profile)
- [x] Job Cards & Management (exists in provider app)
- [x] Booking System (exists in customer app)
- [x] All old imports migrated to new paths

### 🔴 **Critical - Must Complete**
- [ ] Firebase Authentication (blocking everything)
- [ ] Real-time Job Lifecycle (provider app)
- [ ] Booking Creation & Payment Integration
- [ ] Admin Panel Live Data Connection

### 🟡 **Important - Should Complete**
- [ ] Promotional Banner Carousel
- [ ] Service Grid Layout
- [ ] Refer & Earn System
- [ ] Partner Onboarding Flow
- [ ] Partner Earnings Dashboard
- [ ] Performance Analytics

### 🟢 **Nice to Have**
- [ ] Shimmer Loading States
- [ ] Pull-to-Refresh
- [ ] Bottom Sheet Service Selector
- [ ] Enhanced Animations

---

## 🎯 PHASE 1: CRITICAL FEATURES (Week 1-2)

### **Step 1: Implement Firebase Authentication** 🔴

**Priority**: CRITICAL - Blocks all other backend work  
**Estimated Time**: 2-3 days  
**Files to Create**:
- `lib/core/auth/auth_repository.dart`
- `lib/features/auth/presentation/pages/login_page.dart`
- `lib/features/auth/presentation/pages/signup_page.dart`
- `lib/core/auth/auth_state.dart`

**Implementation Prompt**:

```
"Implement complete Firebase Authentication system in both customer_app and provider_app:

1. **Shared Auth Repository** (lib/core/auth/auth_repository.dart):
   - Create AuthRepository class using Riverpod
   - Methods:
     * Future<UserCredential?> signUpWithEmail(String email, String password, String name, String role)
     * Future<UserCredential?> signInWithEmail(String email, String password)
     * Future<void> signOut()
     * Stream<User?> authStateChanges()
     * Future<AppUser?> getCurrentUserProfile()
   
   - On successful signUp:
     * Create document in /users (customer) or /providers (provider) collection:
       {
         uid: Firebase Auth UID,
         email: user email,
         name: user name,
         role: 'customer' or 'provider',
         createdAt: Timestamp.now(),
         isActive: true,
         photoUrl: null,
         phoneNumber: null
       }

2. **Login Screen** (lib/features/auth/presentation/pages/login_page.dart):
   - Use Scaffold with gradient background using AppColors.primaryGradient
   - Logo/branding at top
   - Form with:
     * Email TextField styled with inputDecorationTheme
     * Password TextField with obscureText: true
     * 'Remember Me' Checkbox
   - 'Sign In' ElevatedButton:
     * Show CircularProgressIndicator during sign-in
     * On success: Navigate to AppShell/Dashboard
     * On error: Show SnackBar with user-friendly message
   - 'Forgot Password?' TextButton
   - 'Don't have an account? Sign Up' TextButton → navigate to SignUpPage
   
   Error Messages:
   - 'user-not-found' → 'No account found with this email'
   - 'wrong-password' → 'Incorrect password'
   - 'invalid-email' → 'Please enter a valid email'
   - 'too-many-requests' → 'Too many attempts. Try again later'

3. **Sign Up Screen** (lib/features/auth/presentation/pages/signup_page.dart):
   - Similar styling to LoginPage
   - Form fields:
     * Full Name (required, min 2 characters)
     * Email (required, email validation)
     * Phone Number (optional, +[country code] format)
     * Password (required, min 6 characters)
     * Confirm Password (must match)
   - Terms & Privacy checkbox (required)
   - 'Create Account' button:
     * Validate all fields
     * Show loading indicator
     * On success: Navigate to main app
     * On error: Show specific error message
   - 'Already have an account? Sign In' link
   
   Additional Errors:
   - 'email-already-in-use' → 'An account exists with this email'
   - 'weak-password' → 'Password should be at least 6 characters'

4. **Auth State Management** (main.dart):
   - Wrap MaterialApp with StreamBuilder<User?> listening to authStateChanges()
   - Logic:
     ```dart
     if (connectionState == ConnectionState.waiting) {
       return LoadingScreen();
     }
     if (user == null) {
       return LoginPage();
     }
     return LocationLoadingScreen(); // Then to AppShell
     ```

5. **Sign Out Implementation**:
   - In ProfilePage, 'Sign Out' button already exists
   - Calls authRepository.signOut()
   - Clear all local state/providers
   - User automatically redirected to LoginPage

6. **Password Reset**:
   - Create forgot_password_page.dart
   - Single email TextField
   - 'Send Reset Link' button calls Firebase sendPasswordResetEmail()
   - Show success message: 'Check your email for reset link'

Apply to BOTH apps (customer_app and provider_app) with appropriate role handling."
```

---

### **Step 2: Real-time Job Lifecycle (Provider App)** 🔴

**Priority**: CRITICAL  
**Estimated Time**: 2 days  
**Dependencies**: Firebase Auth (Step 1)

**Implementation Prompt**:

```
"Implement end-to-end real-time job lifecycle in provider_app:

1. **Job Repository** (lib/features/jobs/data/job_repository.dart):
   - Create JobRepository using Riverpod
   - Methods:
     * Stream<List<Job>> watchAssignedJobs(String providerId)
       - Firestore query: /jobs where providerId == currentUser && status == 'assigned'
       - Order by createdAt descending
       - Real-time updates using snapshots()
     
     * Future<void> acceptJob(String jobId)
       - Use Firestore Transaction:
         1. Read job document
         2. Verify status is still 'assigned'
         3. Update status to 'accepted'
         4. Set acceptedAt: Timestamp.now()
       - Show success SnackBar
       - Send notification to customer
     
     * Future<void> rejectJob(String jobId, String reason)
       - Transaction:
         1. Update status to 'rejected'
         2. Set rejectedAt and rejectionReason
         3. Clear providerId
       - Trigger Cloud Function to reassign job

     * Future<void> startJob(String jobId)
       - Update status to 'in_progress'
       - Set startedAt: Timestamp.now()
     
     * Future<void> completeJob(String jobId)
       - Update status to 'completed'
       - Set completedAt: Timestamp.now()
       - Trigger payment/earnings calculation

2. **Job Alert Dialog** (lib/features/jobs/presentation/widgets/job_alert_dialog.dart):
   - Show as popup when new job assigned
   - Display:
     * Service name and icon
     * Customer name and photo
     * Address (first line)
     * Scheduled time
     * Price (in large, bold text)
     * Estimated duration
   - Buttons:
     * 'Accept' (FilledButton) → calls acceptJob()
     * 'Reject' (OutlinedButton) → shows reason dialog
   - Auto-dismiss after 30 seconds if no action
   - Play notification sound on show

3. **Dashboard Integration**:
   - In provider dashboard, add StreamBuilder watching assigned jobs
   - When new job arrives:
     * Show JobAlertDialog automatically
     * Show badge on 'Incoming Requests' section
     * Play haptic feedback
   
4. **My Jobs Screen Updates**:
   - Replace demo data with real Firestore stream
   - Tabs: 'Today', 'Upcoming', 'Completed'
   - Each job card shows current status with colored badge
   - Swipe actions for quick status updates
   - Pull-to-refresh enabled

5. **Job Detail Screen**:
   - Full job information
   - Customer contact buttons (Call, Chat)
   - 'Start Navigation' button (Google Maps)
   - Status timeline (Assigned → Accepted → Started → Completed)
   - Action buttons based on current status

6. **Error Handling**:
   - Network errors: Show retry button
   - Transaction conflicts: 'Job was just updated by another user'
   - All operations show loading state in UI"
```

---

### **Step 3: Booking Creation & Payment (Customer App)** 🔴

**Priority**: CRITICAL  
**Estimated Time**: 3 days  
**Dependencies**: Firebase Auth (Step 1)

**Implementation Prompt**:

```
"Implement complete booking creation and payment flow in customer_app:

1. **Booking Flow** (lib/features/booking/):
   
   a. Service Selection (service_detail_page.dart):
   - Display service details (name, description, price, duration)
   - 'Book Now' button → navigate to DateTimeSelectionPage
   
   b. Date & Time Selection (date_time_selection_page.dart):
   - Calendar widget (use table_calendar package)
   - Available time slots displayed as chips
   - Fetch provider availability from Firestore
   - 'Continue' button → AddressSelectionPage
   
   c. Address Selection (address_selection_page.dart):
   - List user's saved addresses
   - 'Use Current Location' option
   - 'Add New Address' button
   - Selected address highlighted
   - 'Continue' → ReviewBookingPage
   
   d. Review Booking (review_booking_page.dart):
   - Summary card showing:
     * Service name & icon
     * Date & time
     * Address
     * Price breakdown (service + taxes)
     * Total amount (large, bold)
   - 'Apply Coupon' field (optional)
   - 'Proceed to Payment' button

2. **Booking Repository** (lib/features/booking/data/booking_repository.dart):
   - Future<String> createBooking(BookingRequest request):
     * Create document in /jobs collection:
       {
         jobId: auto-generated,
         customerId: current user UID,
         serviceId: selected service ID,
         serviceName: string,
         status: 'pending_payment',
         scheduledDate: Timestamp,
         scheduledTime: string,
         address: {
           street, city, state, zipCode,
           latitude, longitude
         },
         price: {
           service: double,
           tax: double,
           discount: double,
           total: double
         },
         createdAt: Timestamp.now(),
         providerId: null (assigned later),
         customerName: string,
         customerPhone: string,
         customerPhoto: string
       }
     * Return jobId for payment processing

3. **Payment Integration** (lib/features/payment/):
   
   a. Payment Gateway Setup:
   - Use Razorpay for India or Stripe for international
   - Add packages to pubspec.yaml:
     * razorpay_flutter: ^1.3.6
     OR
     * flutter_stripe: ^10.0.0
   
   b. Payment Screen (payment_screen.dart):
   - Display total amount prominently
   - Payment options:
     * Credit/Debit Card
     * UPI (for Razorpay)
     * Wallet (if balance sufficient)
     * Net Banking
   - Secure payment form
   - 'Pay ₹{amount}' button
   
   c. Payment Processing:
   - Client side:
     * Initiate payment with gateway
     * Show loading dialog
     * On success: Call Cloud Function to verify
   - Server side (Cloud Function):
     * Verify payment signature/intent
     * Update job status to 'pending_assignment'
     * Create transaction record
     * Send confirmation to customer
     * Trigger provider assignment algorithm

4. **Payment Success Flow**:
   - Show success animation (Lottie)
   - Display booking confirmation:
     * Booking ID
     * Service details
     * 'Track Booking' button → Activity page
   - Send email/SMS confirmation
   - Add to Activity page immediately

5. **Payment Failure Handling**:
   - Show friendly error message
   - 'Retry Payment' button
   - Don't delete pending booking
   - Allow retry up to 3 times

6. **Wallet Integration**:
   - If wallet balance >= total amount:
     * Show 'Pay with Wallet' option
     * Deduct from wallet on confirmation
     * No external payment gateway needed
   - If partial balance:
     * Show 'Use ₹{balance} from wallet'
     * Remaining amount via payment gateway

7. **Cloud Function** (cloud_functions/src/payments.ts):
   ```typescript
   export const verifyPayment = functions.https.onCall(async (data, context) => {
     // Verify user is authenticated
     // Verify payment signature with gateway
     // Update job status
     // Create transaction record
     // Send notifications
     // Return success/failure
   });
   ```

Test Mode:
- Use Razorpay test keys initially
- Test card numbers for all scenarios
- Verify full flow before production"
```

---

### **Step 4: Admin Panel Live Data** 🔴

**Priority**: CRITICAL  
**Estimated Time**: 2 days  
**Dependencies**: Firebase Auth

**Implementation Prompt**:

```
"Connect Admin Panel to live Firestore data (apps/homigoadmin/):

1. **Firebase Admin SDK Setup**:
   - Install packages:
     ```bash
     npm install firebase-admin
     npm install firebase
     ```
   - Create lib/firebase-admin.ts:
     ```typescript
     import { initializeApp, cert } from 'firebase-admin/app';
     import { getFirestore } from 'firebase-admin/firestore';
     
     const app = initializeApp({
       credential: cert(serviceAccount),
     });
     
     export const adminDb = getFirestore(app);
     ```

2. **Admin Authentication** (src/features/auth/):
   - Login page with email/password
   - Check user has 'admin' custom claim
   - Use Firebase Auth for admin users
   - Middleware to protect all routes:
     ```typescript
     export async function verifyAdmin(req, res, next) {
       const token = req.headers.authorization;
       const decodedToken = await adminAuth.verifyIdToken(token);
       if (decodedToken.customClaims?.admin === true) {
         next();
       } else {
         res.status(403).send('Forbidden');
       }
     }
     ```

3. **Users Management** (src/pages/users/):
   - Replace demo data with:
     ```typescript
     const usersSnapshot = await adminDb.collection('users').get();
     const users = usersSnapshot.docs.map(doc => ({
       id: doc.id,
       ...doc.data()
     }));
     ```
   - CRUD Operations:
     * Create: Add new user document
     * Read: Display in data table with search/filter
     * Update: Edit user details (name, phone, status)
     * Delete: Soft delete (set isActive: false)
   - Actions:
     * Ban user (disable account)
     * Send notification
     * View booking history

4. **Providers Management** (src/pages/providers/):
   - Fetch from /providers collection
   - Additional fields:
     * Verification status
     * Rating & reviews
     * Earnings summary
     * Active/Inactive toggle
   - Actions:
     * Approve/Reject verification
     * Assign skills
     * View performance metrics
     * Manage documents

5. **Bookings/Jobs Management** (src/pages/bookings/):
   - Real-time stream from /jobs collection
   - Filters:
     * Status (all, pending, in-progress, completed, cancelled)
     * Date range
     * Service type
     * Provider/Customer
   - Table columns:
     * Job ID, Customer, Provider, Service, Date/Time, Status, Amount
   - Actions:
     * View full details
     * Reassign provider
     * Cancel booking
     * Issue refund

6. **Dashboard Analytics**:
   - Calculate real-time metrics:
     * Total Users: count /users where isActive
     * Active Providers: count /providers where onlineStatus
     * Today's Bookings: count /jobs where date == today
     * Revenue: sum of completed job amounts
   - Charts:
     * Bookings over time (line chart)
     * Service distribution (pie chart)
     * Top providers (bar chart)

7. **Real-time Updates**:
   - Use Firestore onSnapshot() for live data
   - Update UI automatically when data changes
   - Show toast notifications for new bookings/users

8. **API Routes** (src/pages/api/):
   - GET /api/users - List all users
   - POST /api/users - Create user
   - PUT /api/users/:id - Update user
   - DELETE /api/users/:id - Delete user
   - Similar routes for providers, bookings, services"
```

---

## 🎯 PHASE 2: IMPORTANT FEATURES (Week 3-4)

### **Step 5: Promotional Banner Carousel** 🟡

**Implementation Prompt**:

```
"Create dynamic promotional banner carousel for customer app homepage:

1. **Firestore Collection Setup**:
   - Create /promotions collection with documents:
     {
       promotionId: string,
       title: string,
       imageUrl: string (hosted in Firebase Storage),
       deepLink: string (e.g., '/service/cleaning' or '/offer/diwali'),
       isActive: boolean,
       priority: number (for ordering),
       startDate: Timestamp,
       endDate: Timestamp,
       createdAt: Timestamp
     }

2. **Carousel Widget** (lib/features/home/presentation/widgets/promotional_carousel.dart):
   - Install package: carousel_slider: ^4.2.1
   - StreamBuilder to fetch active promotions:
     ```dart
     FirebaseFirestore.instance
       .collection('promotions')
       .where('isActive', isEqualTo: true)
       .where('endDate', isGreaterThan: Timestamp.now())
       .orderBy('priority')
       .snapshots()
     ```
   - CarouselSlider configuration:
     * height: 180
     * autoPlay: true
     * autoPlayInterval: Duration(seconds: 5)
     * enlargeCenterPage: true
     * viewportFraction: 0.9
   - Each banner:
     * ClipRRect(borderRadius: AppSpacing.radiusLg)
     * Cached network image (use cached_network_image)
     * GestureDetector with onTap: navigate to deepLink
   - Page indicators:
     * Use smooth_page_indicator package
     * Dots style with AppColors.primary

3. **Loading State**:
   - Show shimmer placeholder (3 rectangular skeletons)
   - Use shimmer package
   - Match carousel dimensions

4. **Error State**:
   - If fetch fails, show nothing (don't break homepage)
   - Log error to console

5. **Deep Link Handling**:
   - Parse deepLink string
   - Navigate to appropriate page:
     * '/service/{id}' → ServiceDetailPage
     * '/offer/{code}' → OfferDetailPage
     * '/category/{name}' → CategoryServicesPage
   - If invalid, show 'Offer not available'

6. **Admin Panel Integration**:
   - Create Promotions management page
   - Upload banner images to Firebase Storage
   - Form to create/edit promotions
   - Preview before publishing
   - Schedule start/end dates

7. **Homepage Integration**:
   - Add to HomePage right below location header
   - Spacing: AppSpacing.lg above and below"
```

---

### **Step 6: Service Grid Layout** 🟡

**Implementation Prompt**:

```
"Transform service list into modern grid layout:

1. **Service Grid Widget** (lib/features/home/presentation/widgets/service_grid.dart):
   - StreamProvider to fetch services from Firestore
   - GridView.count layout:
     * crossAxisCount: 2
     * crossAxisSpacing: AppSpacing.md (16.0)
     * mainAxisSpacing: AppSpacing.md
     * childAspectRatio: 0.9
     * physics: NeverScrollableScrollPhysics() (inside CustomScrollView)
     * shrinkWrap: true

2. **Service Card Design** (lib/features/home/presentation/widgets/service_card.dart):
   - Card with:
     * elevation: AppDimensions.elevationSm
     * borderRadius: AppSpacing.radiusMd
     * padding: AppSpacing.paddingMd
   - Layout (Column, centered):
     * Icon container:
       - Size: 80x80
       - decoration: BoxDecoration(
           gradient: AppColors.primaryGradient,
           shape: BoxShape.circle
         )
       - Icon size: 40, color: white
     * SizedBox(height: AppSpacing.sm)
     * Service name:
       - textAlign: center
       - style: AppTextStyles.bodyLarge
       - maxLines: 2, overflow: ellipsis
     * Small description:
       - style: AppTextStyles.bodySmall
       - color: AppColors.textSecondary
       - maxLines: 1
   - InkWell for tap effect
   - onTap: Navigate to ServiceDetailPage

3. **State Handling**:
   
   a. Loading State:
   - Show grid of shimmer cards
   - Shimmer Widget:
     ```dart
     Shimmer.fromColors(
       baseColor: Colors.grey[300]!,
       highlightColor: Colors.grey[100]!,
       child: GridView.count(
         // Same dimensions as actual grid
         // Grey rectangular containers
       ),
     )
     ```
   
   b. Error State:
   - Center widget with:
     * Error icon
     * 'Could not load services' text
     * 'Retry' button
   
   c. Empty State:
   - Center widget with:
     * Empty box illustration
     * 'No services available' text
     * 'Check back soon' subtitle

4. **Section Header**:
   - Before grid, add:
     ```dart
     Padding(
       padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
       child: Row(
         mainAxisAlignment: MainAxisAlignment.spaceBetween,
         children: [
           Text('Shop by Category',
             style: AppTextStyles.displayMedium),
           TextButton(
             child: Text('View All'),
             onTap: () => // Navigate to all services,
           ),
         ],
       ),
     )
     ```

5. **Homepage Integration**:
   - Replace ListView of services with ServiceGrid
   - Position below promotional carousel
   - Spacing: AppSpacing.lg above

6. **Service Icons**:
   - Store icon name in Firestore (e.g., 'cleaning', 'plumbing')
   - Map to Flutter icons or custom assets
   - Fallback to generic service icon"
```

---

### **Step 7: Refer & Earn System** 🟡

**Implementation Prompt**:

```
"Implement complete referral program:

1. **Backend Structure**:
   
   a. User Document Update:
   - Add to /users and /providers:
     {
       referralCode: string (unique, 6-char alphanumeric),
       referredBy: string (referrer's UID, optional),
       referralCount: number,
       referralEarnings: number
     }
   
   b. Referrals Collection:
   - Create /referrals:
     {
       referralId: string,
       referrerId: string (who shared code),
       refereeId: string (who used code),
       referralCode: string,
       status: 'pending' | 'completed' | 'expired',
       creditAmount: {
         referrer: number,
         referee: number
       },
       completedAt: Timestamp (when referee's first booking completed),
       createdAt: Timestamp,
       expiresAt: Timestamp (30 days from creation)
     }

2. **Referral Code Generation**:
   - Cloud Function triggered on user creation:
     ```typescript
     export const generateReferralCode = functions.auth.user().onCreate(async (user) => {
       const code = generateUniqueCode(6); // e.g., 'HOM1A2'
       await adminDb.collection('users').doc(user.uid).update({
         referralCode: code,
         referralCount: 0,
         referralEarnings: 0
       });
     });
     ```

3. **Sign Up with Referral**:
   - Add optional 'Referral Code' field to signup page
   - On account creation:
     * Validate referral code exists
     * Create referral document
     * Update referredBy field
   - Cloud Function:
     ```typescript
     export const processReferral = functions.firestore
       .document('users/{userId}')
       .onCreate(async (snap, context) => {
         const referralCode = snap.data().enteredReferralCode;
         if (referralCode) {
           // Find referrer
           // Create referral document with status: 'pending'
           // Send notification to referrer
         }
       });
     ```

4. **Referral Completion**:
   - Cloud Function triggered when job status → 'completed':
     ```typescript
     export const completeReferral = functions.firestore
       .document('jobs/{jobId}')
       .onUpdate(async (change, context) => {
         const newStatus = change.after.data().status;
         const customerId = change.after.data().customerId;
         
         if (newStatus === 'completed') {
           // Check if this is user's first completed booking
           const referral = await adminDb.collection('referrals')
             .where('refereeId', '==', customerId)
             .where('status', '==', 'pending')
             .limit(1)
             .get();
           
           if (!referral.empty) {
             const referralDoc = referral.docs[0];
             const referrerId = referralDoc.data().referrerId;
             const credits = {
               referrer: 100, // ₹100 for referrer
               referee: 100   // ₹100 for referee
             };
             
             // Update referral status
             await referralDoc.ref.update({
               status: 'completed',
               completedAt: admin.firestore.FieldValue.serverTimestamp()
             });
             
             // Credit wallet - referrer
             await adminDb.collection('users').doc(referrerId)
               .collection('wallet').add({
                 type: 'credit',
                 amount: credits.referrer,
                 reason: 'referral_reward',
                 createdAt: admin.firestore.FieldValue.serverTimestamp()
               });
             
             // Credit wallet - referee
             await adminDb.collection('users').doc(customerId)
               .collection('wallet').add({
                 type: 'credit',
                 amount: credits.referee,
                 reason: 'referral_signup',
                 createdAt: admin.firestore.FieldValue.serverTimestamp()
               });
             
             // Update referral counts
             await adminDb.collection('users').doc(referrerId).update({
               referralCount: admin.firestore.FieldValue.increment(1),
               referralEarnings: admin.firestore.FieldValue.increment(credits.referrer)
             });
             
             // Send notifications
           }
         }
       });
     ```

5. **Refer & Earn UI** (lib/features/referral/):
   
   a. Refer Earn Page (presentation/pages/refer_earn_page.dart):
   - Hero section:
     * Gradient background (AppColors.successGradient)
     * Large icon (card_giftcard)
     * 'Refer friends, earn rewards!' headline
   - Referral code display:
     * Large Card with referral code
     * 'Tap to Copy' text
     * Copy icon button
     * OnTap: Copy to clipboard + show SnackBar
   - How it works section:
     * Step 1: Share code
     * Step 2: Friend signs up
     * Step 3: They book service
     * Step 4: Both get ₹100
   - Share button:
     * Use share_plus package
     * Message: 'Join Homigo using my code {CODE} and get ₹100 off your first service! Download: [app link]'
   - Referral history:
     * List of successful referrals
     * Pending referrals with status
     * Total earnings displayed at top
   
   b. Profile Integration:
   - Already added in previous step
   - 'Refer & Earn' quick action card
   - Shows total earned

6. **Referral Terms**:
   - Referee must complete first booking within 30 days
   - Minimum booking value: ₹500
   - Credits valid for 6 months
   - Cannot be withdrawn, only used for bookings"
```

---

### **Step 8: Partner Onboarding Flow** 🟡

**Implementation Prompt**:

```
"Build comprehensive partner onboarding system (provider_app):

1. **Onboarding State Management**:
   - Add to provider document:
     {
       onboardingStatus: 'pending' | 'in_progress' | 'completed' | 'approved',
       onboardingStep: number (1-5),
       onboardingData: {
         personalInfo: {...},
         services: [...],
         documents: {...},
         skillVerification: {...},
         trainingCompleted: boolean
       }
     }

2. **Onboarding Flow Controller**:
   - Check onboardingStatus in main.dart
   - If not 'approved', show OnboardingFlow
   - If 'approved', show Dashboard

3. **Onboarding Screens**:
   
   a. Welcome Screen:
   - Illustration/animation
   - 'Welcome to Homigo Partner' headline
   - Brief benefits list
   - 'Get Started' button → Step 1

   b. Step 1 - Personal Info (personal_info_page.dart):
   - Progress indicator: 1/5
   - Form fields:
     * Full Name (pre-filled from auth)
     * Phone Number (with country code picker)
     * Date of Birth (date picker)
     * City (dropdown from predefined list)
     * Work Experience (dropdown: 0-2, 2-5, 5-10, 10+ years)
   - 'Next' button:
     * Validate all fields
     * Save to onboardingData
     * Navigate to Step 2

   c. Step 2 - Service Selection (service_selection_page.dart):
   - Progress: 2/5
   - Header: 'What services do you offer?'
   - GridView of service categories with checkboxes:
     * Cleaning
     * Plumbing
     * Electrical
     * Carpentry
     * Painting
     * AC Service
     * Appliance Repair
     * Pest Control
   - Each item:
     * Icon
     * Service name
     * Checkbox
     * Can select multiple
   - Minimum selection: 1
   - 'Next' saves selected services

   d. Step 3 - Document Upload (document_upload_page.dart):
   - Progress: 3/5
   - Required documents:
     * Photo ID (Aadhaar/PAN/DL)
     * Address Proof
     * Profile Photo
   - Optional:
     * Police Verification Certificate
     * Professional Certificates
   - Each upload slot:
     * Dashed border container
     * 'Upload' button → image_picker
     * Show thumbnail after upload
     * 'Remove' icon
   - Upload to Firebase Storage:
     ```dart
     final ref = FirebaseStorage.instance
       .ref('provider_documents/${userId}/${docType}_${timestamp}.jpg');
     await ref.putFile(file);
     final url = await ref.getDownloadURL();
     ```
   - Save URLs to Firestore

   e. Step 4 - Skill Verification (skill_verification_page.dart):
   - Progress: 4/5
   - Explanation:
     * 'To ensure quality, we verify all partner skills'
     * 'Schedule a 15-minute video call with our team'
   - Calendar widget (table_calendar):
     * Available dates highlighted
     * Only future dates selectable
   - Time slots (as chips):
     * 10:00 AM, 11:00 AM, 2:00 PM, 3:00 PM, 4:00 PM
     * Fetch availability from /verification_slots collection
   - 'Schedule Session' button:
     * Create booking in /skill_verifications
     * Send calendar invite
     * Show confirmation

   f. Step 5 - Training (training_page.dart):
   - Progress: 5/5
   - List of training modules:
     * App usage (video)
     * Customer service (video)
     * Safety guidelines (PDF)
     * Payment process (video)
   - Each module:
     * Title, duration, format
     * 'Start' button → play video / open PDF
     * Checkbox: 'Mark as complete'
     * Track completion in Firestore
   - 'Finish Onboarding' button:
     * Enabled only when all modules completed
     * Update onboardingStatus to 'completed'
     * Show success screen

4. **Onboarding Completion**:
   - Success screen:
     * Checkmark animation
     * 'You're all set!' message
     * 'Your profile is under review'
     * Estimated approval time: 24-48 hours
   - Send notification to admin panel
   - Partner can't access full app until approved

5. **Admin Approval**:
   - In admin panel, Pending Approvals section
   - Review partner details and documents
   - 'Approve' button:
     * Updates onboardingStatus to 'approved'
     * Sends welcome email/notification
     * Partner can now go online
   - 'Reject' button:
     * Provide rejection reason
     * Partner must fix issues and resubmit

6. **Onboarding State Persistence**:
   - Save progress after each step
   - If app closed, resume from last step
   - 'Save & Exit' option on each page"
```

---

### **Step 9: Partner Earnings Dashboard** 🟡

**Implementation Prompt**:

```
"Create comprehensive earnings tracking for partners:

1. **Transactions Collection Structure**:
   - /providers/{providerId}/transactions:
     {
       transactionId: string,
       type: 'earning' | 'deduction' | 'payout',
       jobId: string,
       amount: number,
       deductions: {
         platformFee: number,
         tax: number,
         other: number
       },
       netAmount: number,
       status: 'pending' | 'completed' | 'failed',
       description: string,
       createdAt: Timestamp,
       completedAt: Timestamp
     }

2. **Auto-Create Transaction**:
   - Cloud Function when job completed:
     ```typescript
     export const createEarningTransaction = functions.firestore
       .document('jobs/{jobId}')
       .onUpdate(async (change, context) => {
         if (change.after.data().status === 'completed') {
           const job = change.after.data();
           const providerId = job.providerId;
           const grossAmount = job.price.total;
           
           // Calculate deductions
           const platformFee = grossAmount * 0.15; // 15% commission
           const tax = (grossAmount - platformFee) * 0.18; // 18% GST
           const netAmount = grossAmount - platformFee - tax;
           
           // Create transaction
           await adminDb
             .collection('providers').doc(providerId)
             .collection('transactions').add({
               type: 'earning',
               jobId: context.params.jobId,
               amount: grossAmount,
               deductions: {
                 platformFee,
                 tax,
                 other: 0
               },
               netAmount,
               status: 'completed',
               description: `Earned from ${job.serviceName}`,
               createdAt: admin.firestore.FieldValue.serverTimestamp(),
               completedAt: admin.firestore.FieldValue.serverTimestamp()
             });
           
           // Update provider's total earnings
           await adminDb.collection('providers').doc(providerId).update({
             totalEarnings: admin.firestore.FieldValue.increment(netAmount),
             jobsCompleted: admin.firestore.FieldValue.increment(1)
           });
         }
       });
     ```

3. **Earnings Page** (lib/features/earnings/presentation/pages/earnings_page.dart):
   
   a. Summary Cards (top section):
   - Row with 2 cards:
     * Today's Earnings:
       - Large amount text with ₹ symbol
       - Green color
       - Icon: trending_up
     * This Week's Earnings:
       - Amount text
       - Comparison with last week (+12%)
       - Icon: calendar_today
   - Styling:
     * gradient: AppColors.successGradient
     * borderRadius: AppSpacing.radiusLg
     * padding: AppSpacing.lg
     * White text

   b. Quick Stats (3 smaller cards):
   - Row with 3 equal cards:
     * Total Earnings (lifetime)
     * Jobs Completed
     * Average Rating
   - Each card:
     * Icon at top
     * Large number/value
     * Small label below

   c. Filter Section:
   - Segmented control / Chips:
     * 'Today'
     * 'This Week'
     * 'This Month'
     * 'All Time'
   - Selected filter highlighted

   d. Transaction List:
   - StreamBuilder watching transactions
   - Each transaction as Card:
     * Left: Service icon in colored circle
     * Center: Column
       - Job title / description
       - Date & time (small, grey)
     * Right: Column
       - Gross amount (strikethrough if deductions)
       - Net amount (large, bold, green)
       - 'View Details' link
   - Swipe to reveal full breakdown
   - Pull-to-refresh

   e. Transaction Detail (bottom sheet):
   - Triggered by tapping transaction
   - Show:
     * Job ID & service name
     * Customer name
     * Gross amount: ₹{amount}
     * Platform fee: -₹{fee} (15%)
     * Tax: -₹{tax} (18%)
     * Other deductions: -₹{other}
     * Net amount: ₹{net} (highlighted)
     * Payment status with badge
   - 'Report Issue' button

4. **Earnings Repository** (lib/features/earnings/data/earnings_repository.dart):
   - Stream<List<Transaction>> watchTransactions(String providerId, {DateRange? range})
   - Future<EarningsSummary> getEarningsSummary(String providerId, DateRange range)
   - EarningsSummary includes:
     * todayEarnings
     * weekEarnings
     * monthEarnings
     * totalEarnings
     * jobsCompleted
     * averageEarning per job

5. **Bottom Navigation Integration**:
   - Add 'Earnings' as 4th tab in provider app
   - Icon: Icons.account_balance_wallet
   - Badge showing today's earning count

6. **Payout System** (future):
   - Weekly auto-payout to bank account
   - Minimum threshold: ₹500
   - Track in separate /payouts collection"
```

---

## 🎯 PHASE 3: POLISH & OPTIMIZATION (Week 5)

### **Step 10: Shimmer Loading States** 🟢

**Implementation Prompt**:

```
"Replace all loading indicators with professional shimmer effects:

1. **Install Package**:
   - Add to pubspec.yaml: shimmer: ^3.0.0

2. **Create Reusable Shimmers** (lib/shared/widgets/shimmer/):
   
   a. service_card_shimmer.dart:
   ```dart
   class ServiceCardShimmer extends StatelessWidget {
     Widget build(BuildContext context) {
       return Shimmer.fromColors(
         baseColor: Colors.grey[300]!,
         highlightColor: Colors.grey[100]!,
         child: Card(
           child: Column(
             children: [
               Container(height: 80, width: 80, decoration: BoxDecoration(
                 color: Colors.white, shape: BoxShape.circle)),
               SizedBox(height: 8),
               Container(height: 16, width: 100, color: Colors.white),
               Container(height: 12, width: 80, color: Colors.white),
             ],
           ),
         ),
       );
     }
   }
   ```

   b. job_card_shimmer.dart:
   - Rectangular card shape
   - Matches JobCard dimensions
   - Multiple grey rectangles for text lines

   c. profile_shimmer.dart:
   - Circular avatar shimmer
   - Text line shimmers below

   d. list_shimmer.dart:
   - Generic list item shimmer
   - Reusable for any list view

3. **Usage Pattern**:
   - In StreamBuilder/FutureBuilder:
     ```dart
     StreamBuilder(
       builder: (context, snapshot) {
         if (snapshot.connectionState == ConnectionState.waiting) {
           return ServiceGridShimmer(); // Instead of CircularProgressIndicator
         }
         if (snapshot.hasError) {
           return ErrorWidget();
         }
         return ActualWidget(data: snapshot.data);
       },
     )
     ```

4. **Apply to All Screens**:
   - HomePage: ServiceGrid, Promotions
   - Activity: JobsList
   - Profile: ProfileHeader
   - Search: ServicesList
   - Provider Dashboard: JobsList
   - Wallet: TransactionsList"
```

---

### **Step 11: Pull-to-Refresh** 🟢

**Implementation Prompt**:

```
"Add pull-to-refresh to all list/grid screens:

1. **Homepage**:
   - Wrap CustomScrollView with RefreshIndicator
   - onRefresh: Refresh services and promotions
   - color: AppColors.primary

2. **Activity Page**:
   - Wrap ListView with RefreshIndicator
   - onRefresh: Reload bookings from Firestore

3. **Profile Page**:
   - Already has RefreshIndicator
   - Ensure it reloads user data

4. **Provider Jobs**:
   - Wrap job lists with RefreshIndicator
   - Reload jobs from Firestore

5. **Wallet**:
   - Refresh transactions and balance

6. **Standard Pattern**:
   ```dart
   RefreshIndicator(
     color: AppColors.primary,
     onRefresh: () async {
       // Invalidate providers
       ref.invalidate(dataProvider);
       // Wait for new data
       await Future.delayed(Duration(milliseconds: 500));
     },
     child: ListView(...),
   )
   ```"
```

---

### **Step 12: Enhanced Animations** 🟢

**Implementation Prompt**:

```
"Add smooth animations for better UX:

1. **Hero Animations**:
   - Service icons: HomePage → DetailPage
   - User avatar: Profile → EditProfile
   - Job cards: List → Detail

2. **Page Transitions**:
   - Custom route transitions:
     ```dart
     PageRouteBuilder(
       pageBuilder: (context, animation, secondaryAnimation) => NewPage(),
       transitionsBuilder: (context, animation, secondaryAnimation, child) {
         return SlideTransition(
           position: Tween<Offset>(
             begin: Offset(1.0, 0.0),
             end: Offset.zero,
           ).animate(animation),
           child: child,
         );
       },
     )
     ```

3. **List Item Animations**:
   - Staggered animation when list loads
   - Use flutter_staggered_animations package

4. **Success/Error Animations**:
   - Lottie animations for:
     * Payment success
     * Booking confirmed
     * Error occurred
   - Add lottie: ^3.0.0 to pubspec.yaml
   - Assets from lottiefiles.com"
```

---

## 📝 IMPLEMENTATION CHECKLIST

### Pre-Implementation
- [ ] Backup current code (git commit)
- [ ] Review all prompts
- [ ] Ensure Firebase project configured
- [ ] Install all required packages

### Phase 1 (Critical - Week 1-2)
- [ ] Step 1: Firebase Authentication
  - [ ] Auth Repository created
  - [ ] Login page implemented
  - [ ] Signup page implemented
  - [ ] Auth state management
  - [ ] Password reset flow
  - [ ] Tested in both apps
- [ ] Step 2: Real-time Job Lifecycle
  - [ ] Job Repository with streams
  - [ ] Accept/Reject functionality
  - [ ] Job alert dialog
  - [ ] Dashboard integration
  - [ ] Status updates working
- [ ] Step 3: Booking & Payment
  - [ ] Booking flow (4 screens)
  - [ ] Firestore job creation
  - [ ] Payment gateway integrated
  - [ ] Success/failure handling
  - [ ] Wallet payment option
  - [ ] Cloud Function for verification
- [ ] Step 4: Admin Panel
  - [ ] Firebase Admin SDK setup
  - [ ] Admin authentication
  - [ ] Users CRUD
  - [ ] Providers CRUD
  - [ ] Bookings management
  - [ ] Real-time dashboard

### Phase 2 (Important - Week 3-4)
- [ ] Step 5: Promotional Carousel
  - [ ] Firestore collection setup
  - [ ] Carousel widget
  - [ ] Deep linking
  - [ ] Admin management
- [ ] Step 6: Service Grid
  - [ ] Grid layout
  - [ ] Shimmer loading
  - [ ] Error/empty states
- [ ] Step 7: Refer & Earn
  - [ ] Code generation
  - [ ] Signup integration
  - [ ] Completion trigger
  - [ ] Wallet credits
  - [ ] UI implementation
- [ ] Step 8: Partner Onboarding
  - [ ] 5-step flow
  - [ ] Document upload
  - [ ] Skill verification
  - [ ] Training modules
  - [ ] Admin approval
- [ ] Step 9: Earnings Dashboard
  - [ ] Transaction auto-creation
  - [ ] Earnings page UI
  - [ ] Summary cards
  - [ ] Transaction list
  - [ ] Detail bottom sheet

### Phase 3 (Polish - Week 5)
- [ ] Step 10: Shimmer states
- [ ] Step 11: Pull-to-refresh
- [ ] Step 12: Animations

### Testing
- [ ] Customer app full flow
- [ ] Provider app full flow
- [ ] Admin panel all features
- [ ] Payment test mode
- [ ] Error scenarios
- [ ] Edge cases

### Deployment
- [ ] Firebase production setup
- [ ] Payment gateway production keys
- [ ] App store builds
- [ ] Admin panel hosting
- [ ] Documentation updated

---

## 🚨 IMPORTANT NOTES

### Authentication is Blocking
- **MUST complete Step 1 first**
- All other features depend on authenticated users
- Test thoroughly before proceeding

### Payment Gateway
- Start with test mode
- Use test card numbers
- Verify webhook setup
- Switch to production only after full testing

### Firestore Security Rules
- Update rules as you add features
- Never expose admin operations
- Test rules thoroughly

### Cloud Functions
- Deploy incrementally
- Test each function independently
- Monitor function logs
- Set up error alerting

### Git Workflow
- Commit after each step
- Create branches for major features
- Tag releases (v1.0, v1.1, etc.)
- Keep main branch stable

---

## 📞 SUPPORT & RESOURCES

### If You Get Stuck
1. Check Firestore for data issues
2. Review Firebase Auth errors
3. Check Cloud Function logs
4. Verify package versions
5. Test on clean device/emulator

### Useful Commands
```bash
# Flutter
flutter clean
flutter pub get
flutter run

# Firebase
firebase deploy --only functions
firebase deploy --only hosting

# Git
git status
git add .
git commit -m "Completed Step X"
git push
```

---

## ✅ SUCCESS CRITERIA

### Customer App
- [x] User can sign up/login
- [ ] User can browse services
- [ ] User can book service
- [ ] User can pay
- [ ] User can track booking
- [ ] User can use wallet
- [ ] User can refer friends
- [ ] User can manage addresses

### Provider App
- [x] Partner can sign up/login
- [ ] Partner can complete onboarding
- [ ] Partner can receive jobs
- [ ] Partner can accept/reject jobs
- [ ] Partner can update job status
- [ ] Partner can view earnings
- [ ] Partner can go online/offline

### Admin Panel
- [ ] Admin can login
- [ ] Admin can manage users
- [ ] Admin can manage providers
- [ ] Admin can manage bookings
- [ ] Admin can approve partners
- [ ] Admin can see analytics
- [ ] Admin can manage promotions

---

**🎯 Goal**: Complete all critical features (Phase 1) in 2 weeks, then tackle important features (Phase 2) in next 2 weeks.

**💪 You've Got This!** Follow the prompts step-by-step and you'll have a production-ready app!

---

*Last Updated*: December 2024  
*Version*: 1.0  
*Estimated Total Time*: 5-6 weeks
