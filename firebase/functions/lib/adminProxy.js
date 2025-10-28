"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.adminProxy = void 0;
const functions = __importStar(require("firebase-functions"));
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
exports.adminProxy = functions
    .region('asia-south1')
    .https.onRequest(async (req, res) => {
    // Check if running in emulator
    const isEmulator = process.env.FUNCTIONS_EMULATOR === 'true' ||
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
        const headers = {};
        Object.entries(req.headers).forEach(([key, value]) => {
            if (!value)
                return;
            if (HOP_BY_HOP_HEADERS.has(key.toLowerCase()))
                return;
            headers[key] = Array.isArray(value) ? value.join(',') : value;
        });
        // Add timeout for the fetch request
        const controller = new AbortController();
        const timeout = setTimeout(() => controller.abort(), 30000); // 30 second timeout
        const init = {
            method: req.method,
            headers,
            redirect: 'manual',
            signal: controller.signal,
        };
        if (!['GET', 'HEAD'].includes((req.method || '').toUpperCase()) && req.rawBody?.length) {
            init.body = req.rawBody;
        }
        const upstream = await fetch(targetUrl, init);
        clearTimeout(timeout);
        res.status(upstream.status);
        // Copy headers but skip compression-related headers
        // Let Firebase Hosting handle compression
        upstream.headers.forEach((value, name) => {
            const lowerName = name.toLowerCase();
            if (HOP_BY_HOP_HEADERS.has(lowerName))
                return;
            // Skip compression headers - Firebase will handle compression
            if (lowerName === 'content-encoding')
                return;
            if (lowerName === 'content-length')
                return;
            res.setHeader(name, value);
        });
        const buffer = Buffer.from(await upstream.arrayBuffer());
        res.send(buffer);
        console.log(`[adminProxy] Success: ${upstream.status} ${originalPath}`);
    }
    catch (error) {
        console.error('[adminProxy] Error:', error);
        if (error instanceof Error && error.name === 'AbortError') {
            res.status(504).send('Gateway timeout - Next.js server took too long to respond.');
        }
        else {
            res.status(502).send('Failed to proxy admin request. Make sure Next.js server is running on port 3000.');
        }
    }
});
//# sourceMappingURL=adminProxy.js.map