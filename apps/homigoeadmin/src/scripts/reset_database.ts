import { initAdminOrThrow } from './_init_admin';
import { recursiveDeleteCollection, sleep } from '../utils/firestore_utils';

const { db, projectId } = initAdminOrThrow();

async function resetDatabase() {
    if (process.env.CONFIRM_RESET_DB !== '1') {
        console.error("❌ SAFETY CHECK FAIL: You must set CONFIRM_RESET_DB=1 to run this script.");
        console.error("   This script will reset CORE DATA collections (Users, Services, Bookings).");
        process.exit(1);
    }

    console.log(`⚠️ STARTING DB RESET FOR PROJECT: ${projectId}`);
    await sleep(2000);

    const collectionsToReset = [
        'users', 'providers', 'customers', // We clear valid user docs, but NOT Auth (unless cleanup_db used)
        'services', 'categories', 'serviceCategories',
        'bookings', 'jobs',
        'wallets', 'provider_earnings'
    ];

    try {
        for (const col of collectionsToReset) {
            console.log(`   - Resetting ${col}...`);
            await recursiveDeleteCollection(db, col);
        }
        console.log("✅ DB RESET COMPLETE (Auth users were NOT deleted).");
    } catch (error) {
        console.error("❌ Reset failed:", error);
        process.exit(1);
    }
}

resetDatabase();
