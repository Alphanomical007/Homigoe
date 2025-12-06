const admin = require('firebase-admin');

admin.initializeApp({
    projectId: 'homigoe-admin',
    databaseURL: 'http://localhost:9000?ns=homigoe-admin'
});

process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
const db = admin.firestore();

async function verifyCollections() {
    try {
        console.log('\n📊 Final Firestore Collections:\n');

        const collections = await db.listCollections();

        for (const col of collections) {
            const snapshot = await col.get();
            const count = snapshot.size;
            console.log(`  ✓ ${col.id}: ${count} documents`);
        }

        console.log('\n✅ Verification Complete!\n');
        process.exit(0);
    } catch (error) {
        console.error('Error:', error.message);
        process.exit(1);
    }
}

verifyCollections();