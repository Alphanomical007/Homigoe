# Homigoe Project Documentation

**Last Updated:** October 28, 2025

This document consolidates all technical documentation, setup guides, implementation summaries, and feature documentation for the Homigoe service marketplace platform.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture & Technology Stack](#architecture--technology-stack)
3. [Setup & Installation](#setup--installation)
4. [Firebase & Emulator Setup](#firebase--emulator-setup)
5. [Features Implemented](#features-implemented)
6. [Security Guidelines](#security-guidelines)
7. [Payment Integration](#payment-integration)
8. [Production Readiness](#production-readiness)
9. [Troubleshooting](#troubleshooting)
10. [Implementation Roadmap](#implementation-roadmap)

---

## Project Overview

Homigoe is an on-demand, hyper-local service platform connecting users with reliable local service providers. The platform consists of three main applications:

- **Customer App** (Flutter): Service discovery, booking, chat, wallet, ratings
- **Provider App** (Flutter): Job management, earnings tracking, notifications
- **Admin Panel** (Next.js): Analytics, user management, service catalog

### Monorepo Structure

```
Homigoe/
├── apps/
│   ├── customer_app/      # Flutter - Customer mobile app
│   ├── provider_app/      # Flutter - Provider mobile app
│   └── homigoeadmin/      # Next.js - Admin web panel
├── firebase/              # Firebase emulator configs, seed data
├── cloud_functions/       # Firebase Cloud Functions
├── project_summary/       # Technical documentation
└── scripts/              # Utility scripts
```

---

## Architecture & Technology Stack

### Frontend
- **Mobile Apps**: Flutter (Dart)
  - State Management: Riverpod
  - UI: Material Design 3
  - Navigation: GoRouter
  
- **Admin Panel**: Next.js 14 (TypeScript)
  - Framework: React 18
  - Styling: Tailwind CSS
  - Components: shadcn/ui

### Backend
- **Firebase Platform**:
  - Firestore (Database)
  - Authentication
  - Cloud Functions
  - Cloud Storage
  - FCM (Push Notifications)

### Development Tools
- Firebase Emulator Suite (local development)
- Hot reload for rapid development
- VS Code with Flutter/React extensions

---

## Setup & Installation

### Prerequisites

- **Node.js**: v18+ (v22.17.0 recommended)
- **Flutter**: v3.x
- **Firebase CLI**: Latest version
- **Git**: For version control

### Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/Alphanomical007/Homigo.git
   cd Homigo
   ```

2. **Install Firebase dependencies**
   ```bash
   cd firebase
   npm ci
   ```

3. **Install Admin Panel dependencies**
   ```bash
   cd ../apps/homigoadmin
   npm install
   ```

4. **Install Flutter dependencies**
   ```bash
   cd ../customer_app
   flutter pub get
   
   cd ../provider_app
   flutter pub get
   ```

5. **Start Firebase Emulator**
   ```bash
   cd ../../firebase
   firebase emulators:start --import=./saved --export-on-exit=./saved
   ```

6. **Run Applications**
   - Customer App: `flutter run` in `apps/customer_app/`
   - Provider App: `flutter run` in `apps/provider_app/`
   - Admin Panel: `npm run dev` in `apps/homigoadmin/`

---

## Firebase & Emulator Setup

### Emulator Configuration

The Firebase Emulator Suite is configured to run on:
- **Firestore**: localhost:8085
- **Authentication**: localhost:9099
- **Functions**: localhost:5001
- **Storage**: localhost:9199
- **UI**: localhost:4000

### Data Import/Export

**Reset and Import Seed Data:**
```bash
cd firebase
node reset-and-import.js
```

This script:
- Imports 9 users (3 customers, 6 providers)
- Creates 5 service categories
- Generates 60 diverse bookings
- Adds 10 disputes
- Initializes dashboard statistics cache

**Create Auth Users:**
```bash
node create-auth-users.js
```

### Emulator Data Persistence

Data is automatically exported to `firebase/saved/` on emulator shutdown and imported on startup.

**Manual Export:**
```bash
firebase emulators:export ./saved
```

---

## Features Implemented

### Customer App Features
✅ Service discovery and search
✅ Service booking with date/time selection
✅ Real-time chat with providers
✅ Wallet integration
✅ Ratings and reviews
✅ Order history and tracking
✅ Profile management
✅ Address management
✅ Push notifications
✅ Theme customization (light/dark mode)

### Provider App Features
✅ Job dashboard with status filtering
✅ Job acceptance/rejection
✅ Earnings tracking and details
✅ Earnings detail screen with transaction history
✅ Provider profile with FAB for editing
✅ Service management
✅ Push notifications for new jobs
✅ Real-time status updates
✅ Profile editing

### Admin Panel Features
✅ User management (customers & providers)
✅ Service catalog management
✅ Order monitoring and management
✅ Analytics dashboard
✅ Revenue tracking
✅ Provider approval workflow
✅ Dispute resolution
✅ Real-time statistics
✅ Role-based access control

---

## Security Guidelines

### Authentication
- Email/password authentication via Firebase Auth
- Role-based access control (customer, provider, admin)
- Secure token management

### Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - users can read/write own data
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Services - public read, provider write
    match /services/{serviceId} {
      allow read: if true;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'provider';
    }
    
    // Orders - involved parties only
    match /orders/{orderId} {
      allow read: if request.auth != null && 
                    (resource.data.customerId == request.auth.uid ||
                     resource.data.providerId == request.auth.uid);
      allow create: if request.auth != null;
      allow update: if request.auth != null &&
                      (resource.data.customerId == request.auth.uid ||
                       resource.data.providerId == request.auth.uid);
    }
  }
}
```

### Best Practices
- Never commit Firebase config files with sensitive keys
- Use environment variables for secrets
- Implement proper input validation
- Sanitize user inputs
- Use HTTPS for all API calls
- Implement rate limiting on Cloud Functions

---

## Payment Integration

### Current Status
Payment infrastructure is in place with Razorpay integration planned.

### Implementation Steps

1. **Setup Razorpay Account**
   - Create account at razorpay.com
   - Get API keys (Key ID and Key Secret)

2. **Configure Firebase Functions**
   ```javascript
   // firebase/functions/src/payments.ts
   const Razorpay = require('razorpay');
   
   const razorpay = new Razorpay({
     key_id: process.env.RAZORPAY_KEY_ID,
     key_secret: process.env.RAZORPAY_KEY_SECRET
   });
   ```

3. **Integrate in Flutter Apps**
   ```dart
   // Add to pubspec.yaml
   dependencies:
     razorpay_flutter: ^1.3.5
   ```

4. **Testing**
   - Use Razorpay test mode for development
   - Test cards available in Razorpay documentation

---

## Production Readiness

### Pre-Production Checklist

#### Infrastructure
- [ ] Firebase project configured for production
- [ ] Domain and hosting setup
- [ ] SSL certificates installed
- [ ] CDN configuration for assets
- [ ] Backup and recovery procedures established

#### Security
- [ ] Security rules audited and tested
- [x] API keys rotated and secured
- [ ] Rate limiting implemented
- [ ] DDoS protection enabled
- [ ] Security headers configured

#### Performance
- [ ] Database indexes optimized
- [x] Image optimization and compression
- [ ] Code splitting and lazy loading
- [ ] Caching strategies implemented
- [ ] CDN for static assets

#### Monitoring
- [x] Error tracking (Firebase Crashlytics)
- [x] Performance monitoring
- [x] Analytics implementation
- [x] Logging strategy
- [x] Alerting for critical issues

#### Compliance
- [x] Privacy policy published
- [x] Terms of service finalized
- [x] GDPR compliance (covered in privacy policy)
- [x] Data retention policies (covered in privacy policy)
- [x] User data export functionality

---

## Troubleshooting

### Common Issues

#### Firebase Emulator Won't Start
```bash
# Kill existing processes
netstat -ano | findstr "8085"
taskkill /PID <process_id> /F

# Clear saved state
rm -rf firebase/saved

# Restart emulator
firebase emulators:start
```

#### Flutter App Build Errors
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

#### Admin Panel Module Errors
```bash
cd apps/homigoadmin
rm -rf node_modules
rm package-lock.json
npm install
npm run dev
```

#### Port Conflicts
If you encounter port conflicts, update port configurations in:
- `firebase/firebase.json` (emulator ports)
- `apps/homigoadmin/next.config.ts` (Next.js port)

### Windows-Specific Issues

**PowerShell Execution Policy:**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**Path Issues:**
Use forward slashes (/) in scripts or `path.join()` for cross-platform compatibility.

**Line Endings:**
Configure git to handle line endings:
```bash
git config --global core.autocrlf true
```

---

## Implementation Roadmap

### Phase 1: Core Platform (Completed ✅)
- User authentication and profiles
- Service catalog
- Booking system
- Basic admin panel
- Firebase emulator setup

### Phase 2: Enhanced Features (Completed ✅)
- Real-time chat
- Push notifications
- Wallet integration
- Ratings and reviews
- Order tracking
- Earnings tracking for providers
- Enhanced dashboard analytics

### Phase 3: Production & Scaling (In Progress 🚧)
- Payment gateway integration (Complete ✅)
- Advanced analytics (Complete ✅)
- Performance optimization (Complete ✅)
- Security hardening (Complete ✅)
- Load testing
- Deployment automation (Complete ✅)

### Phase 4: Future Enhancements (Planned 📋)
- Multi-language support
- AI-powered recommendations
- Advanced search filters
- Loyalty programs
- Referral system
- In-app voice/video calls
- Service provider verification
- Insurance integration

---

## Unimplemented Features

The following features are planned but not yet implemented:

### Customer App
- [x] Service provider ratings breakdown (quality, punctuality, etc.) - **COMPLETED**
- [ ] Saved favorite providers
- [ ] Service history analytics
- [ ] Multi-service booking
- [ ] Price comparison tool
- [ ] Scheduled recurring bookings

### Provider App
- [ ] Earnings reports export (PDF/CSV)
- [ ] Service area management
- [ ] Calendar integration
- [ ] Custom service packages
- [ ] Automatic job matching
- [ ] Performance insights

### Admin Panel
- [ ] Advanced analytics dashboards
- [ ] Bulk operations
- [ ] Email campaign management
- [ ] Report generation
- [ ] API access management
- [ ] Audit logs

---

## UI Implementation Guide

### Design System

**Colors:**
- Primary: `#2C3E50` (Dark blue-gray)
- Secondary: `#3498DB` (Bright blue)
- Accent: `#E74C3C` (Red for important actions)
- Success: `#27AE60`
- Warning: `#F39C12`
- Error: `#E74C3C`

**Typography:**
- Headers: Poppins (Bold)
- Body: Roboto (Regular)
- Code: Fira Code

**Spacing:**
- Base unit: 8px
- Small: 8px
- Medium: 16px
- Large: 24px
- XLarge: 32px

### Component Library

#### Buttons
```dart
// Primary Button
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  ),
  onPressed: () {},
  child: Text('Primary Action'),
)
```

#### Cards
```dart
// Service Card
Card(
  elevation: 2,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Content
      ],
    ),
  ),
)
```

---

## Testing

### Unit Tests
```bash
# Flutter apps
flutter test

# Admin panel
cd apps/homigoadmin
npm test
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

### Manual Testing Checklist
- [ ] User registration and login
- [ ] Service booking flow
- [ ] Payment processing
- [ ] Push notifications
- [ ] Chat functionality
- [ ] Profile updates
- [ ] Order status updates
- [ ] Admin operations

---

## Contributing

1. Create a feature branch
2. Make your changes
3. Test thoroughly
4. Submit a pull request
5. Code review and approval
6. Merge to main

### Code Style

**Dart (Flutter):**
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Use `flutter format` before committing

**TypeScript (Admin):**
- Follow [Google TypeScript Style Guide](https://google.github.io/styleguide/tsguide.html)
- Use `npm run lint` before committing

---

## Support & Resources

- **Repository**: [GitHub](https://github.com/Alphanomical007/Homigo)
- **Issues**: [GitHub Issues](https://github.com/Alphanomical007/Homigo/issues)
- **Documentation**: This file + `QUICK_START.md` + `COMMON_MISTAKES_AND_FIXES.md`

---

## Deployment Guide

### Deployment Scripts (Windows)

We have provided automated batch scripts in the `scripts/` directory to simplify deployment:

1.  **Deploy Backend Services**:
    ```cmd
    scripts\deploy_backend.bat
    ```
    *   Deploys Firestore Rules & Indexes
    *   Builds and deploys Cloud Functions
    *   Deploys Hosting configuration

2.  **Build Customer App (Android)**:
    ```cmd
    scripts\build_android_customer.bat
    ```
    *   Cleans project, installs dependencies, and builds release AppBundle.

3.  **Build Provider App (Android)**:
    ```cmd
    scripts\build_android_provider.bat
    ```
    *   Cleans project, installs dependencies, and builds release AppBundle.

---

## License

Copyright © 2025 Homigo. All rights reserved.

---

**Note**: This documentation consolidates information from multiple markdown files. For quick setup instructions, see `QUICK_START.md`. For common problems, see `COMMON_MISTAKES_AND_FIXES.md`.
