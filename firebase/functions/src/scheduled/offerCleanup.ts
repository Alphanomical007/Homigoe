import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

// ----------------------------------------------------------------------------
// Scheduled: checkExpiredOffers
// ----------------------------------------------------------------------------
// Runs every 2 minutes and automatically expires stale PENDING job offers
// whose expiresAt has passed.
export const checkExpiredOffers = functions.pubsub
  .schedule('every 2 minutes')
  .onRun(async (_context) => {
    const now = admin.firestore.Timestamp.now();
    const staleCutoff = admin.firestore.Timestamp.fromMillis(now.toMillis() - 10 * 60 * 1000);

    const expiredByTtlSnapshot = await db
      .collectionGroup('job_offers')
      .where('status', '==', 'PENDING')
      .where('expiresAt', '<=', now)
      .limit(200)
      .get();

    const stalePendingSnapshot = await db
      .collectionGroup('job_offers')
      .where('status', '==', 'PENDING')
      .where('createdAt', '<=', staleCutoff)
      .limit(200)
      .get();

    const offersToExpire = new Map<string, FirebaseFirestore.QueryDocumentSnapshot<FirebaseFirestore.DocumentData>>();
    for (const doc of expiredByTtlSnapshot.docs) {
      offersToExpire.set(doc.ref.path, doc);
    }
    for (const doc of stalePendingSnapshot.docs) {
      offersToExpire.set(doc.ref.path, doc);
    }

    if (offersToExpire.size === 0) {
      console.log('No expired PENDING job offers found.');
      return null;
    }

    const batch = db.batch();
    for (const offerDoc of offersToExpire.values()) {
      batch.set(
        offerDoc.ref,
        {
          status: 'EXPIRED',
          expiredAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          expiredReason: 'ttl_elapsed',
        },
        { merge: true },
      );
    }

    await batch.commit();
    console.log(`Expired ${offersToExpire.size} stale offers.`);
    return null;
  });
