
import { initAdminOrThrow } from './_init_admin';
import { Timestamp } from 'firebase-admin/firestore';

async function forceChristmas() {
    const { db } = initAdminOrThrow();

    const seasonalConfig = { themeMode: 'christmas', snowEnabled: true };

    console.log("🎅 Forcing Christmas Theme...");

    // 1. Update Global Config (for Customer App)
    await db.collection('config').doc('global').set({
        ...seasonalConfig,
        maintenanceMode: false,
        updatedAt: Timestamp.now()
    }, { merge: true });
    console.log("   ✅ Updated config/global");

    // 2. Update Admin Settings (for Admin UI sync)
    // We used merge: true so we don't wipe other settings
    await db.collection('settings').doc('system').set({
        seasonal: seasonalConfig
    }, { merge: true });
    console.log("   ✅ Updated settings/system");
}

forceChristmas().then(() => {
    console.log("✅ Theme updated. Please check the app.");
    process.exit(0);
}).catch(e => { console.error(e); process.exit(1); });
