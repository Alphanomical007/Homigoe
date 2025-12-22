# Provider App – Shift Slots Seeding (Firestore)

This provider experience expects shift slots to exist in Firestore so the “Shifts” tab can render bookable slots.

## Collections

### 1) `shift_slots/{slotId}` (admin-managed, provider-read)

**Required fields used by the app**
- `date` (string): `YYYY-MM-DD` (local date string)
- `category` (string): e.g. `Lunch`, `Snacks`, `Dinner`
- `startMinutes` (number): minutes since midnight (e.g. 720 for 12:00)
- `endMinutes` (number): minutes since midnight
- `capacity` (number): total seats/slots
- `bookedCount` (number): current booked count
- `isPeak` (bool): shows a “PEAK” style chip
- `demand` (string): one of `low`, `medium`, `high`
- `isActive` (bool): whether slot is bookable/visible

**Example document**
```json
{
  "date": "2025-12-22",
  "category": "Lunch",
  "startMinutes": 720,
  "endMinutes": 840,
  "capacity": 10,
  "bookedCount": 2,
  "isPeak": true,
  "demand": "high",
  "isActive": true
}
```

Notes:
- `slotId` can be any unique string. A practical convention is:
  - `YYYY-MM-DD_LUNCH_1200_1400`
- The booking transaction increments/decrements `bookedCount` on the slot.

### 2) `shift_bookings/{bookingId}` (provider-owned)

These are created automatically by the app when a provider books/unbooks.

**Fields created by the app**
- `providerId` (string)
- `date` (string)
- `slotId` (string)
- `createdAt` (server timestamp)

## Quick sanity checklist

- Open provider app → Shifts → pick a day with seeded `shift_slots` → you should see cards grouped by `category`.
- Tapping the checkbox should create/delete a booking and update the `bookedCount`.

## Rules deployment

From repo root (where `firebase.json` is):

- `firebase deploy --only firestore:rules`

Make sure you’re logged into the correct Firebase project before deploying.
