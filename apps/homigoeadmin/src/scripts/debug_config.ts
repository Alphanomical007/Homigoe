
import { initAdminOrThrow } from './_init_admin';

async function checkConfig() {
    const { db } = initAdminOrThrow();
    const doc = await db.collection('config').doc('global').get();
    if (!doc.exists) {
        console.log("❌ config/global does not exist!");
    } else {
        console.log("✅ config/global data:", doc.data());
    }
}

checkConfig().then(() => process.exit(0)).catch(e => { console.error(e); process.exit(1); });
