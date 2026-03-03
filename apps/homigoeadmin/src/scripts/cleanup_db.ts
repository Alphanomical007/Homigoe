import { initAdminOrThrow } from './_init_admin';

const { db, auth } = initAdminOrThrow();

/**
 * Legacy cleanup: removes users with '@homigeo.com' (typo) domain.
 * And cleans up empty bookings.
 */
async function cleanup() {
    console.log("🧹 Starting Soft Cleanup (Legacy Data)...");

    try {
        // 1. Auth Cleanup for typo domain
        console.log("   - Scanning Auth for @homigeo.com users...");
        let listUsersResult;
        const uidsToDelete: string[] = [];

        // Simple scan
        do {
            listUsersResult = await auth.listUsers(1000, listUsersResult?.pageToken);
            listUsersResult.users.forEach(u => {
                if (u.email?.endsWith('@homigeo.com')) {
                    uidsToDelete.push(u.uid);
                }
            });
        } while (listUsersResult.pageToken);

        if (uidsToDelete.length > 0) {
            console.log(`     Found ${uidsToDelete.length} legacy users. Deleting...`);
            // Batch delete auth
            // (Max 1000)
            for (let i = 0; i < uidsToDelete.length; i += 1000) {
                await auth.deleteUsers(uidsToDelete.slice(i, i + 1000));
            }

            // Cleanup Firestore for these users
            console.log("     Cleaning up Firestore profiles for deleted users...");
            const batch = db.batch();
            for (const uid of uidsToDelete) {
                batch.delete(db.collection('users').doc(uid));
                batch.delete(db.collection('providers').doc(uid));
                batch.delete(db.collection('customers').doc(uid));
            }
            await batch.commit();
            console.log("     ✅ Legacy users removed.");
        } else {
            console.log("     ✅ No legacy users found.");
        }

        // 2. Booking Cleanup (Empty/Invalid)
        console.log("   - Scanning for invalid bookings...");
        const snapshot = await db.collection('bookings').get();
        let deletedBookings = 0;
        const bBatch = db.batch();

        snapshot.docs.forEach(doc => {
            const d = doc.data();
            // Delete if missing critical fields or is "empty"
            if (!d.serviceId || !d.customerId || !d.providerId) {
                bBatch.delete(doc.ref);
                deletedBookings++;
            }
        });

        if (deletedBookings > 0) {
            await bBatch.commit();
            console.log(`     ✅ Removed ${deletedBookings} invalid bookings.`);
        } else {
            console.log("     ✅ No invalid bookings found.");
        }

    } catch (error) {
        console.error("❌ Cleanup failed:", error);
    }
}

cleanup();
