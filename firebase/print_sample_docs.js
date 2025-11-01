const admin = require('firebase-admin');

process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8080';
admin.initializeApp({ projectId: 'homigo-admin' });
const db = admin.firestore();

async function printCollectionSample(name, limit = 5) {
  try {
    const snap = await db.collection(name).limit(limit).get();
    console.log(`\n--- ${name} (showing up to ${limit} docs) ---`);
    if (snap.empty) {
      console.log('  (no documents)');
      return;
    }
    snap.forEach(doc => {
      console.log(`
  doc id: ${doc.id}`);
      console.log(JSON.stringify(doc.data(), null, 2));
    });
  } catch (e) {
    console.error(`${name}: ERROR`, e.message);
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
