# Services (Client) & Server API — Homigo Admin

Client services
- Location: `src/services/*` (examples: `userService.ts`, `dashboardService.ts`, `bookingService.ts`)
- Responsibilities:
  - Fetch data from server API endpoints under `/api/*`
  - Provide demo-mode fallbacks when `NEXT_PUBLIC_DEMO_MODE=true`
  - Add helper functions for pagination, filtering, and token-based auth

Auth & requests
- `userService.fetchWithAuth` pattern obtains ID token from AuthContext and sets Authorization header `Bearer <token>` for server API calls. It retries once on 401 by forcing token refresh.

Server API routes (Next.js App Router)
- Location: `src/app/api/{users,providers,services,disputes}/route.ts`
- Common patterns:
  - `GET` supports pagination: `?page=0&pageSize=20&search=foo&sortField=name&sortOrder=asc&all=true`
  - `POST` expects JSON body for create operations; `PATCH` for updates; `DELETE` for deletion
  - Admin guard: `requireAdminAuth(request)` validates the Authorization header (ID token) using server-side Firebase Admin SDK and checks for `decoded.admin === true`
- Example: `api/services/route.ts` returns `{ data: ServiceRecord[], total }` and converts Firestore Timestamp fields to ISO strings.

Error handling
- Server returns JSON messages with appropriate HTTP status codes. Client services parse error JSON and surface friendly messages.

Demo fallback behavior
- If running admin in demo mode, the client services short-circuit network calls and return in-memory demo datasets. This is useful for test screenshots and local UX development.

Extending the API
- Add route files under `src/app/api/*/route.ts`. Follow the existing pattern: require admin auth, validate inputs, interact with `firebaseAdminDb`, return JSON `{ data, total }` for lists.
