# Firebase Project for Homigo

This directory contains all Firebase-related configurations and cloud functions for the Homigo platform.

## 📁 Structure

```
firebase/
├── functions/              # Cloud Functions
│   ├── src/
│   │   ├── stripe/        # Payment processing
│   │   ├── notifications/ # Push notifications & alerts
│   │   ├── documents/     # Invoice & document generation
│   │   ├── analytics/     # Statistics & analytics
│   │   └── index.ts       # Main entry point
│   ├── package.json
│   └── tsconfig.json
├── firestore/             # Firestore configuration
│   ├── firestore.rules    # Security rules
│   └── firestore.indexes.json # Database indexes
├── storage/               # Firebase Storage configuration
│   └── storage.rules      # Storage security rules
├── auth/                  # Authentication configuration
├── firebase.json          # Firebase project config
└── .firebaserc           # Project aliases

```

## 🚀 Quick Start

### 1. Install Dependencies

```bash
cd firebase/functions
npm install
```

### 2. Configure Environment

Create a `.env` file in the `functions` directory:

```env
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...
```

Or use Firebase functions config:

```bash
firebase functions:config:set stripe.secret="sk_test_..." stripe.webhook="whsec_..."
```

### 3. Start Emulators (Development)

```bash
cd firebase
firebase emulators:start
```

This will start:
- **Auth Emulator**: http://localhost:9099
- **Firestore Emulator**: http://localhost:8080
- **Functions Emulator**: http://localhost:5001
- **Storage Emulator**: http://localhost:9199
- **Hosting Emulator**: http://localhost:5000
- **Emulator UI**: http://localhost:4000

### 4. Build Admin Panel

```bash
cd ../apps/homigoadmin
npm run build
# Export for static hosting if needed
npm run export
```

### 5. Deploy to Production

```bash
cd firebase

# Deploy everything
firebase deploy

# Or deploy specific services
firebase deploy --only functions
firebase deploy --only firestore:rules
firebase deploy --only storage
firebase deploy --only hosting
```

## 📊 Firestore Collections

### Core Collections

- **users/** - Customer accounts and profiles
- **providers/** - Service provider accounts
- **services/** - Available services catalog
- **bookings/** - Service bookings/orders
- **payments/** - Payment records and transactions
- **notifications/** - User notifications
- **analytics/** - Platform analytics and stats

### Collection Details

#### Users Collection
```typescript
{
  uid: string;
  name: string;
  email: string;
  phone: string;
  avatar?: string;
  address?: Address;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

#### Providers Collection
```typescript
{
  uid: string;
  name: string;
  email: string;
  phone: string;
  services: string[];
  rating: number;
  completedJobs: number;
  status: 'active' | 'inactive' | 'suspended';
  stats: {
    completedJobs: number;
    totalRevenue: number;
    avgRating: number;
  };
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

#### Bookings Collection
```typescript
{
  id: string;
  customerId: string;
  providerId: string;
  serviceId: string;
  status: 'pending' | 'confirmed' | 'in_progress' | 'completed' | 'canceled';
  scheduledDate: Timestamp;
  totalPrice: number;
  currency: string;
  paymentStatus: 'pending' | 'paid' | 'failed';
  paymentIntentId?: string;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

## 🔒 Security Rules

### Firestore Rules
- Users can read their own data
- Providers can update their profiles
- Admins have full access
- Bookings visible to customer, provider, or admin
- Public read for services

### Storage Rules
- User avatars: 5MB limit
- Provider photos: 10MB limit
- Service images: 5MB limit
- Documents: 20MB limit (authenticated users only)
- App assets: Admin only write, public read

## ⚡ Cloud Functions

### Payment Functions
- `createPaymentIntent` - Creates Stripe payment intent
- `stripeWebhook` - Handles Stripe webhook events

### Notification Functions
- `sendBookingNotification` - Sends booking status notifications

### Document Functions
- `generateInvoice` - Generates invoice for completed bookings

### Analytics Functions
- `updateProviderStats` - Updates provider statistics

## 💰 Cost Optimization

### Free Tier Limits
- **Firestore**: 50K reads, 20K writes per day
- **Storage**: 5GB storage, 1GB downloads per day
- **Functions**: 2M invocations, 400K GB-seconds per month
- **Hosting**: 10GB storage, 360MB per day

### Cost-Saving Tips
1. **Use Firestore Indexes** - Optimize queries
2. **Cache Data** - Reduce reads with client-side caching
3. **Batch Operations** - Group writes together
4. **Optimize Images** - Compress before upload
5. **Use CDN** - Serve static assets via Firebase Hosting
6. **Monitor Usage** - Set budget alerts in Firebase Console

### Estimated Costs (1000 active users)
- Firestore: $0 (within free tier)
- Storage: $0 (within free tier)
- Functions: $0 (within free tier)
- **Total: $0/month**

### Scaling to 10K users
- Firestore: ~$10-20/month
- Storage: ~$5-10/month
- Functions: ~$10-20/month
- **Total: ~$25-50/month**

## 🧪 Testing

### Test with Emulators
```bash
cd firebase
firebase emulators:start

# In another terminal
cd ../apps/homigoadmin
npm run dev
```

### Configure Admin Panel for Emulators

Update `apps/homigoadmin/.env.local`:
```env
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true
NEXT_PUBLIC_FIREBASE_AUTH_EMULATOR_HOST=localhost:9099
NEXT_PUBLIC_FIRESTORE_EMULATOR_HOST=localhost:8080
NEXT_PUBLIC_FUNCTIONS_EMULATOR_HOST=localhost:5001
NEXT_PUBLIC_STORAGE_EMULATOR_HOST=localhost:9199
```

## 📝 Development Workflow

1. **Make Changes** - Edit functions or rules
2. **Test Locally** - Use emulators
3. **Build Functions** - `npm run build` in functions/
4. **Deploy** - `firebase deploy`
5. **Monitor** - Check Firebase Console logs

## 🔍 Debugging

### View Function Logs
```bash
firebase functions:log
```

### View Specific Function
```bash
firebase functions:log --only createPaymentIntent
```

### Check Emulator Logs
- Open Emulator UI: http://localhost:4000
- Check Logs tab for each service

## 📚 Additional Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [Firestore Data Modeling](https://firebase.google.com/docs/firestore/data-model)
- [Cloud Functions Guide](https://firebase.google.com/docs/functions)
- [Security Rules Reference](https://firebase.google.com/docs/rules)
- [Stripe Integration](https://stripe.com/docs/payments/accept-a-payment)

## 🆘 Support

For issues or questions:
1. Check Firebase Console for errors
2. Review function logs
3. Test with emulators first
4. Check security rules if access denied

---

**Note**: Always test changes in emulators before deploying to production!
