#!/usr/bin/env node

/**
 * Verify Firestore Data
 * 
 * This script checks if all data has been properly imported to Firestore
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// ⚠️  MUST SET EMULATOR BEFORE INITIALIZING ADMIN SDK
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({
    projectId: 'homigoe-admin',
});

const db = admin.firestore();

async function verifyData() {
    console.log('\n📊 Verifying Firestore Data...\n');

    try {
        const collections = ['users', 'services', 'orders', 'disputes', 'bookings', 'providers'];

        for (const col of collections) {
            const snap = await db.collection(col).count().get();
            const count = snap.data().count;
            if (count > 0) {
                console.log(`✅ ${col}: ${count} documents`);
            } else {
                console.log(`ℹ️  ${col}: empty`);
            }
        }

        console.log('\n✅ Verification complete!\n');
        process.exit(0);
    } catch (error) {
        console.error('❌ Error:', error.message);
        process.exit(1);
    }
}

setTimeout(() => {
    verifyData();
}, 500);