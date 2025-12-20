import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { dispatchJob } from '../services/dispatchService';

const db = admin.firestore();

// ----------------------------------------------------------------------------
// Scheduled: checkScheduledJobs
// Frequency: Every 15 minutes
// Goal: Find bookings that are 'PENDING' w/ scheduledDate in the next hour 
//       and have NOT yet started dispatching. trigger dispatch for them.
// ----------------------------------------------------------------------------
export const checkScheduledJobs = functions.pubsub.schedule('every 15 minutes').onRun(async (context) => {
    console.log('Running checkScheduledJobs...');

    const now = new Date();
    const oneHourFromNow = new Date(now.getTime() + 60 * 60 * 1000); // +1 hour

    try {
        // Query for bookings:
        // 1. Status is dispatchable (e.g. 'pending')
        // 2. scheduledDate is in the future but less than 1 hour away
        // 3. Not already dispatched (check dispatch_metadata or candidates)

        // Note: Firestore inequalities filter on one field. 
        // We'll filter by scheduledDate <= oneHourFromNow.
        // We also need scheduledDate > now (roughly).

        const bookingsSnapshot = await db.collection('bookings')
            .where('status', 'in', ['pending', 'PENDING', 'SEARCHING'])
            .where('scheduledDate', '<=', admin.firestore.Timestamp.fromDate(oneHourFromNow))
            .get();

        const promises: Promise<void>[] = [];

        bookingsSnapshot.forEach(doc => {
            const data = doc.data();

            // Client-side filtering for complex checks
            // 1. Ensure it's not in the past (unless we missed it, in which case dispatch ASAP?)
            //    Let's assume we dispatch anything overdue as well if it's still pending.

            // 2. Check if already dispatched
            if (data.dispatch_metadata?.total_candidates > 0) {
                // Already processed
                return;
            }

            console.log(`Found scheduled job ready for dispatch: ${doc.id}`);
            promises.push(dispatchJob(doc.id, data, doc.ref));
        });

        await Promise.all(promises);
        console.log(`Processed ${promises.length} scheduled jobs.`);

    } catch (error) {
        console.error('Error in checkScheduledJobs:', error);
    }
});
