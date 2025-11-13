# Firestore Data Model

This document captures the canonical Firestore schema shared by the customer, provider, and admin surfaces. It is the source of truth for emulator seeding scripts, security rules, and Cloud Function triggers. Keep it updated whenever collections or critical fields change.

## Conventions

- All timestamps are stored as native Firestore `Timestamp` values and expressed in UTC.
- Monetary fields use integer cents (e.g., `totalCents = 2599`). Formatting for display happens in the client.
- Boolean feature flags live under `/systemConfig/features` and gate app behaviour without requiring redeploys.
- Soft deletes use `deletedAt` (timestamp) and `deletedBy` (uid) instead of removing documents outright when auditability is required.
- Emulator-first: seeding scripts must populate only the collections outlined here; production data is managed by Cloud Functions or admin workflows.

## Top-Level Collections

### `users`

Stores authenticated account profiles and role metadata.

| Field | Type | Notes |
| `fcmTokens` | array of string | Device tokens registered for push. Maintained by notification service. |
| `uid` | string | Must match the Firebase Auth UID. Primary key. |
| `role` | string | `customer` \| `provider` \| `admin`. Admins also require entry in `/admins`. |
| `displayName` | string | Render-friendly name. |
| `photoUrl` | string? | HTTPS URL to avatar. |
| `createdAt` | timestamp | Set by client or Cloud Function on creation. |
| `updatedAt` | timestamp | Auto-updated by clients/Functions. |
| `address` | map? | Structured address used for bookings and dispatch. |
| `fcmTokens` | array of string | Device tokens registered for push. Maintained by notification service. |

Composite indexes:

- `role ASC, createdAt DESC` for admin dashboards
- `email ASC` enforced via Auth uniqueness (no composite index necessary)

### `providers`

One-to-one extension of `users` for service providers.

| Field | Type | Notes |
| --- | --- | --- |
| `serviceCategories` | array of string | Category slugs served by provider. |
| `rateCard` | map | Pricing metadata keyed by serviceId. |
| `bio` | string | Markdown-limited description. |
| `createdAt` / `updatedAt` | timestamp | Audit timestamps. |

Subcollections:

- `reviews/{reviewId}` (immutable rating history)
- `earnings/{yyyyMM}` (aggregated payout statements updated by Cloud Functions)
- `payouts/{payoutId}` (new; individual payout records with `status`, `amountCents`, `transferId`)

Indexes:

- Composite: `status ASC, location.geoHash ASC` for nearby provider discovery (mobile app).

### `services`

Reference metadata for bookable services. Admin-only writes.

| Field | Type | Notes |
| --- | --- | --- |
| `name` | string | Display name. |
| `description` | string | Markdown supported. |
| `isActive` | bool | Inactive services hidden from clients. |
| `priceType` | string | `fixed` \| `hourly`. |
| `basePriceCents` | number | Minimum price. |
| `meta` | map | Schedule windows, duration, equipment requirements. |

### `orders`

Represents bookings between customers and providers.

| Field | Type | Notes |
| --- | --- | --- |
| `customerId` | string | UID of the customer. |
| `providerId` | string | UID of the provider. |
| `serviceId` | string | FK to `services`. |
| `status` | string | Workflow: `pending` → `confirmed` → `en_route` → `in_progress` → `completed` \| `cancelled` \| `disputed`. |
| `paymentStatus` | string | `pending` \| `authorized` \| `captured` \| `refunded`. Only admins or Functions may modify. |
| `scheduledFor` | timestamp | Appointment time. |
| `location` | map | Customer location snapshot. |
| `priceQuoteCents` | number | Captured at checkout. |
| `addons` | array of map | Optional extras (id, quantity, unitPriceCents). |
| `notes` | string? | Customer message to provider. |
| `timeline` | array of map | Event log appended by Cloud Functions (status, actor, timestamp). |
| `createdAt` / `updatedAt` | timestamp | Standard audit. |

Subcollections:

- `messages/{messageId}` (chat fallback if dedicated chat not created)
- `events/{eventId}` (immutable automation events produced by Cloud Functions)

Indexes:

- `customerId ASC, status ASC, scheduledFor DESC`
- `providerId ASC, status ASC, scheduledFor DESC`

### `notifications`

Write-once records fan-out to clients via Cloud Functions and server-sent events.

| Field | Type | Notes |
| --- | --- | --- |
| `userId` | string | Recipient UID. |
| `type` | string | `order_update`, `payout_update`, `system_alert`, etc. |
| `title` | string | Localised title text. |
| `body` | string | Localised body content. |
| `deepLink` | string? | In-app navigation target. |
| `metadata` | map | Arbitrary payload passed to clients. |
| `channels` | map | Flags for `push`, `inApp`, `email`. |
| `isRead` | bool | Client toggles to true when opened. |
| `readAt` | timestamp? | Populated when user acknowledges. |
| `createdAt` | timestamp | Set server-side. |

Supporting collections:

- `notificationFeeds/{uid}/items/{notificationId}` (ordered materialised view for infinite scroll; populated by Cloud Function `fanOutNotification`).
- `notificationInbox/{uid}` (single doc summarising unread counts and the latest notification metadata).
- Cloud Function `fanOutNotification` writes to both collections in real time whenever `/notifications/{notificationId}` mutates.

Metadata guidelines:

- `orderId` (string) opens the provider job details page inside the provider app.
- `deepLink` (string) pushes a named route on mobile clients (e.g., `/earnings` for payout summaries).
- `payoutId` (string) links to the payout ledger when surfaced on web dashboards.
- Keep payloads lightweight and prefer identifiers that clients can dereference over embedding full objects.

Indexes:

- `userId ASC, createdAt DESC`
- Subcollection `items`: `createdAt DESC` (collection group query).

### `disputes`

Tracks dispute lifecycle across orders.

| Field | Type | Notes |
| --- | --- | --- |
| `orderId` | string | FK to `orders`. |
| `reporterId` | string | UID submitting the dispute. |
| `respondentId` | string | Opposing party UID. |
| `status` | string | `open` \| `investigating` \| `resolved` \| `closed`. |
| `summary` | string | Short description. |
| `attachments` | array of string | Storage paths for uploaded evidence. |
| `resolution` | map? | Populated by admins. |
| `createdAt` / `updatedAt` | timestamp | Lifecycle tracking. |

Subcollection `messages/{messageId}` is used for threaded dialogue.

### `payments`

Records Stripe/Paystack transaction details.

| Field | Type | Notes |
| --- | --- | --- |
| `orderId` | string | Order reference. |
| `customerId` | string | UID. |
| `providerId` | string | UID. |
| `status` | string | `pending` \| `authorized` \| `captured` \| `refunded` \| `failed`. |
| `grossCents` | number | Pre-fee amount. |
| `platformFeeCents` | number | Platform fee. |
| `netPayoutCents` | number | Provider share. |
| `processor` | string | `stripe` \| `paystack`. |
| `processorChargeId` | string | External ID. |
| `createdAt` | timestamp | Set by Functions. |

### `chats`

One document per conversation with the related messages stored in a subcollection.

| Field | Type | Notes |
| --- | --- | --- |
| `participants` | array of string | Two UIDs involved in the chat. |
| `lastMessage` | map? | Cached summary for list view. |
| `orderId` | string? | Optional link to order. |
| `createdAt` / `updatedAt` | timestamp | Updated via Functions on message write. |

`messages/{messageId}` fields:

- `senderId` (string)
- `body` (string)
- `attachments` (array of string)
- `sentAt` (timestamp)
- `editedAt` (timestamp?)

### `supportTickets`

Customer support queue accessible to admins.

| Field | Type | Notes |
| --- | --- | --- |
| `userId` | string | UID opening the ticket. |
| `status` | string | `open` \| `pending_agent` \| `resolved` \| `closed`. |
| `subject` | string | Short issue summary. |
| `description` | string | Detailed message. |
| `priority` | string | `low` \| `medium` \| `high`. |
| `createdAt` / `updatedAt` | timestamp | Standard audit. |

Subcollection `messages/{messageId}` follows the same structure as chat messages for agent responses.

### `systemConfig`

Central configuration managed by admins.

| Field | Type | Notes |
| --- | --- | --- |
| `features` | map | Feature flags toggled at runtime. |
| `pricing` | map | Global pricing adjustments (e.g., surge multipliers). |
| `notifications` | map | Default channel preferences/thresholds. |
| `updatedAt` | timestamp | Last change processed by Cloud Function to purge caches. |

### `analytics`

Write-only metrics aggregated by backend jobs.

| Field | Type | Notes |
| --- | --- | --- |
| `scope` | string | e.g., `dailyOrders`. |
| `period` | string | ISO date or month to indicate range. |
| `metric` | map | Arbitrary counters. |
| `updatedAt` | timestamp | Last compute cycle. |

## Emulator Seeding Guidelines

1. Use `firebase/import-seed-data.js` as the entry point. Scripts should import field names exactly as documented.
2. Seed data must avoid collisions with production IDs. Use deterministic prefixes like `seed-` to simplify cleanup with `scripts/remove-demo-data.js`.
3. When seeding providers/orders, also seed complementary notifications so UI flows can be tested end-to-end.
4. Seed scripts must not enrol admin UIDs directly—use `firebase/setup-admin.ps1` to apply custom claims for local testing.

## Security Rule Alignment Checklist

- Every collection listed here requires matching allow statements in `firebase/firestore/firestore.rules`.
- When adding new fields that gate access (e.g., `status`, `userId`), ensure rules restrict updates to valid transitions.
- For new subcollections exposed to mobile clients, add helper functions for parent ownership checks to avoid repeated `get` calls.

## Pending Work

- Add regression tests for the `fanOutNotification` trigger and cover failure-retry scenarios.
- Add composite indexes for `notificationFeeds` collection group once queries are finalised.
- Document BigQuery export mapping after the analytics pipeline is implemented.

Keep this document synchronised with schema migrations and communicate changes to QA so test fixtures stay current.
