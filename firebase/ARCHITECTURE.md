# 🏗️ Homigo Platform Architecture

## 📊 Complete System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      HOMIGO PLATFORM                             │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                     FRONTEND LAYER                               │
├─────────────────────────────────────────────────────────────────┤
│  Admin Panel (Next.js + React + Material-UI)                    │
│  ├─ Dashboard                                                    │
│  ├─ User Management                                             │
│  ├─ Provider Management                                         │
│  ├─ Service Management                                          │
│  ├─ Booking System                                              │
│  └─ Analytics & Reports                                         │
│                                                                   │
│  Customer App (Flutter)                  Provider App (Flutter) │
│  ├─ Browse Services                      ├─ Manage Bookings     │
│  ├─ Book Services                        ├─ Update Availability │
│  ├─ Track Orders                         ├─ View Earnings      │
│  └─ Make Payments                        └─ Chat with Customers │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Firebase SDK
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    FIREBASE BACKEND                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐│
│  │  AUTHENTICATION │  │   FIRESTORE DB  │  │  CLOUD STORAGE  ││
│  ├─────────────────┤  ├─────────────────┤  ├─────────────────┤│
│  │ Email/Password  │  │ users/          │  │ user-avatars/   ││
│  │ Phone Auth      │  │ providers/      │  │ provider-photos/││
│  │ Social Login    │  │ services/       │  │ service-images/ ││
│  │ Admin Roles     │  │ bookings/       │  │ documents/      ││
│  └─────────────────┘  │ payments/       │  │ app-assets/     ││
│                       │ notifications/  │  │ chat-files/     ││
│                       │ analytics/      │  └─────────────────┘│
│                       │ invoices/       │                      │
│                       │ chats/          │                      │
│                       └─────────────────┘                      │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              CLOUD FUNCTIONS (Backend Logic)              │  │
│  ├──────────────────────────────────────────────────────────┤  │
│  │                                                            │  │
│  │  Payment Processing      Notifications     Analytics      │  │
│  │  ├─ createPaymentIntent  ├─ Booking alerts ├─ Stats      │  │
│  │  └─ stripeWebhook        ├─ Push messages  └─ Reports    │  │
│  │                           └─ Email/SMS                     │  │
│  │                                                            │  │
│  │  Document Generation     Data Processing                  │  │
│  │  ├─ Invoice PDFs         ├─ Data cleanup                  │  │
│  │  └─ Reports              └─ Aggregations                  │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ API
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                   EXTERNAL SERVICES                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │  STRIPE  │  │  GOOGLE  │  │   SMS    │  │  EMAIL   │       │
│  │ Payments │  │   Maps   │  │ Service  │  │ Service  │       │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

## 🔄 Data Flow Examples

### 1. User Books a Service
```
Customer App
    │
    ├─> Browse Services (Firestore read)
    │
    ├─> Select Service & Date
    │
    ├─> Create Booking (Firestore write)
    │
    ├─> Trigger: sendBookingNotification (Cloud Function)
    │   ├─> Notify Provider (Push notification)
    │   └─> Confirm Customer (Push notification)
    │
    ├─> Initiate Payment (Cloud Function: createPaymentIntent)
    │   └─> Stripe Payment Intent created
    │
    ├─> Complete Payment (Customer enters card)
    │
    ├─> Stripe Webhook → stripeWebhook (Cloud Function)
    │   ├─> Update Payment status (Firestore)
    │   ├─> Update Booking status (Firestore)
    │   └─> Notify Customer & Provider
    │
    └─> Service Confirmed ✅
```

### 2. Provider Completes Service
```
Provider App
    │
    ├─> View Active Bookings (Firestore read)
    │
    ├─> Mark as "In Progress" (Firestore update)
    │   └─> Notify Customer (Cloud Function)
    │
    ├─> Complete Service (Firestore update)
    │   ├─> Trigger: updateProviderStats (Cloud Function)
    │   │   └─> Update revenue & completed jobs
    │   │
    │   ├─> Trigger: generateInvoice (Cloud Function)
    │   │   └─> Create PDF invoice
    │   │
    │   └─> Notify Customer (Cloud Function)
    │       └─> Request rating
    │
    └─> Payment Released ✅
```

### 3. Admin Views Analytics
```
Admin Panel
    │
    ├─> Dashboard (Firestore read)
    │   ├─> Total Revenue
    │   ├─> Active Jobs
    │   ├─> Online Providers
    │   └─> Pending Approvals
    │
    ├─> Provider Analytics (Firestore aggregation)
    │   ├─> Top performers
    │   ├─> Monthly revenue
    │   └─> Service distribution
    │
    └─> Export Reports (Cloud Function)
        └─> Generate PDF/Excel ✅
```

## 🗄️ Database Structure

### Firestore Collections Tree
```
firestore/
├── users/
│   └── {userId}/
│       ├── name
│       ├── email
│       ├── phone
│       └── avatar
│
├── providers/
│   └── {providerId}/
│       ├── name
│       ├── services[]
│       ├── rating
│       ├── stats/
│       │   ├── completedJobs
│       │   ├── totalRevenue
│       │   └── avgRating
│       └── ratings/
│           └── {ratingId}/
│
├── services/
│   └── {serviceId}/
│       ├── name
│       ├── category
│       ├── price
│       └── images[]
│
├── bookings/
│   └── {bookingId}/
│       ├── customerId
│       ├── providerId
│       ├── serviceId
│       ├── status
│       ├── totalPrice
│       └── paymentStatus
│
├── payments/
│   └── {paymentId}/
│       ├── bookingId
│       ├── amount
│       ├── stripePaymentIntentId
│       └── status
│
├── notifications/
│   └── {notificationId}/
│       ├── userId
│       ├── title
│       ├── body
│       └── read
│
├── analytics/
│   └── provider_{providerId}/
│       ├── monthly/
│       │   └── {YYYY-MM}/
│       │       ├── completedJobs
│       │       └── revenue
│       └── totalStats/
│
├── invoices/
│   └── {invoiceId}/
│       ├── bookingId
│       ├── invoiceNumber
│       └── pdfUrl
│
├── chats/
│   └── {chatId}/
│       ├── participants[]
│       └── messages/
│           └── {messageId}/
│
└── admins/
    └── {adminId}/
        └── role
```

### Storage Buckets Tree
```
storage/
├── user-avatars/
│   └── {userId}/
│       └── profile.jpg (max 5MB)
│
├── provider-photos/
│   └── {providerId}/
│       ├── logo.png (max 10MB)
│       ├── banner.jpg
│       └── portfolio/
│           └── image1.jpg
│
├── service-images/
│   └── {serviceId}/
│       ├── main.jpg (max 5MB)
│       └── gallery/
│           ├── img1.jpg
│           └── img2.jpg
│
├── documents/
│   ├── contracts/
│   │   └── {userId}/ (max 20MB)
│   ├── invoices/
│   │   └── {bookingId}.pdf
│   └── certificates/
│       └── {providerId}/
│
├── app-assets/
│   ├── icons/
│   ├── banners/
│   └── promotional/
│
├── chat-attachments/
│   └── {chatId}/
│       └── {messageId}/
│           └── file.jpg (max 10MB)
│
└── temp-uploads/
    └── {userId}/ (max 50MB)
```

## ⚡ Cloud Functions Architecture

```
Cloud Functions (Region: asia-south1)
│
├── Payment Functions
│   ├── createPaymentIntent (HTTPS Callable)
│   │   Input: { bookingId, amount, currency }
│   │   Output: { clientSecret, paymentIntentId }
│   │   Triggers: Client payment initiation
│   │
│   └── stripeWebhook (HTTPS Request)
│       Input: Stripe webhook events
│       Triggers: payment_intent.succeeded, failed, canceled
│       Actions: Update Firestore, send notifications
│
├── Notification Functions
│   └── sendBookingNotification (Firestore Trigger)
│       Trigger: bookings/{bookingId} onWrite
│       Actions: Create notifications, send push messages
│
├── Document Functions
│   └── generateInvoice (HTTPS Callable)
│       Input: { bookingId }
│       Output: { invoiceId, invoiceData }
│       Actions: Create invoice, upload PDF to Storage
│
└── Analytics Functions
    └── updateProviderStats (Firestore Trigger)
        Trigger: bookings/{bookingId} onWrite (status: completed)
        Actions: Increment stats, update monthly data
```

## 🔒 Security Architecture

### Authentication Flow
```
User Login
    ↓
Firebase Auth
    ↓
ID Token Generated
    ↓
Sent to Firestore/Functions
    ↓
Security Rules Check
    ↓
Access Granted/Denied
```

### Security Rules Layers
```
┌──────────────────────────────────┐
│  1. Authentication               │
│     ├─ Firebase Auth             │
│     ├─ Email/Password            │
│     └─ Phone/Social              │
└──────────────────────────────────┘
           ↓
┌──────────────────────────────────┐
│  2. Authorization                │
│     ├─ User Role Check           │
│     ├─ Admin Verification        │
│     └─ Owner Verification        │
└──────────────────────────────────┘
           ↓
┌──────────────────────────────────┐
│  3. Data Validation              │
│     ├─ Type Checking             │
│     ├─ Required Fields           │
│     └─ Format Validation         │
└──────────────────────────────────┘
           ↓
┌──────────────────────────────────┐
│  4. Rate Limiting                │
│     ├─ Request Throttling        │
│     ├─ Quota Management          │
│     └─ DDoS Protection           │
└──────────────────────────────────┘
```

## 💰 Cost Breakdown by Service

```
Monthly Cost Estimation (1,000 active users)

┌─────────────────────┬──────────┬──────────┬──────────┐
│ Service             │ Free Tier│ Usage    │ Cost     │
├─────────────────────┼──────────┼──────────┼──────────┤
│ Firestore           │          │          │          │
│  - Reads            │ 50K/day  │ 30K/day  │ $0       │
│  - Writes           │ 20K/day  │ 10K/day  │ $0       │
│  - Deletes          │ 20K/day  │ 1K/day   │ $0       │
│  - Storage          │ 1GB      │ 500MB    │ $0       │
├─────────────────────┼──────────┼──────────┼──────────┤
│ Cloud Storage       │          │          │          │
│  - Storage          │ 5GB      │ 2GB      │ $0       │
│  - Downloads        │ 1GB/day  │ 500MB/day│ $0       │
│  - Operations       │ 50K/day  │ 20K/day  │ $0       │
├─────────────────────┼──────────┼──────────┼──────────┤
│ Cloud Functions     │          │          │          │
│  - Invocations      │ 2M/month │ 50K/month│ $0       │
│  - GB-seconds       │ 400K     │ 100K     │ $0       │
│  - CPU-seconds      │ 200K     │ 50K      │ $0       │
├─────────────────────┼──────────┼──────────┼──────────┤
│ Hosting             │          │          │          │
│  - Storage          │ 10GB     │ 100MB    │ $0       │
│  - Transfer         │ 360MB/day│ 100MB/day│ $0       │
├─────────────────────┼──────────┼──────────┼──────────┤
│ Authentication      │ Unlimited│ 1K users │ $0       │
├─────────────────────┼──────────┼──────────┼──────────┤
│ TOTAL               │          │          │ $0/month │
└─────────────────────┴──────────┴──────────┴──────────┘

✅ Free tier covers entire initial launch!
```

## 🚀 Deployment Flow

```
Development
    ↓
┌────────────────────┐
│ Local Testing      │
│ (Emulators)        │
└────────────────────┘
    ↓
┌────────────────────┐
│ Build Functions    │
│ npm run build      │
└────────────────────┘
    ↓
┌────────────────────┐
│ Test Security      │
│ Rules              │
└────────────────────┘
    ↓
┌────────────────────┐
│ Deploy to          │
│ Staging            │
└────────────────────┘
    ↓
┌────────────────────┐
│ Integration        │
│ Testing            │
└────────────────────┘
    ↓
┌────────────────────┐
│ Deploy to          │
│ Production         │
└────────────────────┘
    ↓
┌────────────────────┐
│ Monitor &          │
│ Optimize           │
└────────────────────┘
```

---

This architecture provides:
✅ Scalability - Auto-scales with demand
✅ Security - Multiple layers of protection
✅ Cost-effective - Free tier covers launch
✅ Performance - Global CDN & caching
✅ Reliability - 99.99% uptime SLA
✅ Maintainability - Clean, modular code
