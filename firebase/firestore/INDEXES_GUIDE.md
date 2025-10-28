# Firestore Indexes Guide

This document explains the composite indexes configured in `firestore.indexes.json`.

## Index Categories

### 1. Orders/Bookings Indexes (7 indexes)
**Purpose:** Support complex queries for order management, filtering, and search

- **customerId + createdAt**: Customer's order history sorted by date
- **providerId + createdAt**: Provider's booking history sorted by date
- **status + createdAt**: Filter orders by status, sorted by date
- **customerId + status + createdAt**: Customer's orders filtered by status
- **providerId + status + createdAt**: Provider's bookings filtered by status
- **status + scheduledDate**: Upcoming orders by status
- **paymentStatus + createdAt**: Track payment processing

### 2. Providers Indexes (4 indexes)
**Purpose:** Support provider discovery, verification, and availability queries

- **status + createdAt**: Filter providers by status (active/pending/inactive)
- **isVerified + rating**: Find top-rated verified providers
- **serviceCategories + rating**: Search providers by service category (array-contains)
- **isAvailable + rating**: Find available providers sorted by rating

### 3. Services Indexes (4 indexes)
**Purpose:** Support service catalog browsing and filtering

- **category + rating**: Browse services by category, sorted by rating
- **category + basePrice**: Find services by category, sorted by price
- **isActive + bookingCount**: Most popular active services
- **tags + rating**: Search services by tags (array-contains)

### 4. Disputes Indexes (5 indexes)
**Purpose:** Support dispute management and resolution workflows

- **status + createdAt**: Filter disputes by status (open/resolved/closed)
- **reporterId + createdAt**: User's dispute history
- **orderId + createdAt**: Disputes for a specific order
- **priority + createdAt**: High-priority disputes first
- **category + status + createdAt**: Filter by dispute type and status

### 5. Payments Indexes (5 indexes)
**Purpose:** Support payment tracking and financial reporting

- **customerId + createdAt**: Customer's payment history
- **providerId + createdAt**: Provider's earnings history
- **status + createdAt**: Track payment status (pending/completed/refunded)
- **orderId + createdAt**: Payments for a specific order
- **type + status + createdAt**: Filter by payment type and status

### 6. Chats Indexes (1 index)
**Purpose:** Support real-time messaging features

- **participants + lastMessageAt**: User's active chats sorted by last message (array-contains)

### 7. Messages Indexes (1 index)
**Purpose:** Support message history within chats

- **createdAt (COLLECTION_GROUP)**: Load chat messages in chronological order across all chat subcollections

### 8. Notifications Indexes (3 indexes)
**Purpose:** Support notification delivery and management

- **userId + createdAt**: User's notification feed
- **userId + isRead + createdAt**: Filter unread notifications
- **type + createdAt**: Filter by notification type (order updates, messages, etc.)

### 9. Analytics Indexes (2 indexes)
**Purpose:** Support reporting and dashboard queries

- **date**: Time-series data sorted by date
- **type + date**: Filter analytics by type (daily stats, revenue, etc.)

### 10. Users Indexes (2 indexes)
**Purpose:** Support user management and admin queries

- **role + createdAt**: List users by role (customer/provider/admin)
- **isActive + lastLoginAt**: Track active users and last login times

### 11. Support Tickets Indexes (2 indexes)
**Purpose:** Support customer service workflows

- **userId + createdAt**: User's support ticket history
- **status + priority + createdAt**: Priority queue for support agents

## Usage Examples

### Query Orders by Customer with Status Filter
```typescript
const ordersRef = collection(db, 'orders');
const q = query(
  ordersRef,
  where('customerId', '==', userId),
  where('status', '==', 'confirmed'),
  orderBy('createdAt', 'desc'),
  limit(20)
);
// Uses index: customerId + status + createdAt
```

### Find Top-Rated Verified Providers
```typescript
const providersRef = collection(db, 'providers');
const q = query(
  providersRef,
  where('isVerified', '==', true),
  orderBy('rating', 'desc'),
  limit(10)
);
// Uses index: isVerified + rating
```

### Search Services by Category and Price
```typescript
const servicesRef = collection(db, 'services');
const q = query(
  servicesRef,
  where('category', '==', 'cleaning'),
  orderBy('basePrice', 'asc')
);
// Uses index: category + basePrice
```

### Get User's Unread Notifications
```typescript
const notificationsRef = collection(db, 'notifications');
const q = query(
  notificationsRef,
  where('userId', '==', userId),
  where('isRead', '==', false),
  orderBy('createdAt', 'desc')
);
// Uses index: userId + isRead + createdAt
```

### Find High-Priority Open Disputes
```typescript
const disputesRef = collection(db, 'disputes');
const q = query(
  disputesRef,
  orderBy('priority', 'desc'),
  orderBy('createdAt', 'asc'),
  where('status', '==', 'open')
);
// Uses index: priority + createdAt (note: where clause must come after orderBy for priority)
```

## Index Deployment

Deploy indexes to Firebase:

```bash
# Deploy all indexes
firebase deploy --only firestore:indexes

# Deploy indexes to specific project
firebase deploy --only firestore:indexes --project your-project-id
```

## Monitoring Index Usage

1. **Firebase Console → Firestore → Indexes**
   - View all indexes and their build status
   - See index sizes and performance metrics

2. **Missing Index Errors**
   - Firestore will provide a direct link to create missing indexes
   - Add these to `firestore.indexes.json` for version control

3. **Index Optimization**
   - Remove unused indexes to reduce storage costs
   - Monitor query patterns in Cloud Firestore usage dashboard

## Cost Considerations

- Each index entry counts toward document writes
- Index storage is billed separately from document storage
- Composite indexes can significantly increase storage costs for large collections
- Consider using single-field indexes when possible (created automatically)

## Best Practices

1. **Only create indexes you need** - Don't pre-optimize
2. **Test queries locally first** - Use Firebase Emulator Suite
3. **Monitor index build times** - Large collections can take hours to index
4. **Use exemptions sparingly** - Field overrides can cause unexpected query failures
5. **Version control indexes** - Always commit `firestore.indexes.json` changes

## Automatic Single-Field Indexes

Firestore automatically creates single-field indexes for:
- Each field in ascending order
- Each field in descending order
- Each array field in array-contains mode

These don't need to be defined in `firestore.indexes.json`.

## Collection Group Queries

The `messages` index uses `COLLECTION_GROUP` scope to query across all chat subcollections:

```typescript
const allMessages = collectionGroup(db, 'messages');
const q = query(allMessages, orderBy('createdAt', 'asc'));
// Queries messages across ALL chats
```

## Troubleshooting

### Index Not Building
- Check Firebase Console for build status
- Large collections can take hours or days to index
- Rebuild indexes if they get stuck

### Query Still Requires Index
- Wait for index to finish building (check Console)
- Ensure index fields match query exactly (order matters!)
- Check for field type mismatches (string vs number)

### Index Too Large
- Consider pagination to reduce result set sizes
- Use single-field indexes when possible
- Denormalize data to avoid complex queries

## Related Documentation

- [STORAGE_ARCHITECTURE.md](../STORAGE_ARCHITECTURE.md) - Complete data model
- [firestore.rules](firestore.rules) - Security rules
- [Firebase Indexing Docs](https://firebase.google.com/docs/firestore/query-data/indexing)
