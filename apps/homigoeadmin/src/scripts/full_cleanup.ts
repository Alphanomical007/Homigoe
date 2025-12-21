
import admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';

// Initialize Admin SDK
const serviceAccountPath = path.resolve(process.cwd(), 'service-account.json');
try {
    const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
    admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        projectId: 'homigoe-2025'
    });
} catch (e) {
    console.error("Failed to load service account. Ensure 'service-account.json' is in the root.", e);
    process.exit(1);
}

const db = admin.firestore();
const auth = admin.auth();

async function deleteCollection(collectionPath: string, batchSize: number) {
    const collectionRef = db.collection(collectionPath);
    const query = collectionRef.orderBy('__name__').limit(batchSize);

    return new Promise((resolve, reject) => {
        deleteQueryBatch(db, query, resolve).catch(reject);
    });
}

async function deleteQueryBatch(
    db: FirebaseFirestore.Firestore,
    query: FirebaseFirestore.Query,
    resolve: () => void
) {
    const snapshot = await query.get();

    const batchSize = snapshot.size;
    if (batchSize === 0) {
        resolve();
        return;
    }

    const batch = db.batch();
    snapshot.docs.forEach((doc) => {
        batch.delete(doc.ref);
    });
    await batch.commit();

    process.nextTick(() => {
        deleteQueryBatch(db, query, resolve);
    });
}

async function clearData() {
    console.log('🔥 Starting FINAL RETRY System Wipe (Auth + Database)...');

    // 1. Delete ALL Auth Users
    console.log('\n🧹 Clearing Authentication Users...');
    let nextPageToken;
    let deletedCount = 0;
    try {
        do {
            const listUsersResult = await auth.listUsers(1000, nextPageToken);
            const userIds = listUsersResult.users.map((user) => user.uid);

            if (userIds.length > 0) {
                await auth.deleteUsers(userIds);
                deletedCount += userIds.length;
                console.log(`   - Deleted ${userIds.length} users...`);
            }

            nextPageToken = listUsersResult.pageToken;
        } while (nextPageToken);
        console.log(`✅ Successfully deleted ${deletedCount} Auth Users.`);
    } catch (error) {
        console.error('❌ Error deleting Auth users (API might still be propagating?):', error);
    }

    // 2. Delete ALL Firestore Collections
    console.log('\n🧹 Clearing Firestore Collections...');
    const collections = [
        'users', 'providers', 'provider_onboarding', 'services', 'serviceCategories',
        'bookings', 'jobs', 'notifications', 'admin_notifications', 'notificationInbox',
        'notificationFeeds', 'reviews', 'chats', 'wallets', 'transactions',
        'disputes', 'refundRequests', 'adminProfiles', 'meta'
    ];

    for (const collection of collections) {
        console.log(`   - Deleting ${collection}...`);
        await deleteCollection(collection, 100);
    }

    // 3. Subcollections (Simplified for speed)
    console.log('\n🧹 Cleaning Subcollections...');
    try {
        const chats = await db.collection('chats').listDocuments();
        for (const chat of chats) await deleteCollection(`chats/${chat.id}/messages`, 50);
    } catch (e) { }

    console.log('✅ System Wipe Complete.');
}

clearData()
    .then(() => process.exit(0))
    .catch((error) => {
        console.error('Fatal Error:', error);
        process.exit(1);
    });
