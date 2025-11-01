const admin = require('firebase-admin');

// Initialize the Admin SDK with projectId and explicitly set Firestore host and ssl
admin.initializeApp({ projectId: 'homigo-admin' });
const db = admin.firestore();
// Force the emulator host and disable SSL so we don't rely on environment variables
try {
  db.settings({ host: 'localhost:8080', ssl: false });
} catch (e) {
  // ignore if settings can't be applied after first use
}

async function printCollectionSample(name, limit = 5) {
  try {
    const snap = await db.collection(name).limit(limit).get();
    console.log(`\n--- ${name} (showing up to ${limit} docs) ---`);
    if (snap.empty) {
      console.log('  (no documents)');
      return;
    }
    snap.forEach(doc => {
      console.log(`\n  doc id: ${doc.id}`);
      console.log(JSON.stringify(doc.data(), null, 2));
    });
  } catch (e) {
    console.error(`${name}: ERROR`, e && e.message ? e.message : e);
  }
}

(async () => {
  await printCollectionSample('users', 5);
  await printCollectionSample('services', 5);
  await printCollectionSample('orders', 5);
  await printCollectionSample('disputes', 5);
  await printCollectionSample('dashboard_stats', 5);
  process.exit(0);
})();
