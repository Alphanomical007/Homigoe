# 📋 API Reference - Complete Documentation

Complete API endpoints, data models, and request/response examples for the Homigo admin panel and Firebase functions.

---

## 🎯 API Base URL

```
http://localhost:3000/api
```

**Authentication:**
All endpoints require:
```
Authorization: Bearer {idToken}
```

Get ID token:
1. Sign in at http://localhost:3000
2. Open DevTools (F12) → Application
3. Local Storage → Look for `firebase:authUser:...`
4. Copy `stsTokenManager.accessToken`

---

## 👥 Users API

### GET /api/users - List All Users

**Endpoint:**
```
GET /api/users?page=1&limit=10
```

**Query Parameters:**
| Name | Type | Default | Description |
|------|------|---------|-------------|
| page | number | 1 | Page number |
| limit | number | 10 | Records per page |

**Request:**
```bash
curl http://localhost:3000/api/users \
  -H "Authorization: Bearer {idToken}"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": "user-1",
      "uid": "firebase-uid-1",
      "email": "customer1@example.com",
      "firstName": "John",
      "lastName": "Doe",
      "phoneNumber": "+1234567890",
      "userType": "customer",
      "avatar": "gs://bucket/profiles/customers/user-1/avatar.jpg",
      "address": {
        "street": "123 Main St",
        "city": "San Francisco",
        "state": "CA",
        "zipCode": "94105",
        "country": "USA"
      },
      "signupDate": "2025-10-01T10:30:00Z",
      "lastLogin": "2025-10-26T09:15:00Z",
      "isActive": true,
      "verificationStatus": "verified"
    }
  ],
  "total": 7,
  "page": 1,
  "limit": 10
}
```

**Error Responses:**
```json
// 401 Unauthorized
{
  "error": "Missing authentication token"
}

// 403 Forbidden
{
  "error": "Admin privileges required"
}
```

---

### GET /api/users/[id] - Get User Details

**Endpoint:**
```
GET /api/users/{userId}
```

**Request:**
```bash
curl http://localhost:3000/api/users/user-1 \
  -H "Authorization: Bearer {idToken}"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "user-1",
    "uid": "firebase-uid-1",
    "email": "customer1@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "phoneNumber": "+1234567890",
    "userType": "customer",
    "avatar": "gs://bucket/profiles/customers/user-1/avatar.jpg",
    "address": {
      "street": "123 Main St",
      "city": "San Francisco",
      "state": "CA",
      "zipCode": "94105",
      "country": "USA"
    },
    "signupDate": "2025-10-01T10:30:00Z",
    "lastLogin": "2025-10-26T09:15:00Z",
    "isActive": true,
    "verificationStatus": "verified"
  }
}
```

---

### PATCH /api/users/[id] - Update User

**Endpoint:**
```
PATCH /api/users/{userId}
```

**Request Body:**
```json
{
  "firstName": "Jane",
  "lastName": "Smith",
  "isActive": true,
  "verificationStatus": "verified"
}
```

**Request:**
```bash
curl -X PATCH http://localhost:3000/api/users/user-1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{
    "firstName": "Jane",
    "verificationStatus": "verified"
  }'
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "User updated successfully",
  "data": {
    "id": "user-1",
    "firstName": "Jane",
    "verificationStatus": "verified",
    "updatedAt": "2025-10-26T10:30:00Z"
  }
}
```

---

### DELETE /api/users/[id] - Delete User

**Endpoint:**
```
DELETE /api/users/{userId}
```

**Request:**
```bash
curl -X DELETE http://localhost:3000/api/users/user-1 \
  -H "Authorization: Bearer {idToken}"
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "User deleted successfully"
}
```

---

## 🏢 Providers API

### GET /api/providers - List All Providers

**Endpoint:**
```
GET /api/providers?page=1&limit=10&status=pending
```

**Query Parameters:**
| Name | Type | Description |
|------|------|-------------|
| page | number | Page number (default: 1) |
| limit | number | Records per page (default: 10) |
| status | string | Filter by status: pending, approved, rejected, suspended |

**Request:**
```bash
curl http://localhost:3000/api/providers \
  -H "Authorization: Bearer {idToken}"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": "provider-1",
      "uid": "firebase-uid-prov-1",
      "businessName": "ABC Cleaning Services",
      "name": "ABC Cleaning Services",
      "description": "Professional cleaning for homes and offices",
      "contactInfo": {
        "email": "abc@cleaningservices.com",
        "phone": "+1234567890",
        "website": "https://abc-cleaning.com"
      },
      "rating": 4.5,
      "averageRating": 4.5,
      "serviceCategory": "Cleaning",
      "serviceCategories": ["Cleaning", "Laundry"],
      "operatingHours": {
        "monday": { "open": "08:00", "close": "18:00" },
        "tuesday": { "open": "08:00", "close": "18:00" }
      },
      "verificationStatus": "pending",
      "logo": "gs://bucket/profiles/providers/provider-1/logo.jpg",
      "documents": [
        "gs://bucket/profiles/providers/provider-1/license.pdf",
        "gs://bucket/profiles/providers/provider-1/insurance.pdf"
      ],
      "portfolio": [
        "gs://bucket/portfolios/provider-1/work1.jpg",
        "gs://bucket/portfolios/provider-1/work2.jpg"
      ],
      "joinDate": "2025-10-01T10:30:00Z",
      "updatedAt": "2025-10-26T10:30:00Z"
    }
  ],
  "total": 3,
  "page": 1,
  "limit": 10
}
```

---

### GET /api/providers/[id] - Get Provider Details

**Endpoint:**
```
GET /api/providers/{providerId}
```

**Request:**
```bash
curl http://localhost:3000/api/providers/provider-1 \
  -H "Authorization: Bearer {idToken}"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "provider-1",
    "uid": "firebase-uid-prov-1",
    "businessName": "ABC Cleaning Services",
    "name": "ABC Cleaning Services",
    "description": "Professional cleaning for homes and offices",
    "contactInfo": {
      "email": "abc@cleaningservices.com",
      "phone": "+1234567890",
      "website": "https://abc-cleaning.com"
    },
    "rating": 4.5,
    "averageRating": 4.5,
    "verificationStatus": "pending",
    "documents": ["gs://bucket/..."],
    "joinDate": "2025-10-01T10:30:00Z",
    "updatedAt": "2025-10-26T10:30:00Z"
  }
}
```

---

### PATCH /api/providers/[id] - Update Provider (Approve/Reject/Suspend)

**Endpoint:**
```
PATCH /api/providers/{providerId}
```

**Key Update Fields:**

#### Approve Provider
```json
{
  "verificationStatus": "approved"
}
```

#### Reject Provider
```json
{
  "verificationStatus": "rejected",
  "rejectionReason": "Missing required documentation"
}
```

#### Suspend Provider
```json
{
  "verificationStatus": "suspended",
  "suspensionReason": "Policy violation"
}
```

**Request - Approve:**
```bash
curl -X PATCH http://localhost:3000/api/providers/provider-1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{
    "verificationStatus": "approved"
  }'
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Provider updated successfully",
  "data": {
    "id": "provider-1",
    "verificationStatus": "approved",
    "updatedAt": "2025-10-26T10:35:00Z"
  }
}
```

**Request - Reject:**
```bash
curl -X PATCH http://localhost:3000/api/providers/provider-1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{
    "verificationStatus": "rejected"
  }'
```

**Request - Suspend:**
```bash
curl -X PATCH http://localhost:3000/api/providers/provider-1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{
    "verificationStatus": "suspended"
  }'
```

---

### DELETE /api/providers/[id] - Delete Provider

**Endpoint:**
```
DELETE /api/providers/{providerId}
```

**Request:**
```bash
curl -X DELETE http://localhost:3000/api/providers/provider-1 \
  -H "Authorization: Bearer {idToken}"
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Provider deleted successfully"
}
```

---

## 🛠️ Services API

### GET /api/services - List All Services

**Endpoint:**
```
GET /api/services?page=1&limit=10
```

**Request:**
```bash
curl http://localhost:3000/api/services \
  -H "Authorization: Bearer {idToken}"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": "service-1",
      "name": "General Cleaning",
      "category": "Cleaning",
      "description": "Regular home cleaning services",
      "basePrice": 50,
      "icon": "gs://bucket/services/service-1/icon.svg",
      "createdAt": "2025-10-01T10:30:00Z"
    },
    {
      "id": "service-2",
      "name": "Deep Cleaning",
      "category": "Cleaning",
      "description": "Intensive deep cleaning",
      "basePrice": 100,
      "icon": "gs://bucket/services/service-2/icon.svg",
      "createdAt": "2025-10-01T10:30:00Z"
    }
  ],
  "total": 5,
  "page": 1,
  "limit": 10
}
```

---

### GET /api/services/[id] - Get Service Details

**Endpoint:**
```
GET /api/services/{serviceId}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "service-1",
    "name": "General Cleaning",
    "category": "Cleaning",
    "description": "Regular home cleaning services",
    "basePrice": 50,
    "icon": "gs://bucket/services/service-1/icon.svg",
    "createdAt": "2025-10-01T10:30:00Z"
  }
}
```

---

## 📦 Orders API

### GET /api/orders - List All Orders

**Endpoint:**
```
GET /api/orders?page=1&limit=10&status=pending
```

**Query Parameters:**
| Name | Type | Description |
|------|------|-------------|
| status | string | Filter: pending, accepted, completed, cancelled |

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": "order-1",
      "customerId": "user-1",
      "providerId": "provider-1",
      "serviceId": "service-1",
      "status": "pending",
      "scheduledDate": "2025-10-28T14:00:00Z",
      "completedDate": null,
      "totalPrice": 50,
      "paymentStatus": "pending",
      "createdAt": "2025-10-26T10:30:00Z"
    }
  ],
  "total": 4,
  "page": 1,
  "limit": 10
}
```

---

## 🚨 Disputes API

### GET /api/disputes - List All Disputes

**Endpoint:**
```
GET /api/disputes?page=1&limit=10&status=open
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": "dispute-1",
      "orderId": "order-1",
      "customerId": "user-1",
      "providerId": "provider-1",
      "reason": "Service not completed",
      "status": "open",
      "evidence": ["gs://bucket/disputes/dispute-1/evidence1.pdf"],
      "resolution": null,
      "createdAt": "2025-10-26T10:30:00Z"
    }
  ],
  "total": 1,
  "page": 1,
  "limit": 10
}
```

---

### PATCH /api/disputes/[id]/refund - Process Refund

**Endpoint:**
```
PATCH /api/disputes/{disputeId}/refund
```

**Request Body:**
```json
{
  "status": "resolved",
  "resolution": "Full refund processed"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Refund processed successfully",
  "data": {
    "id": "dispute-1",
    "status": "resolved",
    "resolution": "Full refund processed",
    "updatedAt": "2025-10-26T10:40:00Z"
  }
}
```

---

## 📊 Data Models

### User Model
```typescript
{
  id: string;
  uid: string;                    // Firebase Auth UID
  email: string;
  firstName: string;
  lastName: string;
  phoneNumber: string;
  userType: 'customer' | 'provider';
  avatar: string;                 // Storage URL
  address: {
    street: string;
    city: string;
    state: string;
    zipCode: string;
    country: string;
  };
  signupDate: Timestamp;
  lastLogin: Timestamp;
  isActive: boolean;
  verificationStatus: 'unverified' | 'verified' | 'rejected';
}
```

### Provider Model
```typescript
{
  id: string;
  uid: string;
  businessName: string;
  name: string;
  description: string;
  contactInfo: {
    email: string;
    phone: string;
    website?: string;
  };
  rating: number;               // 0-5 stars
  averageRating: number;        // 0-5 stars
  serviceCategories: string[];
  serviceCategory: string;      // Primary category
  operatingHours: {
    [day]: { open: string; close: string }
  };
  verificationStatus: 'pending' | 'approved' | 'rejected' | 'suspended';
  documents: string[];          // Storage URLs
  logo: string;                 // Storage URL
  portfolio: string[];          // Storage URLs
  joinDate: Timestamp;
  updatedAt: Timestamp;
}
```

### Service Model
```typescript
{
  id: string;
  name: string;
  category: string;
  description: string;
  basePrice: number;
  icon: string;                 // Storage URL
  createdAt: Timestamp;
}
```

### Order Model
```typescript
{
  id: string;
  customerId: string;
  providerId: string;
  serviceId: string;
  status: 'pending' | 'accepted' | 'completed' | 'cancelled';
  scheduledDate: Timestamp;
  completedDate?: Timestamp;
  totalPrice: number;
  paymentStatus: 'pending' | 'completed' | 'refunded';
  createdAt: Timestamp;
}
```

---

## 🔄 Firebase Functions

### Available Functions

| Function | Trigger | Purpose |
|----------|---------|---------|
| `onUserCreate` | Auth user created | Initialize user document |
| `onProviderApprove` | Provider status updated | Send approval notification |
| `onOrderComplete` | Order completed | Update earnings |
| `onDisputeResolved` | Dispute resolved | Process refund |

All functions run on the emulator at: `localhost:5001`

---

## 🧪 Testing Tips

### cURL Examples

**Get all providers:**
```bash
curl http://localhost:3000/api/providers \
  -H "Authorization: Bearer {idToken}"
```

**Approve provider:**
```bash
curl -X PATCH http://localhost:3000/api/providers/provider-1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {idToken}" \
  -d '{"verificationStatus": "approved"}'
```

**Get users with pagination:**
```bash
curl "http://localhost:3000/api/users?page=1&limit=5" \
  -H "Authorization: Bearer {idToken}"
```

---

## 📚 Documentation

- **README.md** - Project overview
- **QUICK_START.md** - Getting started
- **SECURITY.md** - Security rules
- **firebase/README.md** - Firebase configuration

---

**Last Updated**: October 26, 2025  
**Status**: ✅ Production-Ready  
**Version**: 1.0
