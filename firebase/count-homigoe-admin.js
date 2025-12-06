#!/usr/bin/env node

process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8085';

const admin = require('firebase-admin');

admin.initializeApp({ projectId: 'homigoe' });

const db = admin.firestore();

async function main() {
  const collections = ['users', 'services', 'orders', 'bookings', 'providers', 'disputes'];
  for (const col of collections) {
    const snap = await db.collection(col).count().get();
    const count = snap.data().count;
    console.log(`${col}: ${count}`);
  }
  process.exit(0);
}

main().catch((error) => {
  console.error('count script failed', error);
  process.exit(1);
});
