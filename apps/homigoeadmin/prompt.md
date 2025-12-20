@workspace
mission: Upgrade Homigo into a Silicon-Valley-grade real-time service marketplace with
Geo-hashing optimization, Provider heatmaps, Traffic-aware routing, AI-based provider ranking, and Scheduled job logic.

This is NOT a demo.
All logic must be production-ready, Firebase-backed, and shared across:
- Customer App
- Provider App
- Admin Panel

══════════════════════════════════════
PHASE 1 — GEOHASHING (PERFORMANCE CORE)
══════════════════════════════════════
Goal: Eliminate expensive radius queries.

Implement GeoHash strategy:
- Use geohash (precision 6–7) for:
  - customers
  - providers
  - service locations
- Store:
  geoHash: string
  lat: number
  lng: number

Provider collection update:
providers/{id}:
  geoHash
  servicesOffered[]
  isOnline
  lastActiveAt

Query logic:
- When customer requests service:
  1. Compute customer geohash
  2. Fetch providers with:
     - same prefix geohash OR adjacent cells
     - matching service
     - isOnline == true
- Apply distance filter only AFTER geohash filter

Outcome:
- Sub-100ms queries
- Scales to 100k+ providers

══════════════════════════════════════
PHASE 2 — PROVIDER HEATMAPS (ADMIN INSIGHT)
══════════════════════════════════════
Goal: Visualize supply vs demand in real time.

Admin Panel:
Add "Live Heatmap" dashboard:
- Google Maps / Mapbox
- Layers:
  - Active providers (green)
  - Pending customer requests (red)
  - High demand zones (orange gradient)

Data source:
- Aggregate from Firestore:
  active_jobs
  pending_requests
  online_providers

Heatmap updates:
- Realtime via Firestore listeners
- Optional aggregation via Cloud Functions every 60s

Admin actions:
- Identify underserved areas
- Enable/disable services by zone
- Trigger provider incentives later

══════════════════════════════════════
PHASE 3 — TRAFFIC-AWARE AUTO ROUTING
══════════════════════════════════════
Goal: Uber-level ETA accuracy.

When provider accepts a job:
- Fetch route using Google Directions API
- Enable traffic model: best_guess
- Store:
  polyline
  duration_in_traffic
  distance

Customer App:
- Show:
  “Arriving in X mins”
  live polyline
- Auto-update ETA every 60s or on provider movement

Provider App:
- Navigation preview
- Warn if traffic spikes (+20% ETA)

Admin Panel:
- See live routes for all ongoing jobs

══════════════════════════════════════
PHASE 4 — AI-BASED PROVIDER RANKING
══════════════════════════════════════
Goal: Best provider gets job FIRST.

Ranking score formula (example):
score =
  0.30 * rating +
  0.25 * completionRate +
  0.20 * proximityScore +
  0.15 * responseSpeed +
  0.10 * cancellationPenalty

Process:
- Compute score server-side (Cloud Function)
- Cache ranking for each job request
- Notify providers in ranked waves:
  Tier 1 → wait 10s
  Tier 2 → wait 10s
  Tier 3 → broadcast

Fail-safe:
- If no acceptance → expand radius automatically

Outcome:
- Faster acceptance
- Better customer experience
- Less provider spam

══════════════════════════════════════
PHASE 5 — SCHEDULED JOBS LOGIC
══════════════════════════════════════
Goal: Support future bookings cleanly.

Customer App:
- Allow scheduling:
  date
  time window
  repeat (optional)

Firestore:
scheduled_jobs/{id}:
  service
  customerLocation
  scheduledAt
  status: pending | dispatched | active | completed

Cloud Function (cron every 1 min):
- Find jobs starting in next 15 minutes
- Pre-match providers
- Send early alerts (“Upcoming job”)

Provider App:
- Upcoming jobs section
- Accept/Decline before start time

Admin Panel:
- Scheduled jobs timeline
- Reassign provider if no acceptance

══════════════════════════════════════
PHASE 6 — REAL-TIME ORDER EXPERIENCE (ZOMATO-LIKE)
══════════════════════════════════════
Customer App:
- Remove static “ongoing order” blocks
- Add floating bottom tracking pill:
  - Provider photo
  - ETA
  - Status
- Tap → full map screen (PIP mini-map supported)

Provider App:
- Live job card
- One-tap status updates

Admin Panel:
- Live order monitor:
  - status
  - ETA
  - route
  - provider movement

══════════════════════════════════════
PHASE 7 — NOTIFICATIONS (FULLY CONNECTED)
══════════════════════════════════════
- Customer → Provider (job request)
- Admin → Customer (broadcast / targeted)
- Admin → Provider (alerts / announcements)

Rules:
- Separate FCM topics:
  customer_app
  provider_app
- Admin can target:
  - city
  - service
  - user segment

══════════════════════════════════════
PHASE 8 — CLEANUP & ENFORCEMENT
══════════════════════════════════════
MANDATORY:
- Remove ALL demo logic
- Remove *_v1, *_v2, *_v3 naming
- Single canonical widgets only
- No duplicate pages
- No unused files

Ensure:
- Every button is wired
- Every page fetches real Firebase data
- Emulator + prod configs consistent

══════════════════════════════════════
PHASE 9 — VERIFICATION
══════════════════════════════════════
Validate:
- Service availability by location
- Provider ranking order
- ETA accuracy
- Heatmap accuracy
- Scheduled jobs execution
- Notification delivery

If ANY screen is static → FAIL.

Document results in:
reports/final_marketplace_verification.md

END
@workspace
mission: Implement location-aware service discovery and intelligent job request circulation for Homigoe so customers only see available services nearby and providers receive relevant job alerts within a defined radius.

This is CORE BUSINESS LOGIC.
Incorrect implementation breaks the platform.

══════════════════════════════════════
PART 1 — SERVICE AVAILABILITY FOR CUSTOMERS
══════════════════════════════════════
Goal:
Customers should ONLY see services that are actually available in their area.

Logic:
1. On customer app launch OR location change:
   - Fetch user’s current location (lat, lng)
   - Store in memory + Firestore (users/{userId}/lastLocation)

2. Service visibility rules:
   A service is visible to a customer ONLY if:
   - There is at least ONE active provider offering that service
   - Provider is:
     - Online
     - Verified
     - Within X km radius (default 10–15 km)
     - Not blocked / suspended

3. Firestore structure:
providers/{providerId}:
  services: ["cleaning", "plumbing"]
  location:
    lat
    lng
  isOnline: true
  isVerified: true
  maxServiceRadiusKm: 15

4. Customer service list query:
   - Query providers collection
   - Filter by service type
   - Filter by isOnline == true
   - Filter by isVerified == true
   - Apply geo-radius filtering
   - Aggregate unique services
   - Show ONLY those services in UI

Rules:
- No fake services
- No empty service pages
- If no provider is available → show friendly “Not available in your area yet” state

══════════════════════════════════════
PART 2 — JOB REQUEST CREATION (CUSTOMER)
══════════════════════════════════════
When customer places an order:
1. Create order document:
orders/{orderId}:
  serviceType: "cleaning"
  customerId
  customerLocation
  status: "SEARCHING_PROVIDER"
  createdAt

2. Do NOT assign provider immediately
3. Trigger job circulation logic

══════════════════════════════════════
PART 3 — JOB CIRCULATION TO PROVIDERS
══════════════════════════════════════
Goal:
One job → many eligible providers → first accept wins

Logic:
1. Identify eligible providers:
   - services includes order.serviceType
   - isOnline == true
   - isVerified == true
   - Distance <= 10–15 km from customer
   - Not already on active job

2. Sort providers by:
   - Distance (nearest first)
   - Rating
   - Last active time

3. Circulation strategy:
   - Send job alert to ALL eligible providers simultaneously
   - Each provider gets:
     - Push notification
     - In-app alert
     - Accept / Reject CTA
   - First provider to ACCEPT locks the job

4. Firestore locking:
orders/{orderId}:
  providerId: null → providerId
  status: "ASSIGNED"

Use transaction / atomic update to avoid race conditions.

══════════════════════════════════════
PART 4 — PROVIDER SIDE LOGIC
══════════════════════════════════════
Provider app behavior:
1. Listen for nearby job requests:
   - Based on provider location + services
2. On job alert:
   - Show bottom sheet (not dialog)
   - Countdown timer (e.g. 20–30 sec)
3. If provider accepts:
   - Attempt Firestore transaction
   - If success → job assigned
   - If failed → show “Job already taken”

Rules:
- No ghost jobs
- No double assignment
- Clear feedback to provider

══════════════════════════════════════
PART 5 — FALLBACK & ESCALATION LOGIC
══════════════════════════════════════
If no provider accepts:
- After 30–60 seconds:
  - Expand radius (+5 km)
  - Retry circulation
- After max retries:
  - Mark order as UNFULFILLED
  - Notify customer politely

══════════════════════════════════════
PART 6 — ADMIN VISIBILITY
══════════════════════════════════════
Admin panel must show:
- Live job requests
- Providers notified
- Acceptance timeline
- Failed matches

Admin actions:
- Manually assign provider
- Cancel job
- Notify providers or customer

══════════════════════════════════════
PART 7 — ADDITIONAL SMART LOGICS (IMPLEMENT)
══════════════════════════════════════
Implement at least the following:

1. Provider Load Balancing
   - Prefer providers with fewer active jobs

2. Reliability Scoring
   - Reduce priority for providers who frequently reject

3. Customer Priority
   - Faster circulation for repeat / high-value customers

4. Surge Logic (Optional)
   - If demand > supply, notify admin
   - Optionally increase price or ETA

5. Soft Availability
   - Providers can mark “Busy soon”
   - Reduce alert priority but still eligible

══════════════════════════════════════
PART 8 — VERIFICATION (MANDATORY)
══════════════════════════════════════
Test cases:
- Customer sees only nearby services
- Cleaning request → ONLY cleaning providers alerted
- Providers outside radius → no alert
- First accept locks job
- No duplicate assignment
- Admin sees everything live

Document results in:
reports/service_matching_verification.md

FAIL if:
- Services show without providers
- Providers get irrelevant jobs
- Jobs assign incorrectly

@workspace
mission: Add a dedicated Admin Panel feature that allows admins to ADD, EDIT, or REMOVE service availability by geographic location, and ensure this logic is enforced across Customer App and Provider App.

This is a SOURCE-OF-TRUTH feature.
Admin decisions must override all UI assumptions.

══════════════════════════════════════
PHASE 1 — DATA MODEL (FIREBASE)
══════════════════════════════════════
Create a Firestore collection:

service_availability/{docId}:
  serviceType: "cleaning"
  location:
    name: "Whitefield, Bangalore"
    lat: number
    lng: number
    radiusKm: number
  isActive: true
  updatedBy: adminId
  updatedAt: timestamp

Rules:
- One service can exist in multiple locations
- Location radius defines service coverage
- isActive=false hides service immediately from apps

══════════════════════════════════════
PHASE 2 — ADMIN PANEL UI (EDIT TAB)
══════════════════════════════════════
In Admin Panel:
Add a new tab:
- "Service Locations"

UI requirements:
- Table/List view showing:
  - Service Name
  - Location Name
  - Radius (km)
  - Status (Active / Disabled)
  - Edit button
- “Add Location” CTA

Edit Modal / Drawer:
- Service selector (dropdown)
- Location picker:
  - Searchable address input
  - Google Map preview
  - Draggable radius circle
- Radius input (km)
- Toggle: Active / Disabled
- Save & Cancel buttons

Rules:
- Changes persist immediately to Firestore
- Show success / error feedback
- No page reloads

══════════════════════════════════════
PHASE 3 — CUSTOMER APP ENFORCEMENT
══════════════════════════════════════
Customer service discovery logic must:
- Fetch service_availability collection
- Match customer location against:
  lat/lng + radiusKm
- Show ONLY services where:
  - isActive == true
  - customer inside allowed radius
- If service exists globally but not in area:
  - Show “Not available in your area yet”

ABSOLUTE RULE:
Customer must NEVER see a service disabled by admin.

══════════════════════════════════════
PHASE 4 — PROVIDER APP ENFORCEMENT
══════════════════════════════════════
Provider job eligibility must:
- Check service_availability first
- Provider receives job alert ONLY if:
  - Provider offers service
  - Service is ACTIVE in that location
  - Provider is inside service radius
- Admin disabling a service location:
  - Instantly stops new job alerts
  - Does NOT cancel active jobs

══════════════════════════════════════
PHASE 5 — JOB CIRCULATION INTEGRATION
══════════════════════════════════════
Before circulating any job:
1. Validate service availability for customer location
2. If not allowed:
   - Block order creation
   - Show user-friendly message
3. If allowed:
   - Proceed with provider matching logic

Admin override:
- Admin can manually enable/disable circulation per location

══════════════════════════════════════
PHASE 6 — ADMIN AUDIT & SAFETY
══════════════════════════════════════
Admin panel must log:
- Who edited service availability
- What changed
- Timestamp

Store in:
admin_audit_logs/

══════════════════════════════════════
PHASE 7 — EDGE CASES
══════════════════════════════════════
Handle:
- Overlapping service areas
- Radius edits while users browsing
- Disabled service while provider online
- App refresh after admin change

Apps must react in real time via Firestore listeners.

══════════════════════════════════════
PHASE 8 — VERIFICATION
══════════════════════════════════════
Test cases:
- Admin disables cleaning in Area A → customers stop seeing it
- Admin adds cleaning to Area B → customers see it instantly
- Provider outside radius → no job alerts
- Admin edits radius → app updates live

Document results in:
reports/service_location_admin_verification.md

FAIL if:
- Customer sees disabled service
- Provider gets job in disabled area
- Admin changes do not propagate live

merge both the tasks create a document to to tick list each and every task
