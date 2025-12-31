# Cloud Functions for Homigo

This directory contains the Firebase Cloud Functions for the Homigo platform.

## Key Functions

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

No payment gateway configuration is required.
