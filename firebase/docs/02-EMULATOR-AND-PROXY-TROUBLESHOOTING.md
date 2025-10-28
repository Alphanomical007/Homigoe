# Emulator & Proxy Troubleshooting — Homigo

This doc gives quick actionable steps when the admin app shows a blank page through the Hosting emulator or when you see `ERR_CONTENT_DECODING_FAILED` in browser console.

Start sequence (recommended)
1. Start Firebase emulators (from project root):
   - Ensure emulators are configured in `firebase.json`
   - `firebase emulators:start --only hosting,functions,firestore,auth`

2. Build and start Next.js (production server recommended when testing through emulator):
   - cd `apps/homigoadmin`
   - npm run build
   - npm run start

3. Verify ports and endpoints:
   - Next.js: http://localhost:3000 (should serve pages)
   - Hosting emulator: http://127.0.0.1:5000
   - Functions emulator: http://127.0.0.1:5001

Quick checks for blank page
- If you see the background color but no content:
  - Open browser devtools → Network tab → Reload the page via the hosting emulator URL.
  - Inspect the proxied HTML request. If it fails, check Functions logs (emulator) for `adminProxy` errors.

Err: ERR_CONTENT_DECODING_FAILED
- Cause: The proxy forwarded upstream compression headers and the response was double-compressed or mis-labelled.
- Fix: Ensure `adminProxy` removes `Content-Encoding` and `Content-Length` headers from the upstream response before piping to the client. Rebuild functions and restart the emulator after the change.

Dev-mode compilation timeouts
- When Next.js runs in dev mode, compilation may take longer than the proxy timeout. Solutions:
  - Run Next.js in production mode (build + start) while testing via emulator.
  - Increase proxy timeout in `adminProxy` (default change: 30s AbortController implemented).

Logs & tracing
- Functions emulator logs: check terminal where `firebase emulators:start` runs
- Next.js logs: check the terminal running `npm run start` for build/start errors (exit code 1 indicates a problem)

If all else fails
- Try accessing Next.js directly (`http://localhost:3000`) to confirm the app runs.
- If direct access works but proxy path fails, check `adminProxy` source for header forwarding logic and timeouts.
