const admin = require('firebase-admin');

// Use emulator host from env var or default
const host = process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8080';
if (!process.env.FIRESTORE_EMULATOR_HOST) {
  process.env.FIRESTORE_EMULATOR_HOST = host;
}

admin.initializeApp({ projectId: 'homigo-admin' });
const db = admin.firestore();

(async () => {
  const names = ['users', 'services', 'orders', 'disputes', 'dashboard_stats'];
  for (const n of names) {
    try {
      const snap = await db.collection(n).get();
      console.log(`${n}: ${snap.size}`);
    } catch (e) {
      console.log(`${n}: ERROR ${e.message}`);
    }
  }
  process.exit(0);
})();
