import { initAdminOrThrow } from './_init_admin';
import { clearAuthUsers, recursiveDeleteCollection, sleep } from '../utils/firestore_utils';

const { db, auth, projectId } = initAdminOrThrow();

async function fullCleanup() {
    if (process.env.CONFIRM_FULL_WIPE !== '1') {
        console.error("❌ SAFETY CHECK FAIL: You must set CONFIRM_FULL_WIPE=1 to run this script.");
        console.error("   This script will DELETE ALL DATA in the project.");
        process.exit(1);
    }

    console.log(`🚨 STARTING FULL WIPE FOR PROJECT: ${projectId} 🚨`);
    console.log("   Waiting 5 seconds... cancel now if this is a mistake.");
    await sleep(5000);

    try {
        // 1. Clear Auth
        // Pass empty list to delete everyone
        await clearAuthUsers(auth, { emailAllowList: [] });

        // 2. Clear Firestore Collections
        const collections = [
            'users', 'providers', 'customers', 'admins', 'adminProfiles',
            'services', 'categories', 'serviceCategories',
            'bookings', 'jobs', 'chats', 'reviews',
            'promotions', 'config',
            'wallets', 'provider_earnings', 'withdrawals', 'provider_payout_requests',
            'notifications', 'admin_notifications'
        ];

        console.log("🔥 Recursively deleting collections...");
        for (const col of collections) {
            await recursiveDeleteCollection(db, col);
        }

        console.log("✅ FULL WIPE COMPLETE.");

    } catch (error) {
        console.error("❌ Wipe failed:", error);
        process.exit(1);
    }
}

fullCleanup();
