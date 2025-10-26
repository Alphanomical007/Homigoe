# 🏗️ Homigo Firebase System - Complete Summary

## Overview

Homigo is a full-stack service marketplace application with an admin panel, customer app, and provider app. The system uses Firebase Emulator Suite for local development with complete support for Authentication, Firestore, Cloud Storage, and Cloud Functions.

---

## ✅ System Architecture

### Technology Stack

| Layer | Technology | Version |
|-------|-----------|---------|
| **Frontend Admin** | Next.js | 15.5.4 |
| **Frontend Apps** | Flutter | Latest |
| **Backend API** | Next.js API Routes | 15.5.4 |
| **Database** | Firestore | Emulator |
| **Authentication** | Firebase Auth | Emulator |
| **Storage** | Firebase Storage | Emulator |
| **Functions** | Cloud Functions | Emulator |
| **Runtime** | Node.js | 22 |

### Services Running

```
✅ Authentication Emulator    → localhost:9099
✅ Firestore Emulator         → localhost:8080
✅ Storage Emulator           → localhost:9199
✅ Functions Emulator         → localhost:5001
✅ Emulator UI                → http://localhost:4000
✅ Admin Panel                → http://localhost:3001
✅ Hosting Emulator           → localhost:5000
```

---

## 📁 Project Structure

### Firebase Folder (`/firebase`)

```
firebase/
├── SYSTEM_SUMMARY.md              # This file - system overview
├── OPERATIONS_GUIDE.md            # Quick-start & operations guide
├── README.md                       # Original Firebase project info
├── firebase.json                  # Firebase configuration
├── .firebaserc                    # Firebase project config
├── package.json                   # Dependencies for emulator
├── package-lock.json              # Locked dependencies
│
├── seed-data/                     # Seed data JSON files
│   ├── users.json
│   ├── providers.json
│   ├── services.json
│   ├── orders.json
│   ├── disputes.json
│   └── reviews.json
│
├── auth/                          # Auth emulator data
│   └── (emulator state files)
│
├── firestore/                     # Firestore configuration
│   ├── firestore.indexes.json     # Composite indexes
│   └── firestore.rules            # Security rules
│
├── storage/                       # Storage configuration
│   └── storage.rules              # Storage security rules
│
├── functions/                     # Cloud Functions source
│   ├── package.json
│   ├── tsconfig.json
│   ├── src/
│   │   └── index.ts              # Function implementations
│   └── lib/
│       └── (compiled JS)
│
├── public/                        # Static files for hosting emulator
│   └── index.html
│
├── Scripts (JavaScript/Node.js):
├── create-admin-users.js          # Create 3 admin accounts with claims
├── set-admin-claims.js            # Set/update admin custom claims
├── import-seed-data.js            # Import seed data into Firestore
└── upload-storage-samples.js      # Upload sample files to Storage
```

### Admin Panel Folder (`/apps/homigoadmin`)

```
apps/homigoadmin/
├── src/
│   ├── app/
│   │   ├── api/                   # API Route handlers
│   │   │   ├── users/             # User management APIs
│   │   │   └── providers/         # Provider management APIs
│   │   ├── pages/                 # Page components
│   │   │   ├── login/
│   │   │   ├── dashboard/
│   │   │   ├── users/
│   │   │   ├── providers/
│   │   │   └── services/
│   │   └── layout.tsx
│   ├── lib/
│   │   ├── firebase.ts            # Client Firebase init
│   │   └── firebaseAdmin.ts       # Server Firebase Admin init
│   ├── services/
│   │   ├── userService.ts         # User API service
│   │   └── dashboardService.ts    # Dashboard API service
│   └── components/                # Reusable React components
├── next.config.ts
├── tsconfig.json
└── .env.local                     # Environment variables
```

---

## 🔐 Authentication & Security

### Admin Accounts (Pre-created)

Three admin users are automatically created during setup with full admin claims:

| Email | Password | Role | UID |
|-------|----------|------|-----|
| `mallyajit@homigoe.com` | `admin123` | Admin | DCJJtkgYNF2XdzKnaSdBmqUJwqOI |
| `superadmin@homigo.com` | `admin123` | Admin | 5TStN88AbN1JvZfheTz8N2cXbAqc |
| `john.admin@homigo.com` | `admin123` | Admin | KkT6eBa5EJ8tQBvqXetuW4jsBkkj |

### Custom Claims

Admin users have the following custom claims:
```json
{
  "admin": true,
  "role": "admin",
  "permissions": [
    "read",
    "write", 
    "delete",
    "manage_users",
    "manage_providers",
    "manage_services",
    "manage_orders"
  ]
}
```

### Security Rules

**Firestore Rules** (`firestore/firestore.rules`):
- Authenticated users can read/write their own documents
- Admin users (custom claim `admin: true`) have full access
- Public collections have limited read access

**Storage Rules** (`storage/storage.rules`):
- Authenticated users can upload to their own folders
- Admin users can access all buckets
- Public folders allow read-only access

---

## 📊 Data Models

### Firestore Collections

#### 1. **users** Collection
```typescript
{
  uid: string;                      // Firebase Auth UID
  email: string;
  firstName: string;
  lastName: string;
  phoneNumber: string;
  userType: 'customer' | 'provider';
  avatar: string;                   // Storage path
  address: {
    street: string;
    city: string;
    state: string;
    zipCode: string;
    country: string;
  };
  signupDate: timestamp;
  lastLogin: timestamp;
  isActive: boolean;
  verificationStatus: 'unverified' | 'verified' | 'rejected';
}
```

#### 2. **providers** Collection
```typescript
{
  uid: string;
  businessName: string;
  description: string;
  contactInfo: {
    email: string;
    phone: string;
    website?: string;
  };
  rating: number;                   // 0-5 stars
  serviceCategories: string[];      // Service IDs
  operatingHours: {
    [day]: { open: string; close: string };
  };
  verificationStatus: 'pending' | 'approved' | 'rejected';
  documents: string[];              // Storage paths
  logo: string;                     // Storage path
  portfolio: string[];              // Storage paths
  joinDate: timestamp;
  updatedAt: timestamp;
}
```

#### 3. **services** Collection
```typescript
{
  id: string;
  name: string;
  category: string;
  description: string;
  basePrice: number;
  icon: string;                     // Storage path
  createdAt: timestamp;
}
```

#### 4. **orders** Collection
```typescript
{
  id: string;
  customerId: string;
  providerId: string;
  serviceId: string;
  status: 'pending' | 'accepted' | 'completed' | 'cancelled';
  scheduledDate: timestamp;
  completedDate?: timestamp;
  totalPrice: number;
  paymentStatus: 'pending' | 'completed' | 'refunded';
  createdAt: timestamp;
}
```

#### 5. **disputes** Collection
```typescript
{
  id: string;
  orderId: string;
  customerId: string;
  providerId: string;
  reason: string;
  status: 'open' | 'resolved' | 'escalated';
  evidence: string[];              // Storage paths
  resolution?: string;
  createdAt: timestamp;
}
```

---

## 💾 Cloud Storage Structure

```
homigo-storage/
├── profiles/
│   ├── customers/
│   │   ├── {customerId}/avatar.jpg
│   │   └── {customerId}/documents/
│   └── providers/
│       ├── {providerId}/logo.jpg
│       └── {providerId}/documents/
│
├── services/
│   ├── {serviceId}/icon.svg
│   └── {serviceId}/images/
│
├── portfolios/
│   └── {providerId}/
│       ├── image1.jpg
│       ├── image2.jpg
│       └── ...
│
├── orders/
│   └── {orderId}/
│       ├── receipt.pdf
│       └── attachments/
│
├── disputes/
│   └── {disputeId}/
│       ├── evidence1.pdf
│       ├── evidence2.jpg
│       └── ...
│
└── chat/
    └── {conversationId}/
        └── attachments/
```

---

## 🚀 API Routes

### User Management

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/users` | List all users (paginated) |
| GET | `/api/users/[id]` | Get user details |
| PATCH | `/api/users/[id]` | Update user info |
| DELETE | `/api/users/[id]` | Delete user |

### Provider Management

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/providers` | List all providers (paginated) |
| GET | `/api/providers/[id]` | Get provider details |
| PATCH | `/api/providers/[id]` | Update provider (approve/reject/suspend) |
| DELETE | `/api/providers/[id]` | Delete provider |

### Authentication

**Client-side** (`firebase.ts`):
- Connects to Auth Emulator at `localhost:9099`
- Uses `browserLocalPersistence` for session persistence
- Sets up sign-in/sign-out functionality

**Server-side** (`firebaseAdmin.ts`):
- Initializes Admin SDK for emulator
- Verifies ID tokens from requests
- Sets/updates custom claims

---

## 🛠️ Key Scripts

### 1. `create-admin-users.js`
Creates 3 admin test accounts with full admin claims.
```bash
node firebase/create-admin-users.js
```
**Output**: Creates users if they don't exist, sets custom claims.

### 2. `set-admin-claims.js`
Sets or updates admin custom claims for specified emails.
```bash
node firebase/set-admin-claims.js
```
**Prerequisite**: User must have signed in at least once.

### 3. `import-seed-data.js`
Imports seed data from JSON files into Firestore emulator.
```bash
node firebase/import-seed-data.js
```
**Imports**:
- 7 test users
- 3 test providers
- 5 test services
- 4 test orders
- 1 test dispute
- 3 sample reviews

### 4. `upload-storage-samples.js`
Uploads sample images and documents to Storage emulator.
```bash
node firebase/upload-storage-samples.js
```
**Uploads**:
- Customer avatars (3 files)
- Provider logos (3 files)
- Service images (5 files)
- Portfolio images (multiple)
- Provider documents (certificates, licenses)
- Order receipts
- Dispute evidence
- And more...

---

## 🔄 Admin Panel Features

### Dashboard
- Overview statistics
- Recent orders
- System status

### Users Management
- List all users with pagination
- Filter by status (active/inactive/verified)
- View user details
- Deactivate/reactivate users
- View user documents

### Providers Management
- List all providers with ratings
- Approve/reject provider applications
- Suspend/reactivate providers
- View provider portfolios
- Manage provider documents

### Services Management
- View all services
- Manage service categories
- Update service pricing

### Orders Management
- View all orders
- Track order status
- Manage order details

---

## 📈 Data Flow

```
┌─────────────────┐
│  Admin Browser  │
└────────┬────────┘
         │ (HTTP)
         ▼
┌─────────────────────────────────┐
│  Next.js Admin App (Port 3001)  │
├─────────────────────────────────┤
│  Client-side Firebase SDK       │
│  (Auth, Firestore, Storage)     │
│  Auth Emulator: localhost:9099  │
│  Firestore: localhost:8080      │
│  Storage: localhost:9199        │
└────────┬────────────────────────┘
         │ (API Calls)
         ▼
┌─────────────────────────────────┐
│  Next.js API Routes             │
├─────────────────────────────────┤
│  Firebase Admin SDK             │
│  Server-side Operations         │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  Firebase Emulator Suite        │
├─────────────────────────────────┤
│  ✅ Auth     (localhost:9099)   │
│  ✅ Firestore (localhost:8080)  │
│  ✅ Storage  (localhost:9199)   │
│  ✅ Functions (localhost:5001)  │
└─────────────────────────────────┘
```

---

## 🔄 Deployment Considerations

When ready for production:

1. **Replace Emulator with Production Firebase**:
   - Create a Firebase project in Google Cloud Console
   - Update `firebase.json` with production credentials
   - Replace emulator connection strings with production endpoints

2. **Environment Variables**:
   - Set production API keys in `.env.production`
   - Configure OAuth consent screen
   - Set up Cloud Storage bucket

3. **Security Rules**:
   - Review and update Firestore rules for production data
   - Implement strict Storage access controls
   - Enable API authentication

4. **Deployment**:
   - Deploy Admin Panel to Firebase Hosting or Vercel
   - Deploy Cloud Functions to Firebase
   - Deploy customer/provider apps to app stores

---

## 📋 Seed Data Summary

**Pre-loaded Test Data**:
- 7 active users (mix of customers and providers)
- 3 service providers with ratings
- 5 different service categories
- 4 sample orders at various stages
- 1 active dispute
- 3 provider reviews

**Test Account Credentials**:
- Email: `mallyajit@homigoe.com`
- Password: `admin123`
- Custom Claims: Full admin access

---

## 🎯 System Status

| Component | Status | Notes |
|-----------|--------|-------|
| Firebase Emulator | ✅ Ready | All services running |
| Admin Panel | ✅ Running | Port 3001 |
| API Routes | ✅ Working | Emulator-aware |
| Authentication | ✅ Configured | Persistence enabled |
| Admin Claims | ✅ Set | Custom claims working |
| Firestore Data | ✅ Imported | 20+ documents |
| Storage Files | ✅ Uploaded | 18+ sample files |
| Security Rules | ✅ Updated | Emulator-compatible |

---

## 🚀 Next Steps

1. **Start the system** (see `OPERATIONS_GUIDE.md`)
2. **Sign in** with admin account
3. **Run admin claims script** to activate full access
4. **Verify** all admin features are working
5. **Access Emulator UI** to inspect data directly
6. **Review** API routes in browser Network tab (F12)

---

## 📞 Support

For issues or questions:
1. Check `OPERATIONS_GUIDE.md` for troubleshooting
2. Review `firestore-debug.log` for Firestore errors
3. Check browser Console (F12) for client-side errors
4. Visit Emulator UI: http://localhost:4000

---

**Last Updated**: October 26, 2025  
**System Version**: 1.0 (Fully Functional)  
**Status**: ✅ Production-Ready for Development
