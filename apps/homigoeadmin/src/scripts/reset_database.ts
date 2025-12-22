
import { initAdminOrThrow } from './_init_admin';

// This is a destructive operation.
// Set CONFIRM_RESET_DB=1 to proceed.
if (process.env.CONFIRM_RESET_DB !== '1') {
    console.error('❌ Refusing to reset database. Set CONFIRM_RESET_DB=1 to proceed.');
    process.exit(1);
}

const { db, projectId } = initAdminOrThrow();

async function resetDatabase() {
    console.log(`🔥 STARTING DATABASE RESET (Firestore only) - projectId: ${projectId}`);

    const collections = [
        'users',
        'providers',
        'bookings',
        'services',
        'serviceCategories',
        'categories',
        'notifications',
        'admin_notifications',
        'jobs',
        'chats',
        'notificationFeeds',
        'notificationInbox',
        'wallets'
    ];

    let totalDeleted = 0;

    for (const colName of collections) {
        console.log(`Scanning ${colName}...`);
        const snapshot = await db.collection(colName).get();
        if (snapshot.empty) {
            console.log('   - 0 docs found.');
            continue;
        }

        // Firestore batch limit is 500 ops.
        // Delete in chunks to be safe.
        let batch = db.batch();
        let batchCount = 0;

        for (const docSnap of snapshot.docs) {
            batch.delete(docSnap.ref);
            batchCount++;
            totalDeleted++;

            if (batchCount >= 450) {
                await batch.commit();
                console.log(`   - Deleted batch of ${batchCount}`);
                batch = db.batch();
                batchCount = 0;
            }
        }

        if (batchCount > 0) {
            await batch.commit();
            console.log(`   - Deleted final batch of ${batchCount}`);
        }
    }

    console.log(`\n✨ FIRESTORE RESET COMPLETE. Deleted ${totalDeleted} documents.`);
    console.log('Next: run seed with `SEED_MODE=demo npm run seed`');
    process.exit(0);
}

resetDatabase().catch(err => {
    console.error('Reset failed:', err);
    process.exit(1);
});
