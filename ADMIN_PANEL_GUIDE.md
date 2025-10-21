# 🚀 Homigo Admin Panel - Complete Setup Guide

**Last Updated:** October 21, 2025  
**Status:** ✅ Production Ready

---

## 📋 Quick Start

### Prerequisites
- Node.js v22+ (for Firebase Functions)
- npm or yarn
- Firebase CLI (`npm install -g firebase-tools`)

### 1. Install Dependencies

```powershell
# Install admin panel dependencies
cd apps\homigoadmin
npm install

# Install Firebase functions dependencies
cd ..\..\firebase\functions
npm install
npm run build
```

### 2. Start Development Servers

**Terminal 1 - Next.js Production Server:**
```powershell
cd apps\homigoadmin
npm run build      # Build the app (do this once)
npm run start      # Start production server on port 3000
```

**Terminal 2 - Firebase Emulators:**
```powershell
cd firebase
firebase emulators:start
```

### 3. Access Admin Panel

- **Via Emulator (Recommended):** http://127.0.0.1:5000
- **Direct Access (Development):** http://localhost:3000
- **Emulator UI:** http://localhost:4000

---

## 🎯 Architecture

### Tech Stack

**Frontend (Admin Panel):**
- Next.js 15.5.4 (React 19.1.0)
- Material-UI v7.3.4
- TypeScript 5
- Firebase SDK 12.3.0

**Backend (Firebase):**
- Firebase Functions (Node.js 22)
- Firebase Admin SDK 12.6.0
- Firestore (Database)
- Firebase Auth
- Firebase Storage
- Stripe Integration

### How It Works

```
User Request (http://127.0.0.1:5000)
        ↓
Firebase Hosting Emulator (Port 5000)
        ↓
adminProxy Cloud Function (Port 5001)
        ↓
Next.js Production Server (Port 3000)
        ↓
Admin Dashboard
```

---

## 🔧 Configuration

### Environment Variables

**File:** `apps/homigoadmin/.env.local`

```env
# Demo mode (no Firebase authentication required)
NEXT_PUBLIC_DEMO_MODE=true

# For production with real Firebase:
# NEXT_PUBLIC_FIREBASE_API_KEY=your-api-key
# NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
# NEXT_PUBLIC_FIREBASE_PROJECT_ID=your-project-id
# NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your-project.appspot.com
# NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your-sender-id
# NEXT_PUBLIC_FIREBASE_APP_ID=your-app-id
```

### Firebase Configuration

**File:** `firebase/firebase.json`

```json
{
  "hosting": {
    "public": "public",
    "rewrites": [{
      "source": "**",
      "function": {
        "functionId": "adminProxy",
        "region": "asia-south1"
      }
    }]
  },
  "emulators": {
    "hosting": { "port": 5000 },
    "functions": { "port": 5001 },
    "firestore": { "port": 8080 },
    "auth": { "port": 9099 },
    "storage": { "port": 9199 },
    "ui": { "enabled": true, "port": 4000 }
  }
}
```

---

## 🛠️ Development Workflow

### Making Changes

1. **Edit code** in `apps/homigoadmin/src/`
2. **Stop production server** (Ctrl+C in Terminal 1)
3. **Rebuild:**
   ```powershell
   cd apps\homigoadmin
   npm run build
   ```
4. **Restart:**
   ```powershell
   npm run start
   ```
5. **Refresh browser** at http://127.0.0.1:5000

**Note:** Firebase emulators can stay running during rebuilds.

### Hot Reload Development

For faster development with hot reload:

```powershell
cd apps\homigoadmin
npm run dev
```

Then access directly at http://localhost:3000 (not through emulator).

---

## 📦 Project Structure

```
Homigo/
├── apps/
│   ├── homigoadmin/          # Next.js Admin Panel
│   │   ├── src/
│   │   │   ├── app/          # Next.js App Router pages
│   │   │   ├── components/   # React components
│   │   │   ├── contexts/     # Auth & Theme contexts
│   │   │   ├── lib/          # Firebase & utilities
│   │   │   └── types/        # TypeScript types
│   │   ├── .env.local        # Environment variables
│   │   ├── next.config.ts    # Next.js configuration
│   │   └── package.json      # Dependencies
│   ├── customer_app/         # Flutter Customer App
│   └── provider_app/         # Flutter Provider App
│
├── firebase/
│   ├── functions/            # Cloud Functions
│   │   ├── src/
│   │   │   ├── index.ts      # Functions entry point
│   │   │   ├── adminProxy.ts # Admin panel proxy
│   │   │   ├── stripe/       # Payment integration
│   │   │   ├── notifications/# Push notifications
│   │   │   └── analytics/    # Analytics functions
│   │   └── package.json      # Functions dependencies
│   ├── firestore/
│   │   ├── firestore.rules   # Security rules
│   │   └── firestore.indexes.json
│   ├── storage/
│   │   └── storage.rules
│   └── firebase.json         # Firebase config
│
└── .mcp/                     # MCP Integration (optional)
```

---

## 🔒 Security

### Demo Mode

The admin panel runs in **demo mode** by default (no authentication required).

**To enable:**
- Set `NEXT_PUBLIC_DEMO_MODE=true` in `.env.local`

**Features in demo mode:**
- No Firebase authentication
- Mock user: `demo@homigo.com`
- All features accessible
- Perfect for development & testing

### Production Authentication

To enable real Firebase authentication:

1. **Remove demo mode:**
   ```env
   # Remove or set to false
   NEXT_PUBLIC_DEMO_MODE=false
   ```

2. **Add Firebase credentials:**
   ```env
   NEXT_PUBLIC_FIREBASE_API_KEY=your-actual-key
   NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
   NEXT_PUBLIC_FIREBASE_PROJECT_ID=your-project-id
   # ... other credentials
   ```

3. **Rebuild:**
   ```powershell
   cd apps\homigoadmin
   npm run build
   npm run start
   ```

### Admin Role

Users need the `admin` custom claim to access the admin panel:

```javascript
// Set admin claim using Firebase Admin SDK
admin.auth().setCustomUserClaims(uid, { admin: true });
```

---

## 🚀 Deployment to Production

### Step 1: Prepare Next.js Build

```powershell
cd apps\homigoadmin

# Set production environment variables in .env.local
# NEXT_PUBLIC_DEMO_MODE=false
# Add real Firebase credentials

# Build for production
npm run build
```

### Step 2: Deploy to Firebase Hosting

**Option A: Static Export (Recommended)**

1. **Configure Next.js for static export:**
   ```typescript
   // next.config.ts
   const nextConfig = {
     output: 'export',
     distDir: '../../firebase/public/admin',
   };
   ```

2. **Build and deploy:**
   ```powershell
   cd apps\homigoadmin
   npm run build
   
   cd ..\..\firebase
   firebase deploy --only hosting
   ```

**Option B: Cloud Functions Proxy**

1. **Update adminProxy for production:**
   ```typescript
   // Set ADMIN_PROD_URL environment variable
   firebase functions:config:set admin.prod.url="https://your-nextjs-host.com"
   ```

2. **Deploy:**
   ```powershell
   cd firebase
   firebase deploy --only functions,hosting
   ```

### Step 3: Configure Domain (Optional)

```powershell
firebase hosting:sites:create homigo-admin
firebase target:apply hosting admin homigo-admin
firebase deploy --only hosting:admin
```

---

## 🐛 Troubleshooting

### Issue: Blank Page Through Emulator

**Symptoms:**
- Works on http://localhost:3000
- Blank page on http://127.0.0.1:5000

**Solutions:**

1. **Ensure Next.js is in production mode:**
   ```powershell
   cd apps\homigoadmin
   npm run build
   npm run start  # NOT npm run dev
   ```

2. **Check .env.local exists:**
   ```powershell
   # Should contain:
   # NEXT_PUBLIC_DEMO_MODE=true
   Test-Path apps\homigoadmin\.env.local
   ```

3. **Verify Firebase functions are built:**
   ```powershell
   cd firebase\functions
   npm run build
   ```

4. **Check emulator logs:**
   - Look for `adminProxy` function initialization
   - Check for 200 status codes (not 404 or 502)

5. **Hard refresh browser:**
   - `Ctrl + Shift + R` or `Ctrl + F5`

### Issue: Port Already in Use

```powershell
# Kill process on port 3000
Get-NetTCPConnection -LocalPort 3000 | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }

# Kill Java processes (Firebase emulator)
Get-Process java -ErrorAction SilentlyContinue | Stop-Process -Force
```

### Issue: Build Fails

```powershell
# Clean install
cd apps\homigoadmin
Remove-Item -Recurse -Force node_modules, .next
npm install
npm run build
```

### Issue: Functions Not Deploying

```powershell
cd firebase\functions
Remove-Item -Recurse -Force node_modules, lib
npm install
npm run build

# Test locally first
cd ..
firebase emulators:start
```

---

## 📊 Performance

### Build Output

```
Route (app)                Size      First Load JS
├ ○ /                      5 KB      261 KB
├ ○ /dashboard            103 KB     409 KB
├ ○ /providers            10 KB      480 KB
├ ○ /services             5 KB       459 KB
├ ○ /users                10 KB      481 KB
├ ○ /bookings             13 KB      518 KB
├ ○ /disputes             8 KB       473 KB
└ λ /api/*                154 B      102 KB

○ Static (pre-rendered)
λ Server-rendered on demand
```

### Optimization Tips

1. **Use production mode** for testing through emulator
2. **Enable caching** in Firebase Hosting
3. **Optimize images** (already configured)
4. **Code splitting** (automatic with Next.js)
5. **Lazy load components** for faster initial load

---

## 🔄 Version Compatibility

### Current Versions

| Package | Version | Notes |
|---------|---------|-------|
| Node.js | 22.x | Required for Firebase Functions |
| Next.js | 15.5.4 | Latest stable |
| React | 19.1.0 | Latest |
| MUI | 7.3.4 | Material-UI |
| Firebase | 12.3.0 | Client SDK |
| Firebase Admin | 12.6.0 | Server SDK |
| TypeScript | 5.x | Latest |

### Upgrade Notes

- **Node.js 22** required for Firebase Functions (specified in `firebase.json`)
- **React 19** is latest stable - all dependencies compatible
- **Next.js 15** uses App Router (not Pages Router)
- **MUI v7** latest - uses new emotion styling

---

## 🎯 Key Features

### Admin Dashboard
- ✅ User management
- ✅ Provider verification
- ✅ Service category management
- ✅ Booking oversight
- ✅ Dispute resolution
- ✅ Analytics & reporting
- ✅ Real-time data updates

### Technical Features
- ✅ Server-side rendering (SSR)
- ✅ Demo mode for development
- ✅ Firebase authentication
- ✅ Role-based access control
- ✅ Responsive design (mobile-friendly)
- ✅ Dark mode support
- ✅ Error boundaries
- ✅ Loading states
- ✅ Type-safe with TypeScript

---

## 📝 Scripts Reference

### Admin Panel (`apps/homigoadmin`)

```powershell
npm run dev      # Development with hot reload (port 3000)
npm run build    # Production build
npm run start    # Start production server
npm run lint     # Run ESLint
npm run test     # Run tests
```

### Firebase Functions

```powershell
npm run build    # Compile TypeScript
npm run serve    # Build & start emulators
```

### Firebase CLI

```powershell
firebase emulators:start           # Start all emulators
firebase emulators:start --only hosting,functions  # Specific emulators
firebase deploy                    # Deploy everything
firebase deploy --only hosting     # Deploy hosting only
firebase deploy --only functions   # Deploy functions only
```

---

## 🔗 Important URLs

### Development (Emulator)
- Admin Panel: http://127.0.0.1:5000
- Next.js Direct: http://localhost:3000
- Emulator UI: http://localhost:4000
- Firestore: http://localhost:8080
- Auth: http://localhost:9099

### Production
- Will be: https://your-project.web.app
- Or custom domain: https://admin.homigo.com

---

## ✅ Pre-Deployment Checklist

Before deploying to production:

- [ ] Remove `NEXT_PUBLIC_DEMO_MODE=true` from `.env.local`
- [ ] Add real Firebase credentials to `.env.local`
- [ ] Build successfully: `npm run build`
- [ ] Test on emulator: http://127.0.0.1:5000
- [ ] Configure Firestore security rules
- [ ] Set up Firebase Auth admin users
- [ ] Configure custom domain (optional)
- [ ] Set up CI/CD (optional)
- [ ] Enable Firebase Hosting caching
- [ ] Test authentication flow
- [ ] Verify all features work in production mode

---

## 🆘 Support & Resources

### Documentation
- [Next.js Docs](https://nextjs.org/docs)
- [Firebase Docs](https://firebase.google.com/docs)
- [Material-UI Docs](https://mui.com/)
- [React Docs](https://react.dev/)

### Firebase Console
- Project: https://console.firebase.google.com/

### Logs & Monitoring
- Firebase Console → Functions → Logs
- Firebase Console → Hosting → Usage
- Emulator UI: http://localhost:4000

---

## 🎉 Success!

You're now ready to:
1. ✅ Run the admin panel locally through Firebase emulator
2. ✅ Develop with hot reload (direct access)
3. ✅ Test with production build (emulator proxy)
4. ✅ Deploy to Firebase Hosting (production)

**Current Status:** 🟢 **FULLY OPERATIONAL**

Access your admin panel at: **http://127.0.0.1:5000**

---

*For MCP integration details, see `.mcp/README.md`*  
*For specific feature documentation, check the relevant component files*
