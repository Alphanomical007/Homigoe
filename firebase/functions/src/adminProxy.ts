import * as functions from 'firebase-functions';

const HOP_BY_HOP_HEADERS = new Set([
  'connection',
  'keep-alive',
  'proxy-authenticate',
  'proxy-authorization',
  'te',
  'transfer-encoding',
  'upgrade',
  'content-length',
  'host',
]);

// Proxy requests from Firebase Hosting to the local Next.js server.
// Works in both emulator (development) and production environments.
export const adminProxy = functions
  .region('asia-south1')
  .https.onRequest(async (req, res) => {
  // Check if running in emulator
  const isEmulator =
    process.env.FUNCTIONS_EMULATOR === 'true' ||
    Boolean(process.env.FIREBASE_EMULATOR_HUB) ||
    Boolean(process.env.EMULATOR_HOST);

  // In emulator, proxy to local Next.js server
  // In production, this function should be replaced with static hosting
  const targetOrigin = isEmulator 
    ? (process.env.ADMIN_DEV_HOST || 'http://127.0.0.1:3000')
    : (process.env.ADMIN_PROD_URL || 'https://your-admin-domain.com');

  const originalPath = req.originalUrl || req.url || '/';
  const targetUrl = new URL(originalPath, targetOrigin).toString();

  console.log(`[adminProxy] ${req.method} ${originalPath} -> ${targetUrl}`);

  try {
    const headers: Record<string, string> = {};
    Object.entries(req.headers).forEach(([key, value]) => {
      if (!value) return;
      if (HOP_BY_HOP_HEADERS.has(key.toLowerCase())) return;
      headers[key] = Array.isArray(value) ? value.join(',') : value;
    });

    // Add timeout for the fetch request
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 30000); // 30 second timeout

    const init: RequestInit = {
      method: req.method,
      headers,
      redirect: 'manual',
      signal: controller.signal,
    };

    if (!['GET', 'HEAD'].includes((req.method || '').toUpperCase()) && req.rawBody?.length) {
      init.body = req.rawBody as unknown as BodyInit;
    }

    const upstream = await fetch(targetUrl, init);
    clearTimeout(timeout);

    res.status(upstream.status);
    
    // Copy headers but skip compression-related headers
    // Let Firebase Hosting handle compression
    upstream.headers.forEach((value, name) => {
      const lowerName = name.toLowerCase();
      if (HOP_BY_HOP_HEADERS.has(lowerName)) return;
      // Skip compression headers - Firebase will handle compression
      if (lowerName === 'content-encoding') return;
      if (lowerName === 'content-length') return;
      res.setHeader(name, value);
    });

    const buffer = Buffer.from(await upstream.arrayBuffer());
    res.send(buffer);
    
    console.log(`[adminProxy] Success: ${upstream.status} ${originalPath}`);
  } catch (error) {
    console.error('[adminProxy] Error:', error);
    if (error instanceof Error && error.name === 'AbortError') {
      res.status(504).send('Gateway timeout - Next.js server took too long to respond.');
    } else {
      res.status(502).send('Failed to proxy admin request. Make sure Next.js server is running on port 3000.');
    }
  }
});
