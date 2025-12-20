import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

import { dispatchJob } from '../services/dispatchService';

// ----------------------------------------------------------------------------
// Triggered when a Booking is created or updated
// Used to manage the "Job Circulation" lifecycle (Searching -> Pending -> Assigned)
export const onBookingCreated = functions.firestore
    .document('bookings/{bookingId}')
    .onWrite(async (change, context) => {
        const bookingId = context.params.bookingId;
        const afterData = change.after.exists ? change.after.data() : null;
        const beforeData = change.before.exists ? change.before.data() : null;

        if (!afterData) {
            // Document deleted
            return;
        }

        const orderData = afterData;

        // Check if status is a "dispatchable" state.
        // We support 'SEARCHING', 'PENDING' (app default after payment), 'pending'.
        const dispatchableStatuses = ['SEARCHING', 'PENDING', 'pending'];
        if (!dispatchableStatuses.includes(orderData.status)) {
            // Not ready for dispatch
            return;
        }

        // Avoid re-triggering if already dispatching
        const wasDispatchable = beforeData && dispatchableStatuses.includes(beforeData.status);

        // If it was already dispatchable and we have candidates, skipping
        if (wasDispatchable && orderData.dispatch_metadata?.total_candidates > 0) {
            console.log(`Booking ${bookingId} already dispatching/has candidates, skipping.`);
            return;
        }

        // Ensure necessary data exists
        if (!orderData.serviceId || !orderData.location) {
            console.log(`Booking ${bookingId} missing basic data (serviceId/location), skipping dispatch.`);
            return;
        }

        // --- NEW: Scheduled Jobs Check ---
        // If scheduledDate is > 60 mins in the future, DO NOT Dispatch yet.
        // It will be picked up by the Cron job.
        if (orderData.scheduledDate) {
            const scheduledTime = orderData.scheduledDate.toDate();
            const now = new Date();
            const diffInMinutes = (scheduledTime.getTime() - now.getTime()) / 60000;

            if (diffInMinutes > 60) {
                console.log(`Booking ${bookingId} is scheduled for ${scheduledTime.toISOString()} (${diffInMinutes.toFixed(0)} mins away). Queueing for later.`);
                return;
            }
        }

        console.log(`Starting immediate dispatch for Booking: ${bookingId}, Service: ${orderData.serviceId}`);

        try {
            await dispatchJob(bookingId, orderData, change.after.ref);
        } catch (error) {
            console.error("Error in onBookingCreated dispatch:", error);
        }
    });

// ----------------------------------------------------------------------------
// Callable: acceptOrder (Transaction)
// ----------------------------------------------------------------------------

export const acceptOrder = functions.https.onCall(async (data, context) => {
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'User must be logged in.');
    }

    const uid = context.auth.uid;
    const { bookingId, orderId } = data;
    const targetId = bookingId || orderId; // Handle both

    if (!targetId) {
        throw new functions.https.HttpsError('invalid-argument', 'bookingId is required.');
    }

    const bookingRef = db.collection('bookings').doc(targetId);

    return db.runTransaction(async (t) => {
        const bookingDoc = await t.get(bookingRef);
        if (!bookingDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'Booking not found.');
        }

        const bookingData = bookingDoc.data()!;

        // 1. Check Status
        if (bookingData.status !== 'SEARCHING' && bookingData.status !== 'PENDING' && bookingData.status !== 'pending') {
            throw new functions.https.HttpsError('failed-precondition', 'Booking is no longer available.');
        }

        // 2. Check Offer
        const offerRef = bookingRef.collection('job_offers').doc(uid);
        const offerDoc = await t.get(offerRef);

        if (!offerDoc.exists) {
            throw new functions.https.HttpsError('permission-denied', 'You were not offered this job.');
        }

        // 3. Assign
        t.update(bookingRef, {
            status: 'confirmed', // 'confirmed' matches Provider App expectation
            providerId: uid,
            acceptedAt: admin.firestore.FieldValue.serverTimestamp(),
            // Clear metadata? Or keep for history
        });

        // Update Offer Status
        t.update(offerRef, {
            status: 'ACCEPTED',
            acceptedAt: admin.firestore.FieldValue.serverTimestamp()
        });

        // Optional: Expire other offers? 
        // Usually handled by a cleanup trigger or just ignored by UI since Order status != SEARCHING.

        return { success: true, message: 'Booking accepted successfully.' };
    });
});
