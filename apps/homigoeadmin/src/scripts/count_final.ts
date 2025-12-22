
import { initAdminOrThrow } from './_init_admin';

const { db, projectId } = initAdminOrThrow();

async function count() {
    console.log(`\n📌 Project: ${projectId}`);

    const serviceCats = await db.collection('serviceCategories').count().get();
    const cats = await db.collection('categories').count().get();
    const svcs = await db.collection('services').count().get();
    const users = await db.collection('users').count().get();
    const bookings = await db.collection('bookings').count().get();

    console.log(`\n📊 VAST QUALITY STATS:`);
    console.log(`   - categories: ${cats.data().count}`);
    console.log(`   - serviceCategories: ${serviceCats.data().count}`);
    console.log(`   - Services: ${svcs.data().count}`);
    console.log(`   - Users: ${users.data().count}`);
    console.log(`   - Bookings: ${bookings.data().count}`);

    console.log("\n   Sample Services:");
    const snap = await db.collection('services').limit(3).get();
    snap.forEach(d => console.log(`   * ${d.data().name} (${d.data().priceModel || 'fixed'} - ₹${d.data().basePrice})`));
}

count().then(() => process.exit(0));
