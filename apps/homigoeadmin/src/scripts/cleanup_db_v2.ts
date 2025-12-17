import admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';
import * as dotenv from 'dotenv';

// --- INIT ---
// Skip dotenv to avoid path issues, rely on direct service account loading
const serviceAccountPath = path.resolve(process.cwd(), 'service-account.json');

try {
    if (!admin.apps.length) {
        // Log to see what path is being used
        console.log('Using service account at:', serviceAccountPath);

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
    console.log('Starting cleanup process...');

    try {
        // 1. Delete users with @homigeo.com (typo domain)
        console.log('\nScanning for users with @homigeo.com...');
        const listUsersResult = await auth.listUsers(1000);

        // Debug logging
        console.log('listUsersResult:', listUsersResult ? 'Object received' : 'null');
        if (listUsersResult && listUsersResult.users) {
            console.log(`Total users found: ${listUsersResult.users.length}`);
        } else {
            console.log('listUsersResult.users is missing/undefined');
            // Initialize to empty array to prevent crash if that was the case
            if (!listUsersResult) (listUsersResult as any) = { users: [] };
            if (!listUsersResult.users) listUsersResult.users = [];
        }

        const usersToDelete = listUsersResult.users.filter(user =>
            user.email && user.email.toLowerCase().includes('@homigeo.com')
        );

        console.log(`Found ${usersToDelete.length} users to delete.`);

        for (const user of usersToDelete) {
            console.log(`Deleting user: ${user.email} (${user.uid})`);

            // Delete from Auth
            await auth.deleteUser(user.uid);

            // Delete from Firestore collections
            await db.collection('users').doc(user.uid).delete();
            await db.collection('providers').doc(user.uid).delete();
            await db.collection('customers').doc(user.uid).delete();
        }

        // 2. Clean up empty/invalid providers
        console.log('\nScanning for empty/invalid providers...');
        const providersSnap = await db.collection('providers').get();
        let deletedProviders = 0;

        for (const doc of providersSnap.docs) {
            const data = doc.data();
            // Check if essential fields are missing or empty
            if (!data.email || !data.name || Object.keys(data).length <= 3) { // Threshold for "empty"
                console.log(`Deleting invalid provider: ${doc.id} (${data.name || 'No Name'})`);
                await doc.ref.delete();
                deletedProviders++;
            }
        }
        console.log(`Deleted ${deletedProviders} invalid providers.`);

        // 3. Clean up empty/invalid bookings
        console.log('\nScanning for empty/invalid bookings...');
        const bookingsSnap = await db.collection('bookings').get();
        let deletedBookings = 0;

        for (const doc of bookingsSnap.docs) {
            const data = doc.data();
            // Check if essential fields are missing
            if (!data.customerId || !data.providerId || !data.serviceId || Object.keys(data).length <= 3) {
                console.log(`Deleting invalid booking: ${doc.id}`);
                await doc.ref.delete();
                deletedBookings++;
            }
        }
        console.log(`Deleted ${deletedBookings} invalid bookings.`);

        console.log('\nCleanup completed successfully!');

    } catch (error) {
        console.error('Error during cleanup:', error);
    }
}

cleanupData();
