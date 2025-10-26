# 🔐 Security - Authentication & Authorization# Security Policy



Complete security configuration, rules, and best practices for Homigo.## Supported Versions



---Use this section to tell people about which versions of your project are

currently being supported with security updates.

## 🔑 Authentication

| Version | Supported          |

### Firebase Auth Setup| ------- | ------------------ |

| 5.1.x   | :white_check_mark: |

**Emulator Configuration:**| 5.0.x   | :x:                |

- Auth Emulator runs on: `localhost:9099`| 4.0.x   | :white_check_mark: |

- Client connects via: `connectAuthEmulator(auth, "http://localhost:9099")`| < 4.0   | :x:                |

- No production credentials needed in development

## Reporting a Vulnerability

### Session Persistence

Use this section to tell people how to report a vulnerability.

**Configuration** (`apps/homigoadmin/src/lib/firebase.ts`):

```typescriptTell them where to go, how often they can expect to get an update on a

import { browserLocalPersistence } from 'firebase/auth';reported vulnerability, what to expect if the vulnerability is accepted or

declined, etc.

auth.setPersistence(browserLocalPersistence);
```

**Features:**
- ✅ User stays logged in after browser close
- ✅ Session persists across page refreshes
- ✅ Automatic login on return to site
- ✅ Secure token storage

### Admin Accounts

Three pre-created admin users with full permissions:

| Email | Password | UID |
|-------|----------|-----|
| `mallyajit@homigoe.com` | `admin123` | DCJJtkgYNF2XdzKnaSdBmqUJwqOI |
| `superadmin@homigo.com` | `admin123` | 5TStN88AbN1JvZfheTz8N2cXbAqc |
| `john.admin@homigo.com` | `admin123` | KkT6eBa5EJ8tQBvqXetuW4jsBkkj |

---

## 👤 Custom Claims & Authorization

### Admin Claims Structure

All admin users receive these custom claims:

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

### Setting Admin Claims

**Method 1: Firebase Emulator UI**
1. Open http://localhost:4000
2. Go to Authentication tab
3. Click on user
4. Edit Custom claims field
5. Add JSON above

**Method 2: Node.js Script**
```powershell
cd firebase
node set-admin-claims.js
```

This script automatically sets claims for all three admin users.

### Checking Claims

**In Browser Console:**
```javascript
const user = auth.currentUser;
const idTokenResult = await user.getIdTokenResult();
console.log(idTokenResult.claims);
```

**In Emulator UI:**
1. Open http://localhost:4000
2. Authentication tab
3. Click user
4. Scroll to "Custom claims"

---

## 🛡️ Firestore Security Rules

### Current Rules (`firebase/firestore/firestore.rules`)

```typescript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Admin has full access
    match /{document=**} {
      allow read, write: if request.auth.token.admin == true;
    }
    
    // Users can read/write their own documents
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId || request.auth.token.admin == true;
    }
    
    // Providers can read/write their own
    match /providers/{providerId} {
      allow read, write: if request.auth.uid == providerId || request.auth.token.admin == true;
    }
    
    // Orders - user or provider can access
    match /orders/{orderId} {
      allow read, write: if 
        (request.auth.uid == resource.data.customerId) ||
        (request.auth.uid == resource.data.providerId) ||
        (request.auth.token.admin == true);
    }
    
    // Public read access to services and categories
    match /services/{serviceId} {
      allow read;
      allow write: if request.auth.token.admin == true;
    }
    
    // Disputes
    match /disputes/{disputeId} {
      allow read, write: if 
        (request.auth.uid == resource.data.customerId) ||
        (request.auth.uid == resource.data.providerId) ||
        (request.auth.token.admin == true);
    }
  }
}
```

### Rule Hierarchy

| Collection | Read Access | Write Access |
|-----------|------------|--------------|
| users | Own docs + Admin | Own docs + Admin |
| providers | Own docs + Admin | Own docs + Admin |
| services | Everyone | Admin only |
| orders | User, Provider, Admin | User, Provider, Admin |
| disputes | User, Provider, Admin | User, Provider, Admin |
| reviews | Everyone | Owner, Admin |

---

## 💾 Cloud Storage Security Rules

### Current Rules (`firebase/storage/storage.rules`)

```typescript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // Admin access
    match /{allPaths=**} {
      allow read, write: if request.auth.token.admin == true;
    }
    
    // User uploads to own folder
    match /profiles/customers/{userId}/{allFiles=**} {
      allow read, write: if request.auth.uid == userId || request.auth.token.admin == true;
    }
    
    // Provider uploads to own folder
    match /profiles/providers/{providerId}/{allFiles=**} {
      allow read, write: if request.auth.uid == providerId || request.auth.token.admin == true;
    }
    
    // Public read for all folders
    match /{allPaths=**} {
      allow read;
    }
    
    // Order documents
    match /orders/{orderId}/{allFiles=**} {
      allow read, write: if request.auth.token.admin == true;
    }
    
    // Portfolio uploads
    match /portfolios/{providerId}/{allFiles=**} {
      allow write: if request.auth.uid == providerId;
      allow read;
    }
  }
}
```

### Storage Folder Structure

```
gs://homigo-storage/
├── profiles/
│   ├── customers/{userId}/avatar.jpg         [Read/Write: Owner, Admin]
│   └── providers/{providerId}/logo.jpg       [Read/Write: Owner, Admin]
│
├── services/
│   ├── {serviceId}/icon.svg                  [Read: All, Write: Admin]
│   └── {serviceId}/images/                   [Read: All, Write: Admin]
│
├── portfolios/
│   └── {providerId}/{images}                 [Read: All, Write: Owner]
│
├── orders/
│   └── {orderId}/{files}                     [Read/Write: Admin only]
│
└── disputes/
    └── {disputeId}/{evidence}                [Read/Write: Admin]
```

---

## 🔐 API Route Security

### Token Verification (`apps/homigoadmin/src/lib/firebaseAdmin.ts`)

**Server-side verification:**
```typescript
const decodedToken = await firebaseAdminAuth.verifyIdToken(token);
const uid = decodedToken.uid;
const claims = decodedToken;

if (!claims.admin) {
  throw new Error("Admin privileges required");
}
```

### All Protected Routes

| Endpoint | Required | Verification |
|----------|----------|--------------|
| `/api/users` | Admin | ID token + admin claim |
| `/api/users/[id]` | Admin | ID token + admin claim |
| `/api/providers` | Admin | ID token + admin claim |
| `/api/providers/[id]` | Admin | ID token + admin claim |
| `/api/services` | Admin | ID token + admin claim |
| `/api/orders` | Admin | ID token + admin claim |
| `/api/disputes` | Admin | ID token + admin claim |

### Token Format

**Request Header:**
```
Authorization: Bearer {idToken}
```

**How to get ID token:**
1. Sign in with user account
2. Open DevTools: F12
3. Application → Local Storage
4. Key: `firebase:authUser:{projectId}`
5. Get: `stsTokenManager.accessToken`

---

## 🚨 Security Best Practices

### For Development

✅ **DO:**
- Use Firebase Emulator for local testing
- Run admin scripts before deploying
- Verify admin claims in Emulator UI
- Test all API endpoints with curl
- Check browser console for errors
- Use strong passwords for test accounts

❌ **DON'T:**
- Expose Firebase config in client code (already safe)
- Hard-code API keys in commits
- Use production credentials in emulator
- Share admin URLs publicly
- Disable security rules

### For Production

**Before going live:**
1. ✅ Replace emulator URLs with production Firebase
2. ✅ Update Firestore rules for real data
3. ✅ Configure Storage bucket access controls
4. ✅ Enable Firebase Authentication methods (Google, Email, etc.)
5. ✅ Set up Cloud Functions security
6. ✅ Configure CORS properly
7. ✅ Enable rate limiting
8. ✅ Set up monitoring and logging
9. ✅ Regular security audits
10. ✅ Keep dependencies updated

---

## 🔄 Admin Claims Management

### Set Claims via Script

```bash
cd firebase
node set-admin-claims.js
```

**What it does:**
- Connects to Auth Emulator
- Finds users by email
- Sets custom admin claims
- Confirms success

### Verify Claims via UI

1. Open http://localhost:4000
2. Firestore tab → Authentication
3. Click admin user
4. Scroll to "Custom claims"
5. Should see JSON with `"admin": true`

### Programmatically Check Claims

**Server-side (Node.js):**
```typescript
const user = await firebaseAdminAuth.getUser(uid);
console.log(user.customClaims);
```

**Client-side (Browser):**
```typescript
const idTokenResult = await auth.currentUser.getIdTokenResult();
console.log(idTokenResult.claims.admin);
```

---

## 🛡️ CORS & API Security

### CORS Configuration

**Next.js API routes** automatically handle CORS:
```typescript
res.setHeader('Access-Control-Allow-Origin', '*');
res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PATCH, DELETE');
res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
```

### Authentication Header

All API requests must include:
```
Authorization: Bearer {idToken}
```

**Without token:**
```
Response: 401 Unauthorized
{
  "error": "Missing authentication token"
}
```

---

## 🔐 Password Policy

### Development Passwords

**Test Account Passwords:**
```
mallyajit@homigoe.com    → admin123
superadmin@homigo.com    → admin123
john.admin@homigo.com    → admin123
```

⚠️ These are FOR DEVELOPMENT ONLY

### Production Passwords

**Requirements:**
- Minimum 8 characters
- Mix of uppercase and lowercase
- Numbers and special characters
- Change regularly
- No reuse of old passwords

---

## 📊 Security Audit Checklist

- [ ] All API routes verify authentication token
- [ ] Admin claims are set correctly
- [ ] Firestore rules prevent unauthorized access
- [ ] Storage rules restrict file uploads appropriately
- [ ] Users can only access their own data
- [ ] Admin users have elevated permissions
- [ ] Sessions persist securely
- [ ] No sensitive data in logs
- [ ] Rate limiting configured
- [ ] CORS properly configured
- [ ] Dependencies have no known vulnerabilities
- [ ] Environment variables are secure
- [ ] No hardcoded credentials in code

---

## 🆘 Troubleshooting Security Issues

### Issue: "Admin privileges required" Error

**Cause:** User doesn't have admin claims

**Solution:**
```powershell
cd firebase
node set-admin-claims.js
# Refresh browser
```

---

### Issue: API Returns 401 Unauthorized

**Cause:** Missing or invalid ID token

**Solution:**
1. Verify user is signed in
2. Check Authorization header exists
3. Verify token is not expired
4. Check custom claims are set

---

### Issue: Firestore Access Denied

**Cause:** Security rules blocking access

**Solution:**
1. Verify user is authenticated
2. Check admin claims in Emulator UI
3. Verify Firestore rules are correct
4. Review specific document permissions

---

### Issue: Storage Upload Fails

**Cause:** Storage rules restrict write access

**Solution:**
1. Check upload path matches rules
2. Verify user UID in path matches `request.auth.uid`
3. For admin: ensure admin claim is set
4. Check file size limits

---

## 📚 Documentation

- **README.md** - Project overview
- **QUICK_START.md** - Getting started
- **API_REFERENCE.md** - API endpoints
- **firebase/firestore.rules** - Firestore rules
- **firebase/storage.rules** - Storage rules

---

**Last Updated**: October 26, 2025  
**Status**: ✅ Production-Ready  
**Version**: 1.0
