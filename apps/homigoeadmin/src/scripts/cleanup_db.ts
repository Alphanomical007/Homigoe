import admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';
import * as dotenv from 'dotenv';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';

// --- INIT ---
const envPath = path.resolve(process.cwd(), '.env.local');
if (fs.existsSync(envPath)) dotenv.config({ path: envPath });

const serviceAccountPath = path.resolve(process.cwd(), 'service-account.json');
try {
    if (!admin.apps.length) {
        if (!fs.existsSync(serviceAccountPath)) {
            console.error(`❌ Service account file not found at: ${serviceAccountPath}`);
            console.error("Please download it from Firebase Console -> Project Settings -> Service Accounts");
            process.exit(1);
        }
        const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
        admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
            projectId: 'homigoe-2025' // Explicitly set project ID
        });
        console.log("✅ Admin Initialized");
    }
} catch (e) {
    console.error("Init Error:", e);
    process.exit(1);
}

const db = getFirestore();
const auth = getAuth();

async function cleanupData() {
    console.log("🧹 Starting Cleanup...");

    // 1. DELETE LEGACY USERS (@homigeo.com)
    console.log("\n--- Checking for Legacy Users (@homigeo.com) ---");
    let nextPageToken;
    const legacyUsers: string[] = [];
    let usersChecked = 0;

    do {
        const result = await auth.listUsers(1000, nextPageToken);
        result.users.forEach((user) => {
            usersChecked++;
            if (user.email && user.email.includes('@homigeo.com')) {
                legacyUsers.push(user.uid);
                console.log(`FOUND Legacy Auth User: ${user.email} (${user.uid})`);
            }
        });
        nextPageToken = result.pageToken;
    } while (nextPageToken);

    console.log(`> Scanned ${usersChecked} auth users.`);

    if (legacyUsers.length > 0) {
        console.log(`> Deleting ${legacyUsers.length} legacy users from Auth...`);
        const batchDelete = await auth.deleteUsers(legacyUsers);
        console.log(`✅ Deleted ${batchDelete.successCount} users.`);
        if (batchDelete.failureCount > 0) {
            console.error(`❌ Failed to delete ${batchDelete.failureCount} users.`, batchDelete.errors);
        }
    } else {
        console.log("> No legacy Auth users found.");
    }

    // 1b. Delete from Firestore 'users' and 'providers' and 'customers'
    const collections = ['users', 'providers', 'customers'];
    for (const colName of collections) {
        console.log(`\n--- Cleaning up Firestore Collection: ${colName} ---`);
        const snapshot = await db.collection(colName).get();
        let deletedCount = 0;
        const batch = db.batch();
        let batchCount = 0;

        snapshot.docs.forEach((doc) => {
            const data = doc.data();
            if (data.email && data.email.includes('@homigeo.com')) {
                console.log(`Marking delete for doc: ${doc.id} (${data.email})`);
                batch.delete(doc.ref);
                batchCount++;
                deletedCount++;
            }
        });

        if (batchCount > 0) {
            await batch.commit();
            console.log(`✅ Deleted ${deletedCount} docs from ${colName}.`);
        } else {
            console.log(`> No legacy docs found in ${colName}.`);
        }
    }


    // 2. DELETE EMPTY BOOKINGS
    console.log("\n--- Checking for Empty/Invalid Bookings ---");
    const bookingsSnapshot = await db.collection('bookings').get();
    const bookingBatch = db.batch();
    let bookingDeleteCount = 0;
    let bookingBatchCount = 0;

    bookingsSnapshot.docs.forEach((doc) => {
        const data = doc.data();
        const keys = Object.keys(data);

        // Criteria for "Empty"
        const isBasicallyEmpty = keys.length <= 1; // Just 'id' or nothing
        const missingCriticalFields = !data.serviceName && !data.price && !data.categoryId;
        const isBlankFolder = keys.length === 0;

        if (isBasicallyEmpty || missingCriticalFields || isBlankFolder) {
            console.log(`Found INVALID booking: ${doc.id} (Keys: ${keys.length})`);
            bookingBatch.delete(doc.ref);
            bookingDeleteCount++;
            bookingBatchCount++;
        }
    });

    if (bookingBatchCount > 0) {
        await bookingBatch.commit();
        console.log(`✅ Deleted ${bookingDeleteCount} empty/invalid bookings.`);
    } else {
        console.log("> No empty bookings found.");
    }

    console.log("\n✨ Cleanup Complete!");
}

cleanupData()
    .then(() => process.exit(0))
    .catch((err) => {
        console.error("Cleanup Failed:", err);
        process.exit(1);
    });
