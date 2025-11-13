# Homigo Completion Plan

Comprehensive, sequential plan for finishing the OpenStreetMap migration, unifying all apps, and clearing outstanding lint/quality issues.

---

## Phase 0 – Baseline Verification

1. **Seed Emulator Data**
   - Command: `node firebase/reset-and-import.js`.
   - Expected: users, services, orders, disputes, and dashboard cache populated (per script logs).
2. **Launch All Services**
   - Command: `powershell -ExecutionPolicy Bypass -File .\start-all.ps1` (now checks `node`, `npm`, `firebase`, `flutter` before launching, then spawns emulator + both apps + admin panel).
   - Confirm: Admin at `http://localhost:3000`; Firebase Emulator UI at `http://localhost:4000`.
3. **Snapshot Current Issues**
   - Lint: `cd apps/homigoadmin && npm run lint`.
   - Build: `npm run build` (after lint fixes begin) to catch stricter errors early.

---

## Phase 1 – Admin App Hardening

1. **Centralize Shared Types**
   - Create/extend `apps/homigoadmin/src/types/` for `Booking`, `Provider`, `Service`, `DashboardStats`.
   - Replace every `any` flagged in API routes/components with these interfaces.
2. **API Route Cleanup** (files under `src/app/api/`)
   - `bookings/route.ts`: type Firestore payloads, remove `any`.
   - `providers/[id]/route.ts`, `providers/route.ts`, `services/route.ts`: type query params/results; eliminate unused helpers.
   - Ensure each handler validates query params and returns typed JSON responses.
3. **Component Hygiene**
   - `DashboardPage.tsx`, `ServicesPage.tsx`, `BookingDetailDrawer.tsx`: wire typed hooks, remove unused imports, fix `useEffect` dependency warnings.
   - `settings/page.tsx`, `dashboard/KPICard.tsx`, `AddServiceForm.tsx`, etc.: delete unused icons/vars.
4. **Firebase Client Wrapper**
   - Trim unused imports (`inMemoryPersistence`) and unused locals (`authHostname`, `authPort`, `e`).
   - Add guard clauses or comments where emulator detection occurs.
5. **Re-run Lint/Build**
   - Expect zero ESLint errors; warnings restricted to conscious exceptions.
   - Execute `npm run build` to ensure Next.js compiles cleanly.
6. **Update Documentation**
   - Reflect new types/hooks in `INTEGRATION_GUIDE.tsx` if APIs change.

---

## Phase 2 – Admin Map & Realtime Validation

1. **Leaflet Components Audit**
   - Files: `components/maps/LiveLeafletMap.tsx`, `components/MapPage.tsx`, `app/live-map/page.tsx`.
   - Confirm tile URLs, attribution, and marker icons load via DevTools.
2. **Realtime Streams**
   - Verify Firestore listeners on `users` (providers) and `orders` respect the new seed schema.
   - Add type guards for optional fields (e.g., `location`, `providerDetails`).
3. **Fallback & Error UX**
   - Ensure map components render friendly messaging if Firestore returns empty sets/offline state.
4. **Manual QA**
   - Approve/reject provider via modal; confirm Firestore updates and map reflects status change.
   - Open booking drawer -> location map centers correctly.

---

## Phase 3 – Flutter Apps Map Migration

1. **Dependency Setup**
   - In `apps/customer_app` and `apps/provider_app`, add `flutter_map`, `latlong2`, and `flutter_cached_network_image` (if not already).
   - Remove `google_maps_flutter` and Google API keys from env files.
2. **Shared Map Widget**
   - Create a reusable Leaflet widget (e.g., `lib/widgets/osm_map.dart`) to render tiles from OpenStreetMap with marker support.
   - Handle dynamic center/zoom and optional polylines for routes (future-friendly).
3. **Customer App Touchpoints**
   - Booking flow map (address confirmation), live job tracking, service discovery.
   - Ensure Firestore location data (lat/long) matches the new seeds.
4. **Provider App Touchpoints**
   - Job list detail map, navigation helper, availability radius visualizer.
   - Implement real-time updates using Firestore streams.
5. **Platform Validation**
   - Android Emulator: verify tile loading performance.
   - (Optional) iOS Simulator: confirm plugin compatibility if Mac workspace available.
6. **Document Usage**
   - Update `AI_IMAGE_GENERATION_GUIDE.md` or create `MAP_INTEGRATION_GUIDE.md` to describe OSM usage in Flutter.

---

## Phase 4 – Backend / Firebase Hooks

1. **Realtime Presence**
   - Confirm provider status (`presenceStatus`, `lastSeenAt`) updates from mobile apps.
   - If gaps exist, add callable functions or Firestore triggers under `cloud_functions`.
2. **Dashboard Derived Metrics**
   - Recalculate metrics after seed updates; ensure admin dashboard queries align with `dashboard_stats` document shape.
3. **Security Rules Review**
   - Inspect `firestore.rules` and `storage.rules` for new paths introduced by map/geospatial data.
   - Update emulator tests (`firebase/test-dashboard-integration.js`, etc.) if data models changed.
4. **CI Script Alignment**
   - If lint/build scripts change, reflect in `READY_FOR_PR.txt` checklist.

---

## Phase 5 – Testing & Sign-off

1. **Automated Tests**
   - Admin: `npm run test` (if configured) or add smoke tests for map components using Vitest.
   - Mobile: run Flutter integration tests or at minimum `flutter test` in each app.
   - Firebase scripts: execute `firebase/test-services-api.js` and similar to validate endpoints.
2. **Manual Regression**
   - End-to-end flow: customer books -> provider accepts -> admin monitors live map -> job completion.
   - Dispute resolution path, note creation, provider verification.
3. **Performance Spot-Check**
   - Monitor console for warnings about tile loading or Firestore quota.
   - Evaluate map rendering on mid-tier hardware.
4. **Documentation Update**
   - Summarize completed work in `PROJECT_DOCUMENTATION.md` or `READY_FOR_PR.txt`.
   - Capture residual risks or follow-up items.

---

## Deliverables Checklist

- [ ] All ESLint errors resolved; warnings justified or removed.
- [ ] Admin `npm run build` passes without modification.
- [ ] Flutter apps display OSM maps in all relevant screens.
- [ ] Firestore realtime updates flow between mobile apps and admin map.
- [ ] Security rules updated for new data access patterns.
- [ ] Documentation refreshed (integration guide, map guide, PR checklist).
- [ ] Manual and automated regression complete.

---

Follow the phases sequentially. Each phase can be owned end-to-end before moving on to the next to keep the integration work predictable and reviewable.
