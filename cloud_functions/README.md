# Cloud Functions for Homigo

This directory contains the Firebase Cloud Functions for the Homigo platform.

## Key Functions

- **`createPaymentIntentForJob`**: Handles Stripe payment intent creation.
- **`stripeWebhook`**: Listens for Stripe webhook events (payment success/failure).
- **`onJobAssigned`**: Notifies providers when a job is assigned to them.
- **`onJobCompleted`**: Notifies customers when a job is marked as completed.
- **`onAdminNotificationCreate`**: Handles fan-out of admin broadcast notifications to users.
- **`onBookingCreated`**: Stub handler for booking creation logging.
- **`onBookingUpdated`**: Updates earnings records when a booking is completed.

## Deployment

To deploy these functions:

```bash
firebase deploy --only functions
```

## Configuration

Ensure the following environment variables are set:

- `stripe.secret`: Your Stripe Secret Key.
- `stripe.webhook`: Your Stripe Webhook Secret.

Set them using:

```bash
firebase functions:config:set stripe.secret="sk_test_..." stripe.webhook="whsec_..."
```
