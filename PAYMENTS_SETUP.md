# Payments & Booking Backend Setup

The customer booking flow now persists jobs to Firestore and processes Stripe test payments. Use this guide to configure both the Flutter app and Firebase back-end.

## 1. Stripe & Firebase configuration

1. Enable billing on your Firebase project and install the Firebase CLI.
2. Navigate to the `cloud_functions` folder and install dependencies:

   ```bash
   cd cloud_functions
   npm install
   ```

3. Set the Stripe secrets on your Firebase project (**test mode keys only**):

   ```bash
   firebase functions:config:set \
     stripe.secret="sk_test_..." \
     stripe.webhook="whsec_..."
   ```

4. Deploy the functions:

   ```bash
   npm run build
   firebase deploy --only functions
   ```

5. In the Stripe Dashboard, add a webhook endpoint pointing to the deployed HTTPS function URL (shown after deploy) and use the same signing secret set above.

## 2. Flutter customer app configuration

1. Provide your Firebase project configuration (e.g. generate `firebase_options.dart` via `flutterfire configure`) and remove the demo placeholders.
2. Run the app with Stripe publishable key and merchant name:

   ```bash
   flutter run \
     --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_... \
     --dart-define=STRIPE_MERCHANT_DISPLAY_NAME="Homigo Test Store"
   ```

3. Ensure the authenticated Firebase user has permission to read/write the `/jobs` collection.

## 3. Firestore rules (example)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /jobs/{jobId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.customerId;
    }
  }
}
```

Adjust the rules to match your security model.

## 4. Retry & reconciliation

- If a payment fails, the booking will remain with status `payment_failed`. Customers can re-open the booking sheet from **My Bookings** and try again.
- Successful payments transition to `payment_processing` immediately and to `confirmed` once the webhook fires.
- Monitor Stripe logs and Firebase function logs for troubleshooting.
