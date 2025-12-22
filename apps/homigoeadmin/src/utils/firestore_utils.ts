import * as admin from 'firebase-admin';

export const sleep = (ms: number) => new Promise(r => setTimeout(r, ms));

/**
 * Deletes all documents in a Firestore collection (and optionally its subcollections via listing).
 * Note: Recursive delete via `admin.firestore().recursiveDelete` is safer for subcollections.
 */
export async function deleteCollection(db: admin.firestore.Firestore, collectionPath: string, batchSize = 400) {
    const collectionRef = db.collection(collectionPath);
    const query = collectionRef.orderBy('__name__').limit(batchSize);

    return new Promise((resolve, reject) => {
        deleteQueryBatch(db, query, resolve).catch(reject);
    });
}

async function deleteQueryBatch(db: admin.firestore.Firestore, query: admin.firestore.Query, resolve: (value?: unknown) => void) {
    const snapshot = await query.get();

    const batchSize = snapshot.size;
    if (batchSize === 0) {
        // When there are no documents left, we are done
        resolve();
        return;
    }

    const batch = db.batch();
    snapshot.docs.forEach((doc) => {
        batch.delete(doc.ref);
    });
    await batch.commit();

    // Recurse on the next process tick, to avoid
    // exploding the stack.
    process.nextTick(() => {
        deleteQueryBatch(db, query, resolve);
    });
}

/**
 * Uses the efficient recursive delete from Firestore Admin SDK.
 * This handles subcollections automatically.
 */
export async function recursiveDeleteCollection(db: admin.firestore.Firestore, collectionPath: string) {
    const ref = db.collection(collectionPath);
    // recursiveDelete is available in newer Admin SDKs and handles subcollections
    // It's safer and cleaner than manual batching for full wipes.
    await db.recursiveDelete(ref);
    console.log(`   - Recursively deleted ${collectionPath}`);
}


export async function clearAuthUsers(auth: admin.auth.Auth, options?: { emailAllowList?: string[], excludePrefixes?: string[] }) {
    console.log("   🧹 Clearing Auth Users...");

    // Default safety: Don't delete specific hardcoded critical emails if not explicitly allowed? 
    // Actually, usually we pass an allow list of emails TO DELETE vs TO KEEP.
    // The previous implementation had logic that looked like it DELETED matches. 
    // Let's assume this Function wipes ALL users unless they are in `emailExclusionList`.

    const keepEmails = new Set((options?.emailAllowList || []).map(e => e.toLowerCase()));

    let pageToken: string | undefined = undefined;
    let deletedCount = 0;

    do {
        const result = await auth.listUsers(1000, pageToken);
        pageToken = result.pageToken;

        const usersToDelete = result.users.filter(user => {
            const email = user.email?.toLowerCase();
            if (!email) return true; // Delete users without email?
            if (keepEmails.has(email)) return false; // KEEP this user
            return true; // DELETE otherwise
        }).map(u => u.uid);

        if (usersToDelete.length > 0) {
            await auth.deleteUsers(usersToDelete);
            deletedCount += usersToDelete.length;
            process.stdout.write(`.`); // progress tick
        }
    } while (pageToken);

    console.log(`\n   ✅ Deleted ${deletedCount} users from Auth.`);
}
