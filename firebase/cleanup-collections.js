const admin = require('firebase-admin');
const path = require('path');

// Initialize Firebase Admin
admin.initializeApp({
    projectId: 'homigo-test',
    databaseURL: 'http://localhost:9000?ns=homigo-test'
});

// Point to local emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';

const db = admin.firestore();

async function deleteCollection(collectionName) {
    console.log(`\n🗑️  Deleting collection: ${collectionName}`);

    try {
        const snapshot = await db.collection(collectionName).get();
        const docCount = snapshot.size;

        if (docCount === 0) {
            console.log(`   ℹ️  Collection is empty, skipping`);
            return;
        }

        const batch = db.batch();
        let count = 0;

        snapshot.docs.forEach((doc) => {
            batch.delete(doc.ref);
            count++;
        });

        await batch.commit();
        console.log(`   ✅ Deleted ${count} documents from ${collectionName}`);

    } catch (error) {
        console.error(`   ❌ Error deleting ${collectionName}:`, error.message);
    }
}

async function cleanup() {
    console.log('🚀 Starting Firestore Cleanup...\n');
    console.log('This script will:');
    console.log('  1. Delete the "bookings" collection (redundant with "orders")');
    console.log('  2. Delete the "providers" collection (use "users" with role="provider")');
    console.log('  3. Delete the "admins" collection (not needed)\n');

    // Delete redundant collections
    await deleteCollection('bookings');
    await deleteCollection('providers');
    await deleteCollection('admins');

    console.log('\n✅ Cleanup Complete!\n');
    console.log('Remaining Collections:');
    console.log('  • users (customers + providers unified)');
    console.log('  • services (linked to providers)');
    console.log('  • orders (bookings data)');
    console.log('  • disputes (issues linked to bookings)');
    console.log('  • reviews (ratings/reviews)\n');

    process.exit(0);
}

cleanup().catch(error => {
    console.error('❌ Cleanup failed:', error);
    process.exit(1);
});