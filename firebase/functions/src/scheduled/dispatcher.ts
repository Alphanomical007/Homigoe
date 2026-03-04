import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

// ----------------------------------------------------------------------------
// Scheduled: checkStaleOrders (Wave 2+ Dispatch)
// ----------------------------------------------------------------------------
// Runs every 1 minute
export const checkStaleOrders = functions.pubsub.schedule('every 1 minutes').onRun(async (context) => {
    const now = admin.firestore.Timestamp.now();

    // Query Orders that are searching AND time for next wave has passed
    const stallsQuery = db.collection('bookings')
        .where('status', 'in', ['SEARCHING', 'PENDING', 'pending']) // Cover both potential statuses
        .where('dispatch_metadata.next_wave_at', '<=', now)
        .limit(20); // Process in chunks to avoid timeout

    const snapshot = await stallsQuery.get();

    if (snapshot.empty) {
        return null;
    }

    console.log(`Found ${snapshot.size} stale bookings for Wave expansion.`);

    const batch = db.batch();
    let processedCount = 0;

    for (const doc of snapshot.docs) {
        const data = doc.data();
        const metadata = data.dispatch_metadata;

        if (!metadata || !metadata.tier_2_candidates) continue;

        const candidates: string[] = metadata.tier_2_candidates;

        if (candidates.length === 0) {
            // No more candidates.
            // Option: Mark as NO_PROVIDERS_FOUND or keep waiting?
            // If we have exhausted all waves, maybe perform "Broadcast"?
            // For now, let's just nullify next_wave_at to stop polling.
            batch.update(doc.ref, {
                'dispatch_metadata.next_wave_at': null,
                // 'status': 'NO_PROVIDERS_FOUND' // Maybe manual specific timeout logic separate?
            });
            continue;
        }

        // Dispatch Wave 2 (All remaining? Or batches of 10?)
        // Let's do batches of 10 if list is huge.
        const waveSize = 10;
        const nextBatch = candidates.slice(0, waveSize);
        const remaining = candidates.slice(waveSize);

        // Create offers
        for (const providerId of nextBatch) {
            const offerRef = doc.ref.collection('job_offers').doc(providerId);
            batch.set(offerRef, {
                providerId: providerId,
                status: 'PENDING',
                wave: (metadata.current_wave || 1) + 1,
                createdAt: admin.firestore.FieldValue.serverTimestamp(),
                expiresAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 60000)),
            });

            // Trigger Notification
            const notificationRef = db.collection('notifications').doc();
            batch.set(notificationRef, {
                userId: providerId,
                targetCollection: 'providers',
                title: 'New Job Offer',
                body: 'A new job matching your profile is available nearby.',
                data: {
                    type: 'job_offer',
                    // We don't have orderId easily in this loop context? 
                    // Ah, doc.id is orderId.
                    bookingId: doc.id,
                    orderId: doc.id,
                },
                isRead: false,
                createdAt: admin.firestore.FieldValue.serverTimestamp(),
            });
        }

        // Update Order
        batch.update(doc.ref, {
            'dispatch_metadata.current_wave': admin.firestore.FieldValue.increment(1),
            'dispatch_metadata.tier_2_candidates': remaining,
            // If we have more remaining, set next wave time. Else null.
            'dispatch_metadata.next_wave_at': remaining.length > 0
                ? admin.firestore.Timestamp.fromMillis(Date.now() + 60000)
                : null
        });

        processedCount++;
    }

    if (processedCount > 0) {
        await batch.commit();
        console.log(`Expanded waves for ${processedCount} orders.`);
    }

    return null;
});
