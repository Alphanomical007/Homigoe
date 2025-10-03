# Homigo Cloud Functions

Serverless functions backing the customer booking flow. They create Stripe payment intents for newly created jobs and process webhook callbacks to update Firestore job statuses.

## Prerequisites

1. Install dependencies:

```bash
cd cloud_functions
npm install
```

1. Configure Stripe credentials in Firebase:

```bash
firebase functions:config:set \
  stripe.secret="sk_test_..." \
  stripe.webhook="whsec_..."
```

1. (Optional) Run locally with the Emulator Suite:

```bash
npm run build
firebase emulators:start --only functions
```

## Deployment

```bash
npm run build
firebase deploy --only functions
```

## Environment variables

- `stripe.secret` – Stripe **secret** API key (test mode).
- `stripe.webhook` – Webhook signing secret for the Cloud Function endpoint.

Make sure to add the HTTPS webhook URL from your Firebase project into the Stripe Dashboard using the same signing secret.
