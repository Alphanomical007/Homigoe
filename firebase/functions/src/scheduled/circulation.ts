import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { continueDispatch } from '../services/dispatchService';

const db = admin.firestore();

// ----------------------------------------------------------------------------
// Cron: processJobCirculation
// Runs every 1 minute to check for stalled jobs and trigger the next wave.
// ----------------------------------------------------------------------------
export const processJobCirculation = functions.pubsub
    .schedule('every 1 minutes')
    .onRun(async (context) => {
        const now = admin.firestore.Timestamp.now();

        // Query for bookings that are SEARCHING and have a passed next_wave_at
        const snapshot = await db.collection('bookings')
            .where('status', 'in', ['SEARCHING', 'pending', 'PENDING']) // Handle case variations
            .where('dispatch_metadata.next_wave_at', '<=', now)
            .get();

        if (snapshot.empty) {
            console.log('No jobs needing circulation update.');
            return null;
        }

        console.log(`Found ${snapshot.size} jobs needing circulation update.`);

        const promises = snapshot.docs.map(async (doc) => {
            const data = doc.data();
            try {
                await continueDispatch(doc.id, data, doc.ref);
            } catch (error) {
                console.error(`Error processing circulation for ${doc.id}:`, error);
            }
        });

        await Promise.all(promises);
        return null;
    });
