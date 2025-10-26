# 🏠 Homigo — Service Marketplace Platform# 🏠 Homigo — Service Marketplace Platform



[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)

[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)

[![Next.js](https://img.shields.io/badge/Next.js-000000?style=for-the-badge&logo=next.js&logoColor=white)](https://nextjs.org)[![Next.js](https://img.shields.io/badge/Next.js-000000?style=for-the-badge&logo=next.js&logoColor=white)](https://nextjs.org)

[![TypeScript](https://img.shields.io/badge/TypeScript-007ACC?style=for-the-badge&logo=typescript&logoColor=white)](https://typescriptlang.org)[![TypeScript](https://img.shields.io/badge/TypeScript-007ACC?style=for-the-badge&logo=typescript&logoColor=white)](https://typescriptlang.org)



A full-stack service marketplace connecting users with reliable local service providers.A full-stack service marketplace connecting users with reliable local service providers.



**📚 [Quick Start](#quick-start) • 📋 [API Reference](#api-reference) • 🔐 [Security](#security) • 📞 [Support](#support)****📚 [Quick Start](#quick-start) • 📋 [API Reference](#api-reference) • 🔐 [Security](#security-rules) • 📞 [Support](#documentation)**



---

## 📁 Project Structure

## 📁 Project Structure

```

```Homigo/

Homigo/├── apps/

├── apps/│   ├── customer_app/          # Flutter customer app

│   ├── customer_app/          # Flutter customer app│   ├── provider_app/          # Flutter provider app  

│   ├── provider_app/          # Flutter provider app  │   └── homigoadmin/           # Next.js admin panel

│   └── homigoadmin/           # Next.js admin panel├── firebase/                  # Firebase backend & emulator

├── firebase/                  # Firebase backend & emulator├── cloud_functions/           # Cloud Functions code

├── cloud_functions/           # Cloud Functions code├── scripts/                   # Utility scripts

└── scripts/                   # Utility scripts└── [Documentation]

``````



---## 🚀 Quick Start



## 📊 Technology Stack1. **Get Started**: See **QUICK_START.md** for complete setup instructions

2. **View APIs**: See **API_REFERENCE.md** for all endpoints and Firebase functions

| Layer | Tech | Version |3. **Security**: See **SECURITY.md** for authentication and security rules

|-------|------|---------|

| Admin Panel | Next.js | 15.5.4 |## 📊 Technology Stack

| Mobile Apps | Flutter | Latest |

| Backend | Firebase + Node.js | Latest || Layer | Tech | Version |

| Database | Firestore | Emulator ||-------|------|---------|

| Auth | Firebase Auth | Emulator || Admin Panel | Next.js | 15.5.4 |

| Storage | Firebase Storage | Emulator || Mobile Apps | Flutter | Latest |

| Backend | Firebase + Node.js | Latest |

---| Database | Firestore | Emulator |

| Auth | Firebase Auth | Emulator |

## ✨ Key Features| Storage | Firebase Storage | Emulator |



### 🎯 Admin Panel (Next.js)## ✨ Key Features

- User management (approve/reject/suspend)

- Provider verification and management### Admin Panel (Next.js)

- Service catalog management- ✅ User management (approve/reject/suspend)

- Order tracking- ✅ Provider management and verification

- Dispute resolution- ✅ Service management

- Real-time Firestore data sync- ✅ Order tracking and management

- ✅ Dispute resolution

### 👥 Customer App (Flutter)- ✅ Real-time data sync

- Browse and filter services

- Book service providers### Customer App (Flutter)

- Track orders in real-time- ✅ Browse services

- Rate and review providers- ✅ Book service providers

- In-app notifications- ✅ Track orders

- ✅ Rate providers

### 🏢 Provider App (Flutter)- ✅ In-app chat

- Service listing management

- Accept/reject orders### Provider App (Flutter)

- Customer communication- ✅ Service listing

- Earnings tracking- ✅ Order acceptance

- Portfolio showcase- ✅ Customer communication

- ✅ Earnings tracking

---- ✅ Portfolio management



## 🔄 System Architecture## 🔄 System Architecture



``````

┌─────────────────────────────────────────────────────┐┌─────────────────────────────────────────────────────┐

│      Admin Panel (localhost:3000)                    ││              Admin Panel (Next.js 3000)              │

│      Customer App (Flutter Mobile)                   ││         Customer App (Flutter)                       │

│      Provider App (Flutter Mobile)                   ││         Provider App (Flutter)                       │

└────────────────┬────────────────────────────────────┘└────────────────┬────────────────────────────────────┘

                 │ (REST APIs)                 │ (HTTPS/REST APIs)

┌────────────────▼────────────────────────────────────┐┌────────────────▼────────────────────────────────────┐

│  Next.js API Routes (Firebase Admin SDK)             ││      Firebase Admin SDK (Backend API Routes)         │

├─────────────────────────────────────────────────────┤└────────────────┬────────────────────────────────────┘

│ /api/users                    (User management)      │                 │

│ /api/providers                (Provider management)   │┌────────────────▼────────────────────────────────────┐

│ /api/services                 (Service management)    ││           Firebase Emulator Suite                    │

│ /api/orders                   (Order management)      │├─────────────────────────────────────────────────────┤

│ /api/disputes                 (Dispute resolution)    ││ ✅ Auth (localhost:9099)                            │

└────────────────┬────────────────────────────────────┘│ ✅ Firestore (localhost:8080)                       │

                 ││ ✅ Storage (localhost:9199)                         │

┌────────────────▼────────────────────────────────────┐│ ✅ Functions (localhost:5001)                       │

│         Firebase Emulator Suite                      ││ ✅ Pub/Sub (localhost:8085)                         │

├─────────────────────────────────────────────────────┤└─────────────────────────────────────────────────────┘

│ ✅ Auth (localhost:9099)                            │```

│ ✅ Firestore (localhost:8080)                       │

│ ✅ Storage (localhost:9199)                         │## 📚 Documentation

│ ✅ Functions (localhost:5001)                       │

│ ✅ Pub/Sub (localhost:8085)                         │- **QUICK_START.md** - Setup, running services, and basic operations

└─────────────────────────────────────────────────────┘- **API_REFERENCE.md** - Complete API endpoints and Firebase functions

```- **SECURITY.md** - Security rules, authentication, and best practices

- **firebase/README.md** - Firebase-specific configuration

---- **firebase/SYSTEM_SUMMARY.md** - Detailed system architecture

- **firebase/OPERATIONS_GUIDE.md** - Firebase operations guide

## 🚀 Quick Start

## 🎯 Services Running on Emulator

### Prerequisites

- Windows + PowerShell### Customer

- Node.js 22+

- Flutter 3.x (for mobile apps)- Service discovery and booking

- Git- Chat, wallet, ratings & reviews

- Theming and modern UI

### Start in 5 Minutes

### Provider

1. **See Setup Guide**: Open **QUICK_START.md** for complete instructions

2. **Run Admin Panel**: `cd apps/homigoadmin && npm run dev`- Job management dashboard

3. **Start Firebase**: `cd firebase && npm run emulator:start`- Earnings tracking, job alerts

4. **Access Panel**: http://localhost:3000- On‑the‑go mobile UX



**Default Admin Credentials:**### Admin

- Email: `mallyajit@homigoe.com`

- Password: `admin123`- Analytics and user/provider management

- Service catalog and configuration

---- Next.js App Router, TypeScript



## 📋 API Reference## Architecture



### Admin API Endpoints```mermaid

graph TD

| Method | Endpoint | Description |    A[Users] --> B[Flutter Apps]

|--------|----------|-------------|    B --> C[Firebase Backend]

| GET | `/api/users` | List all users |    C --> D[Next.js Admin]

| GET | `/api/users/[id]` | Get user details |    C --> E[Firestore]

| PATCH | `/api/users/[id]` | Update user |    C --> F[Auth]

| DELETE | `/api/users/[id]` | Delete user |    C --> G[Functions]

| GET | `/api/providers` | List all providers |    C --> H[Storage]

| GET | `/api/providers/[id]` | Get provider details |```

| PATCH | `/api/providers/[id]` | Update provider (approve/reject/suspend) |

| DELETE | `/api/providers/[id]` | Delete provider || Layer | Tech | Purpose |

| GET | `/api/services` | List services ||---|---|---|

| GET | `/api/orders` | List orders || Mobile | Flutter + Dart | Customer & Provider apps |

| GET | `/api/disputes` | List disputes || Admin | Next.js + TypeScript | Admin dashboard |

| PATCH | `/api/disputes/[id]/refund` | Process refund || Backend | Firebase | Serverless infra |

| Data | Firestore | Real‑time NoSQL |

**For complete API documentation, data models, and request/response examples**, see: **API_REFERENCE.md**| Auth | Firebase Auth | Authentication |

| Files | Cloud Storage | Media & files |

---

## Apps & How to run

## 🔐 Security

Prereqs

### Authentication

- Firebase Auth Emulator (localhost:9099)- Windows + PowerShell

- Custom admin claims for authorization- Flutter 3.x, Android SDK/emulator

- JWT token verification on API routes- Node.js 18+

- Session persistence with browserLocalPersistence- Git



### Firestore Security RulesCustomer (Flutter)

- Authenticated users access their own documents

- Admin users (custom claim: `admin: true`) have full access```powershell

- Public collections have read-only accesscd apps\customer_app

flutter pub get

### Storage Security Rulesflutter run -d emulator-5554 -t lib\main.dart --debug

- Authenticated users upload to their own folders```

- Admin users can access all buckets

- Public folders allow read-only accessProvider (Flutter)



**For complete security configuration**, see: **SECURITY.md**```powershell

cd apps\provider_app

---flutter pub get

flutter run -d emulator-5554 -t lib\main.dart --debug

## 📚 Documentation```



| File | Purpose |Admin (Next.js)

|------|---------|

| **QUICK_START.md** | Setup, running services, operations |```powershell

| **API_REFERENCE.md** | Complete API endpoints and functions |# Option A: helper script

| **SECURITY.md** | Security rules and best practices |./start-admin.ps1

| **firebase/README.md** | Firebase configuration |

| **firebase/SYSTEM_SUMMARY.md** | Detailed system architecture |# Option B: manual

| **firebase/OPERATIONS_GUIDE.md** | Firebase operations |cd apps\homigoadmin

npm install

---npm run dev

```

## 🛠️ Running the Apps

Notes

### Admin Panel (Next.js)

- Admin dev server prefers port 3000. If it’s taken, it will run on 3002.

```powershell- If Flutter loses connection to the emulator, rerun the last flutter command.

cd apps/homigoadmin

npm install## Setup

npm run dev

```Clone & initialize



Access at: http://localhost:3000```powershell

git clone https://github.com/Alphanomical007/Homigo.git

### Customer App (Flutter)cd Homigo

```

```powershell

cd apps/customer_appFirebase configuration

flutter pub get

flutter run -d emulator-5554- The Customer app has a demo/offline mode for placeholder Firebase options. When placeholder config is detected or init fails, it disables Firestore network to avoid noisy permission errors and allow UI exploration offline.

```- To connect to your real Firebase project, provide valid Firebase options (Android/iOS/web) and remove the demo/placeholder config from `apps/customer_app/lib/main.dart`.



### Provider App (Flutter)Admin build



```powershell```powershell

cd apps/provider_appcd apps\homigoadmin

flutter pub getnpm run build

flutter run -d emulator-5554```

```

## Testing

---

Run Flutter tests

## 🔧 Firebase Emulator

```powershell

### Start Emulatorcd apps\customer_app

flutter test

```powershell

cd firebasecd ..\provider_app

npm run emulator:startflutter test

``````



### Setup DataNotes



```powershell- Tests are isolated UI structure checks (no Firebase deps) to avoid flakes.

# In firebase folder

node import-seed-data.js## Scripts

node create-admin-users.js

node upload-storage-samples.jsImport services seed data (example)

```

```powershell

### Access Emulator UIcd scripts

dart run import_services.dart

Open: http://localhost:4000```



Browse:Input file: `scripts/Services.csv`.

- Authentication

- Firestore## Troubleshooting (Windows)

- Cloud Storage

- Cloud Functions- OneDrive file locks: If edits/deletes seem stuck, close open tabs and refresh the Explorer. OneDrive may delay file ops briefly.

- PowerShell script execution: If `start-admin.ps1` is blocked, run PowerShell as Administrator and temporarily allow scripts:

---

```powershell

## 🆘 Support & TroubleshootingSet-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy Bypass

```

### Common Issues

- Next.js port busy: If port 3000 is in use, the admin dev server will prompt and switch to 3002 automatically.

**"Admin privileges required"**- Emulator disconnects: Re-run `flutter run ...`; ensure an emulator device is listed by `flutter devices`.

```powershell

cd firebase## Documentation

node set-admin-claims.js

# Then refresh browser- **Admin Panel Guide:** `ADMIN_PANEL_GUIDE.md` - Complete setup, deployment, and troubleshooting

```- **Quick Start:** `QUICK_START.txt` - Quick reference for admin panel commands

- Canonical technical notes: `project_summary/TECHNICAL_CHANGES.md`

**"Port 3000 already in use"**- Security: `SECURITY.md`

```powershell- License: `LICENSE`

netstat -ano | findstr "3000"

taskkill /PID {PID} /F---

```

## 🚀 Admin Panel - Quick Start

**"Connection refused"**

- Ensure Firebase Emulator is runningThe admin panel is **production ready** and can be accessed through Firebase emulators.

- Check emulator logs

- Restart: `npm run emulator:start`### Start Admin Panel



For detailed troubleshooting, see: **QUICK_START.md****Automated (Recommended):**

```powershell

---.\start-admin.ps1

```

## 📜 License

**Manual:**

This project is licensed under the MIT License - see the LICENSE file for details.```powershell

# Terminal 1: Next.js

---cd apps\homigoadmin

npm install

## 🎯 Current Statusnpm run build

npm run start

| Component | Status | Notes |

|-----------|--------|-------|# Terminal 2: Firebase Emulators

| Admin Panel | ✅ Ready | Running on localhost:3000 |cd firebase

| Customer App | ✅ Ready | Flutter app |firebase emulators:start

| Provider App | ✅ Ready | Flutter app |```

| Firebase Emulator | ✅ Ready | All services running |

| API Routes | ✅ Working | 9 endpoints operational |**Access Points:**

| Database | ✅ Loaded | Seed data imported |- **Admin Panel (Emulator):** http://127.0.0.1:5000

| Authentication | ✅ Configured | Admin users created |- **Direct Next.js:** http://localhost:3000

| Storage | ✅ Ready | Sample files uploaded |- **Emulator UI:** http://localhost:4000



---### Admin Panel Features

- ✅ User & Provider Management

**Last Updated**: October 26, 2025  - ✅ Service Category Configuration

**Version**: 1.0 (Production-Ready)  - ✅ Booking & Dispute Resolution

**Status**: ✅ Fully Operational- ✅ Analytics Dashboard

- ✅ Real-time Data Updates

For setup, see **QUICK_START.md** • For APIs, see **API_REFERENCE.md** • For security, see **SECURITY.md**- ✅ Demo Mode (no auth required)


### Troubleshooting Admin Panel

**Blank page through emulator?**
1. Use production mode: `npm run start` (NOT `npm run dev`)
2. Ensure `.env.local` has: `NEXT_PUBLIC_DEMO_MODE=true`
3. Rebuild: `cd apps\homigoadmin && npm run build`
4. Hard refresh: `Ctrl+Shift+R`

**See `ADMIN_PANEL_GUIDE.md` for complete documentation**

---

## 📦 Package Versions

- **Node.js:** v22+ (required for Firebase Functions)
- **Next.js:** 15.5.4
- **React:** 19.1.0
- **Firebase:** 12.3.0
- **Flutter:** 3.x
- **TypeScript:** 5.x

## Contributing

1. Fork → create a branch → commit → PR
2. Use clear commit messages and include repro steps for fixes
3. Keep UI tests isolated from backend services

## License

MIT — see [LICENSE](LICENSE).

Made with ❤️ for the local service community.


