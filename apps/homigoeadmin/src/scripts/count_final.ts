
import admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';
import * as dotenv from 'dotenv';

const envPath = path.resolve(process.cwd(), '.env.local');
if (fs.existsSync(envPath)) dotenv.config({ path: envPath });

const serviceAccountPath = path.resolve(process.cwd(), 'service-account.json');
try {
    if (!admin.apps.length) {
        const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
        admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
            projectId: 'homigoe-2025'
        });
    }
} catch (e) { console.error(e); process.exit(1); }

async function count() {
    const db = admin.firestore();
    const cats = await db.collection('serviceCategories').count().get();
    const svcs = await db.collection('services').count().get();
    const users = await db.collection('users').count().get();
    const bookings = await db.collection('bookings').count().get();

    console.log(`\n📊 VAST QUALITY STATS:`);
    console.log(`   - Categories: ${cats.data().count}`);
    console.log(`   - Services: ${svcs.data().count}`);
    console.log(`   - Users: ${users.data().count}`);
    console.log(`   - Bookings: ${bookings.data().count}`);

    console.log("\n   Sample Services:");
    const snap = await db.collection('services').limit(3).get();
    snap.forEach(d => console.log(`   * ${d.data().name} (${d.data().priceModel || 'fixed'} - ₹${d.data().basePrice})`));
}

count().then(() => process.exit(0));
