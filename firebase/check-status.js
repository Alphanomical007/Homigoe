const admin = require('firebase-admin');

admin.initializeApp({
    projectId: 'homigo-test',
    databaseURL: 'http://localhost:9000?ns=homigo-test'
});

process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
const db = admin.firestore();

async function checkCollections() {
    try {
        console.log('\n📊 Final Firestore State:\n');

        const collections = ['users', 'services', 'orders', 'disputes', 'bookings', 'providers', 'reviews'];
        let total = 0;

        for (const colName of collections) {
            const col = db.collection(colName);
            const snapshot = await col.get();
            const count = snapshot.size;
            total += count;

            if (count > 0) {
                console.log(`  ✓ ${colName}: ${count} documents`);
            } else {
                console.log(`  - ${colName}: ${count} documents (empty)`);
            }
        }

        console.log(`\n✅ Total: ${total} documents\n`);

        // Verify no bookings collection exists
        const bookingsCol = await db.collection('bookings').get();
        if (bookingsCol.size === 0) {
            console.log('✓ Bookings collection: REMOVED (using orders instead)');
        }

        // Verify no providers collection exists  
        const providersCol = await db.collection('providers').get();
        if (providersCol.size === 0) {
            console.log('✓ Providers collection: REMOVED (using users with role=provider)');
        }

        console.log('\n✅ Cleanup Verification Complete!\n');
        process.exit(0);
    } catch (error) {
        console.error('Error:', error.message);
        process.exit(1);
    }
}

checkCollections();