# Homigo Admin Dashboard

A secure, responsive admin dashboard for the Homigo platform built with Next.js, Material-UI, and Firebase Authentication.

## 🎯 Features

### 🔐 **Authentication Flow**
- **Secure Login Page** (`/login`) with email/password authentication
- **Firebase Authentication** integration for secure user management
- **Protected Routes** - All dashboard pages require authentication
- **Automatic Redirects** - Unauthenticated users are redirected to login

### 🎨 **Dashboard Layout**
- **Responsive Design** - Works on desktop and mobile devices
- **Persistent Sidebar Navigation** (desktop) with collapsible mobile drawer
- **Top AppBar** with user info and logout functionality
- **Clean Material-UI Design** with modern gradient themes

### 🏠 **Main Dashboard**
- **KPI Cards** displaying key system metrics:
  - Total Users
  - Active Providers  
  - Pending Bookings
  - Completed Jobs
- **Real-time Data** from Firestore collections
- **Beautiful Animations** and hover effects
- **Responsive Grid Layout** that adapts to screen size

### 🧭 **Navigation**
- **Dashboard** - Main overview with KPIs
- **Bookings** - Booking management interface
- **Users** - Customer management 
- **Providers** - Service provider management

## 🚀 Getting Started

### Prerequisites
- Node.js (v18 or higher)
- npm or yarn
- Firebase project with Authentication and Firestore enabled

### Installation

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Set up environment variables:**
   ```bash
   cp .env.local.example .env.local
   ```
   
   Then edit `.env.local` with your Firebase configuration:
   ```env
   NEXT_PUBLIC_FIREBASE_API_KEY=your_api_key_here
   NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your_auth_domain_here
   NEXT_PUBLIC_FIREBASE_PROJECT_ID=your_project_id_here
   NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your_storage_bucket_here
   NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your_messaging_sender_id_here
   NEXT_PUBLIC_FIREBASE_APP_ID=your_app_id_here
   ```

3. **Start the development server:**
   ```bash
   npm run dev
   ```

4. **Open your browser:**
   Navigate to [http://localhost:3000](http://localhost:3000)

## 🔥 Firebase Setup

### Authentication
1. Enable Email/Password authentication in your Firebase console
2. Add your domain to authorized domains
3. Create an admin user account

### Firestore Collections
The dashboard expects these Firestore collections for KPI data:
- `users` - Customer accounts
- `providers` - Service providers with `status` field ('active', 'inactive')
- `bookings` - Service bookings with `status` field ('pending', 'confirmed', 'completed', 'cancelled')

## 🎉 Ready to Use!

The Homigo Admin Dashboard is now ready for development and testing! 

- **Login Page:** Professional authentication interface
- **Dashboard:** Beautiful KPI cards with real-time data  
- **Navigation:** Responsive sidebar with all admin sections
- **Security:** Complete Firebase Authentication integration
- **Responsive:** Works perfectly on all device sizes

Start by setting up your Firebase configuration and creating your first admin user account!
