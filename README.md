# 🏠 Homigoe — Your Local Service Marketplace

<div align="center">

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Next JS](https://img.shields.io/badge/Next-black?style=for-the-badge&logo=next.js&logoColor=white)](https://nextjs.org/)
[![TypeScript](https://img.shields.io/badge/typescript-%23007ACC.svg?style=for-the-badge&logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
[![Firebase](https://img.shields.io/badge/firebase-%23039BE5.svg?style=for-the-badge&logo=firebase)](https://firebase.google.com/)
[![Riverpod](https://img.shields.io/badge/Riverpod-%232D2D2D.svg?style=for-the-badge&logo=riverpod&logoColor=white)](https://riverpod.dev)
[![MUI](https://img.shields.io/badge/MUI-%230081CB.svg?style=for-the-badge&logo=mui&logoColor=white)](https://mui.com/)

**An on-demand, hyper‑local service platform connecting users with reliable local service providers.**

[Features](#features) • [Tech Stack](#tech-stack) • [Getting Started](#getting-started) • [Architecture](#architecture) • [Troubleshooting](#troubleshooting) • [Documentation](#documentation)

</div>

---

## 🚀 Features

### 📱 Customer App (Flutter)
- **Service Discovery**: Browse and search for services like cleaning, plumbing, repairs, etc.
- **Booking Management**: Easy scheduling, real-time status updates, and booking history.
- **Secure Payments**: Integrated with Razorpay for seamless transactions.
- **Live Chat**: Communicate directly with providers.
- **Wallet System**: Manage funds and view transaction history.
- **Reviews & Ratings**: Rate providers and read feedback from others.

### 🛠️ Provider App (Flutter)
- **Dashboard**: Track daily earnings, active jobs, and performance metrics.
- **Job Management**: Accept or reject job requests in real-time.
- **Earnings Tracker**: Detailed breakdown of income and payouts.
- **Profile Management**: Update skills, availability, and service areas.
- **Navigation**: Integrated maps for easy navigation to customer locations.

### 💻 Admin Panel (Next.js)
- **User & Provider Management**: Verify providers, manage users, and handle suspensions.
- **Service Catalog**: Add, edit, or remove service categories and pricing.
- **Analytics**: Visual charts for revenue, bookings, and user growth (Recharts).
- **Map View**: Geospatial view of active providers and bookings (Leaflet).
- **Role-Based Access**: Secure admin authentication.

---

## 🛠 Tech Stack

### Mobile (Active Development)
- **Framework**: Flutter 3.5+
- **Language**: Dart
- **State Management**: Riverpod (with Code Generation + Hooks)
- **Navigation**: GoRouter
- **Authentication**: Firebase Auth (Google Sign-In)
- **Maps**: Flutter Map & Leaflet
- **Payments**: Razorpay

### Web / Admin
- **Framework**: Next.js 16 (App Router)
- **Language**: TypeScript
- **UI Library**: Material UI (MUI) v6
- **Charts**: Recharts
- **Maps**: React Leaflet

### Backend & Infrastructure
- **Platform**: Firebase
- **Database**: Cloud Firestore (NoSQL)
- **Storage**: Cloud Storage (Images/Media)
- **Functions**: Cloud Functions (Node.js)
- **Analytics**: Firebase Analytics & Crashlytics

---

## 📂 Project Structure

This project is a monorepo containing all applications and scripts.

```text
Homigoe/
├── apps/
│   ├── customer_app/      # Flutter Customer Application
│   ├── provider_app/      # Flutter Provider Application
│   └── homigoeadmin/      # Next.js Admin Dashboard
├── firebase/              # Firebase configuration, rules, and seed scripts
├── scripts/               # Utility scripts (Python/Dart/PowerShell)
├── docs/                  # Additional documentation
└── ...
```

---

## 🏁 Getting Started

### Prerequisites

Ensure you have the following installed:
- **Node.js** (v18+)
- **Flutter SDK** (v3.x)
- **Git**
- **Android Studio / VS Code** (with Flutter extensions)

### 1. Clone the Repository

```powershell
git clone https://github.com/Alphanomical007/Homigo.git
cd Homigo
```

### 2. Setup & Installation

#### Mobile Apps (Flutter)

```powershell
# For Customer App
cd apps/customer_app
flutter pub get

# For Provider App
cd ../provider_app
flutter pub get
```

#### Admin Panel (Next.js)

```powershell
cd apps/homigoeadmin
npm install
```

### 3. Running the Applications

**Launch Admin Panel:**
You can use the helper script (Windows):
```powershell
./start-admin.ps1
```
Or manually:
```powershell
cd apps/homigoeadmin
npm run dev
```

**Launch Mobile Apps:**
Open an emulator or connect a device, then run:

```powershell
# Customer App
cd apps/customer_app
flutter run

# Provider App
cd apps/provider_app
flutter run
```

### 4. Data Seeding (Optional)

To populate the local emulator with test data:

```powershell
./reset-and-seed.ps1
```
This script will:
- Clear existing emulator data.
- Import seed data for users, providers, and bookings.
- Configure storage buckets.

---

## 🔧 Troubleshooting

<details>
<summary><strong>Windows: PowerShell Scripts Disabled</strong></summary>

If you see an error about script execution, run PowerShell as Administrator and enable scripts:
```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy Bypass
```
</details>

<details>
<summary><strong>Next.js Port Conflicts</strong></summary>

If port `3000` is busy, the Admin app will automatically try `3002`. Check the console output for the correct URL.
</details>

<details>
<summary><strong>Flutter Emulator Connection Issues</strong></summary>

If the app loses connection to the emulator, simply stop the process (`Ctrl+C`) and run `flutter run` again. Ensure your emulator is listed in `flutter devices`.
</details>

<details>
<summary><strong>Firebase Emulator Issues</strong></summary>

Ensure the Firebase emulators are running if you are developing locally with emulated backend services.
</details>

---

## 📚 Documentation

- **Build Summary**: [BUILD_SUMMARY.txt](BUILD_SUMMARY.txt)
- **Technical Changes**: [project_summary/TECHNICAL_CHANGES.md](project_summary/TECHNICAL_CHANGES.md)
- **Integration Guide**: [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md)

---

## 🤝 Contributing

1. **Fork** the repository.
2. Create a **Feature Branch** (`git checkout -b feature/AmazingFeature`).
3. **Commit** your changes (`git commit -m 'Add some AmazingFeature'`).
4. **Push** to the branch (`git push origin feature/AmazingFeature`).
5. Open a **Pull Request**.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---

<div align="center">
Made with ❤️ for the local service community.
</div>




