#!/usr/bin/env node
const admin = require('firebase-admin');

process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8085';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({ projectId: 'homigoe' });
const db = admin.firestore();

async function checkData() {
    console.log('\n📊 Checking Emulator Data...\n');
    
    const collections = ['services', 'orders', 'bookings', 'users', 'providers', 'notifications'];
    
    for (const collectionName of collections) {
        const snapshot = await db.collection(collectionName).limit(3).get();
        console.log(`📁 ${collectionName}: ${snapshot.size} documents`);
        if (snapshot.size > 0) {
            snapshot.docs.forEach((doc, i) => {
                const data = doc.data();
                console.log(`   [${i + 1}] ${doc.id}`);
                const keys = Object.keys(data).slice(0, 5);
                console.log(`       Keys: ${keys.join(', ')}${Object.keys(data).length > 5 ? '...' : ''}`);
            });
        }
    }
    
    console.log('\n✅ Done\n');
    process.exit(0);
}

checkData().catch(console.error);
