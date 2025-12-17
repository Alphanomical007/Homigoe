
import admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';

// --- INIT ---
const serviceAccountPath = path.resolve(process.cwd(), 'service-account.json');

try {
    if (!admin.apps.length) {
        if (!fs.existsSync(serviceAccountPath)) {
            console.error('ERROR: service-account.json not found at', serviceAccountPath);
            process.exit(1);
        }
        const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
        admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
            projectId: 'homigoe-2025'
        });
        console.log('Firebase Admin initialized successfully.');
    }
} catch (e) {
    console.error("Init Error:", e);
    process.exit(1);
}

const db = admin.firestore();
const auth = admin.auth();

async function cleanupData() {
    console.log('Starting DEEP cleanup process...');

    const collectionsToCheck = ['users', 'providers', 'customers', 'bookings', 'providerProfiles', 'adminProfiles'];

    for (const collectionName of collectionsToCheck) {
        console.log(`\nScanning collection: ${collectionName}...`);
        try {
            const snapshot = await db.collection(collectionName).get();
            if (snapshot.empty) {
                console.log(`  Collection ${collectionName} is empty.`);
                continue;
            }

            let deletedCount = 0;
            const deleteBatchLimit = 400;
            let batch = db.batch();
            let batchCount = 0;

            for (const doc of snapshot.docs) {
                const data = doc.data();
                const keys = Object.keys(data);
                let shouldDelete = false;
                let reason = '';

                // Criterion 1: Almost empty document (<= 1 field, usually just ID or created_at)
                if (keys.length <= 1) {
                    shouldDelete = true;
                    reason = `Almost empty (keys: ${keys.length})`;
                }

                // Criterion 2: Explicitly empty
                if (keys.length === 0) {
                    shouldDelete = true;
                    reason = 'Completely empty';
                }

                // Criterion 3: Missing essential fields based on collection
                if (!shouldDelete) {
                    if (collectionName === 'users' && !data.email) {
                        shouldDelete = true;
                        reason = 'Missing email';
                    }
                    if (collectionName === 'bookings' && (!data.customerId || !data.providerId)) {
                        shouldDelete = true;
                        reason = 'Invalid booking (missing references)';
                    }
                }

                // Criterion 4: Typo domain check (recursive)
                if (!shouldDelete) {
                    const jsonString = JSON.stringify(data).toLowerCase();
                    if (jsonString.includes('@homigeo.com')) {
                        shouldDelete = true;
                        reason = 'Typo domain @homigeo.com found';
                    }
                }

                if (shouldDelete) {
                    console.log(`  Deleting ${doc.id}: ${reason}`);
                    batch.delete(doc.ref);
                    batchCount++;
                    deletedCount++;

                    if (batchCount >= deleteBatchLimit) {
                        await batch.commit();
                        batch = db.batch();
                        batchCount = 0;
                    }
                }
            }

            if (batchCount > 0) {
                await batch.commit();
            }
            console.log(`  Result: Deleted ${deletedCount} documents from ${collectionName}.`);

        } catch (err) {
            console.error(`  Error scanning ${collectionName}:`, err);
        }
    }

    // Auth Cleanup as well
    console.log('\nScanning Auth users for @homigeo.com...');
    try {
        const listUsers = await auth.listUsers(1000);
        const usersToDelete = listUsers.users.filter(u => u.email && u.email.toLowerCase().includes('@homigeo.com'));
        for (const u of usersToDelete) {
            console.log(`  Deleting Auth User: ${u.email}`);
            await auth.deleteUser(u.uid);
        }
        console.log(`  Result: Deleted ${usersToDelete.length} auth users.`);
    } catch (e) {
        console.error('  Error scanning Auth:', e);
    }


    // --- REFERENTIAL INTEGRITY CHECK ---
    console.log('\nStarting Referential Integrity Check...');

    // 1. Get all valid IDs
    const userIds = new Set((await db.collection('users').get()).docs.map(d => d.id));
    const providerIds = new Set((await db.collection('providers').get()).docs.map(d => d.id));

    console.log(`Valid Users: ${userIds.size}, Valid Providers: ${providerIds.size}`);

    // 2. Check Bookings
    const bookingSnap = await db.collection('bookings').get();
    let orphanCount = 0;
    const bookingBatch = db.batch();
    let bookingBatchCount = 0;

    for (const doc of bookingSnap.docs) {
        const data = doc.data();
        let isOrphan = false;

        if (data.customerId && !userIds.has(data.customerId)) {
            isOrphan = true;
            console.log(`  Orphan Booking ${doc.id}: customerId ${data.customerId} not found.`);
        }
        if (data.providerId && !providerIds.has(data.providerId) && !userIds.has(data.providerId)) {
            // Provider might be in users collection with role='provider'
            // But usually providerId matches a doc in providers collection?
            // If providers collection is empty, this will delete all bookings? 
            // BE CAREFUL. 
            // If providerIds is 0, maybe valid providers are in users? 
            // Let's check users for the providerId too.
            if (!userIds.has(data.providerId)) {
                isOrphan = true;
                console.log(`  Orphan Booking ${doc.id}: providerId ${data.providerId} not found.`);
            }
        }

        if (isOrphan) {
            bookingBatch.delete(doc.ref);
            bookingBatchCount++;
            orphanCount++;
        }
    }

    if (bookingBatchCount > 0) await bookingBatch.commit();
    console.log(`Deleted ${orphanCount} orphaned bookings.`);

    console.log('\nDeep cleanup completed.');
}

cleanupData();
