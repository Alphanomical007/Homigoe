# Firebase Functions — Overview (Homigo)

This document summarizes the Cloud Functions used by Homigo and covers the Hosting -> Function proxy (adminProxy), Stripe, MCP server, and helper functions.

Key functions
- `adminProxy` (functions/src/adminProxy.ts)
  - Purpose: Proxy incoming Hosting requests to a local Next.js server (used by the emulator flow).
  - Important behavior:
    - Forwards most headers but strips hop-by-hop headers and compression headers (Content-Encoding, Content-Length) to avoid double-compression and `ERR_CONTENT_DECODING_FAILED` in browsers.
    - Uses an AbortController with a 30s timeout to avoid long-hanging proxy requests.

- `stripe/webhook.ts` and `stripe/paymentIntent.ts`
  - Purpose: Handle Stripe webhooks and create payment intents.
  - Webhook verifies signatures (uses functions.config().stripe) and updates Firestore payment & booking documents accordingly.
  - `createPaymentIntent` is a callable function that creates a PaymentIntent and stores a payment record in Firestore.

- `mcp-server.ts`
  - Purpose: A local MCP server that exposes Firestore and Auth tools to model-context protocol clients. It initializes Firebase Admin and handles tool calls like `firestore_query`, `firestore_write`, `auth_list_users`, etc.

- `documents/invoiceGenerator.ts`
  - Purpose: Generates and stores invoice data in Firestore (placeholder for future PDF generation/upload).

Admin SDK notes
- `functions/src/index.ts` initializes `admin.initializeApp()` when credentials are available. Several server routes rely on the Firebase Admin SDK (`firebaseAdminDb`, `firebaseAdminAuth`). If the admin SDK env vars are missing, endpoints return 503 and log a warning.

Emulator specifics
- Hosting emulator proxies to `adminProxy` which forwards to Next.js. Important emulator recommendations:
  - Start Next.js in production (`npm run build` + `npm run start`) for stable proxying.
  - Ensure the `adminProxy` strips compression headers — this avoids `ERR_CONTENT_DECODING_FAILED` in browsers when content is double-compressed.

Troubleshooting
- ERR_CONTENT_DECODING_FAILED: usually caused by proxy forwarding compressed responses and also applying compression. Fix: ensure proxy removes `Content-Encoding` and `Content-Length` from upstream response headers before sending them to the client.
- Blank page when proxied (but works directly on :3000): check Next.js logs, verify functions are running, and run Next.js in production mode if the proxy is timing out due to dev compilation.
# Firebase Functions — Overview

This document explains the Cloud Functions in `firebase/functions/src/` and how they are used with the local emulator.

## Key functions

- `adminProxy` (`src/adminProxy.ts`) — A HTTP function used by Hosting rewrites to proxy incoming requests to the local Next.js server (used during emulator testing). Important behavior:
  - Detects emulator environment and proxies to `http://127.0.0.1:3000` (or `ADMIN_DEV_HOST`).
  - Forwards headers but strips hop-by-hop and compression headers (`Content-Encoding`, `Content-Length`) to avoid double-compression issues.
  - Uses AbortController with a 30s timeout to prevent long waits.

- `stripeWebhook` (`src/stripe/webhook.ts`) — Verifies Stripe webhook signatures and updates Firestore payment and booking records on payment success/failure/cancel.

- `createPaymentIntent` (`src/stripe/paymentIntent.ts`) — Creates Stripe PaymentIntents (used by client when initiating payments).

- Notification & analytics functions (`src/notifications/*`, `src/analytics/*`) — Helper functions to emit notifications (push/FCM) and compute provider stats. Notable entries:
  - `notifications/bookingNotifications.ts#sendBookingNotification` listens to booking writes and emits `notifications` documents for customers/providers.
  - `notifications/processors/fanOutNotifications.ts#fanOutNotification` mirrors `notifications` documents into the materialised feed (`notificationFeeds/{uid}/items`) and inbox summary (`notificationInbox/{uid}`) collections.

## Build & run

```powershell
cd firebase/functions
npm install
npm run build

cd ../
firebase emulators:start
```

The compiled JS will be in `firebase/functions/lib/` and the emulator will pick up the functions from the compiled output.

## Environment & secrets

- `functions.config()` is used to supply secrets such as Stripe keys. Locally, configure these with `firebase functions:config:set stripe.secret="..." stripe.webhook="..."` and restart the emulator.

## Troubleshooting

- If webhooks fail, check `functions.logger` output in the emulator logs.
- If `adminProxy` returns 502/504, ensure Next.js server is running on port 3000 and that `npm run build` was executed after changes to functions.
