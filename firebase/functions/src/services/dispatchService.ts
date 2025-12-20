import * as admin from 'firebase-admin';

// --- Types ---
interface AdminGeoPoint {
    latitude: number;
    longitude: number;
}

const db = admin.firestore();

// --- Helpers ---

// Calculate distance between two points in km
function getDistance(loc1: AdminGeoPoint, loc2: AdminGeoPoint): number {
    const R = 6371; // Radius of the earth in km
    const dLat = deg2rad(loc2.latitude - loc1.latitude);
    const dLon = deg2rad(loc2.longitude - loc1.longitude);
    const a =
        Math.sin(dLat / 2) * Math.sin(dLat / 2) +
        Math.cos(deg2rad(loc1.latitude)) * Math.cos(deg2rad(loc2.latitude)) *
        Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
}

function deg2rad(deg: number): number {
    return deg * (Math.PI / 180);
}

// Calculate score based on provider data and distance
function calculateScore(providerData: any, distance: number): number {
    const rating = providerData.rating || 4.5;
    // Use Experience (completed jobs) instead of Acceptance Rate (which is missing)
    // Cap experience at 50 jobs for max score (1.0)
    const experience = providerData.stats?.completedJobs || 0;
    const experienceScore = Math.min(experience, 50) / 50;

    const proximityScore = Math.max(0, 1 - (distance / 20)); // 0 at 20km

    // Weighted Score: Rating (40%), Experience (30%), Proximity (30%)
    return ((rating / 5) * 0.4) + (experienceScore * 0.3) + (proximityScore * 0.3);
}

/**
 * Dispatches a job to eligible providers in waves.
 * @param bookingId The ID of the booking to dispatch.
 * @param bookingData The booking data including location, serviceId, etc.
 * @param bookingRef The document reference for the booking.
 */
export async function dispatchJob(bookingId: string, bookingData: any, bookingRef: FirebaseFirestore.DocumentReference) {
    console.log(`Starting dispatch service for Booking: ${bookingId}`);

    const location = bookingData.location;
    const serviceId = bookingData.serviceId;

    if (!location || !serviceId) {
        console.log(`Booking ${bookingId} missing data for dispatch.`);
        return;
    }

    const serviceCategory = bookingData.serviceCategory;

    // 1. Find Candidates
    let providersQuery = db.collection('providers')
        .where('isOnline', '==', true)
        .where('isVerified', '==', true);

    if (serviceCategory) {
        providersQuery = providersQuery.where('serviceCategories', 'array-contains', serviceCategory);
    } else {
        console.warn(`Booking ${bookingId} missing serviceCategory. Dispatching to ALL verified providers (fallback).`);
    }

    const snapshot = await providersQuery.get();

    const candidates: { id: string; score: number; distance: number }[] = [];
    const MAX_RADIUS_KM = 15; // Reduced from 20km for tighter density

    snapshot.forEach(doc => {
        const pData = doc.data();

        // Check Distance
        let pLat, pLng;
        if (pData.location) {
            pLat = pData.location.latitude;
            pLng = pData.location.longitude;
        } else if (pData.address?.gps) {
            pLat = pData.address.gps.latitude;
            pLng = pData.address.gps.longitude;
        }

        if (pLat && pLng) {
            const providerLoc = { latitude: pLat, longitude: pLng };
            const dist = getDistance(location, providerLoc);

            if (dist <= MAX_RADIUS_KM) {
                const score = calculateScore(pData, dist);
                candidates.push({ id: doc.id, score, distance: dist });
            }
        }
    });

    if (candidates.length === 0) {
        console.log(`No active matches found for Booking ${bookingId}`);
        return;
    }

    // Rank Candidates
    candidates.sort((a, b) => b.score - a.score);

    console.log(`Found ${candidates.length} candidates for Booking ${bookingId}.`);

    // 2. Dispatch Logic (Wave 1: Top 5)
    const wave1Count = 5;
    const wave1 = candidates.slice(0, wave1Count);
    const remaining = candidates.slice(wave1Count);

    const batch = db.batch();

    for (const candidate of wave1) {
        const offerRef = bookingRef.collection('job_offers').doc(candidate.id);
        batch.set(offerRef, {
            providerId: candidate.id,
            score: candidate.score,
            status: 'PENDING',
            expiresAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 60000)), // 60s
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Trigger Notification
        const notificationRef = db.collection('notifications').doc();
        batch.set(notificationRef, {
            userId: candidate.id,
            targetCollection: 'providers',
            title: 'New Job Offer',
            body: 'A new job matching your profile is available nearby.',
            data: {
                type: 'job_offer',
                bookingId: bookingId,
                orderId: bookingId,
                serviceId: serviceId,
            },
            isRead: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
    }

    // Update Order Metadata
    batch.update(bookingRef, {
        'dispatch_metadata': {
            'current_wave': 1,
            'total_candidates': candidates.length,
            'tier_2_candidates': remaining.map(c => c.id),
            'next_wave_at': remaining.length > 0
                ? admin.firestore.Timestamp.fromMillis(Date.now() + 60000)
                : null
        }
    });

    await batch.commit();
    console.log(`Dispatched Wave 1 to ${wave1.length} providers for Booking ${bookingId}`);
}

/**
 * Continues the dispatch process for a booking (Wave 2+).
 * @param bookingId The ID of the booking.
 * @param bookingData The current booking data.
 * @param bookingRef The document reference for the booking.
 */
export async function continueDispatch(bookingId: string, bookingData: any, bookingRef: FirebaseFirestore.DocumentReference) {
    console.log(`Continuing dispatch for Booking: ${bookingId}`);

    const metadata = bookingData.dispatch_metadata;
    if (!metadata || !metadata.tier_2_candidates || metadata.tier_2_candidates.length === 0) {
        console.log(`No more candidates for Booking ${bookingId}. Marking as UNFULFILLED.`);
        // Optional: Mark as UNFULFILLED or expand radius (Phase 4 escalation)
        return;
    }

    const tier2Ids = metadata.tier_2_candidates as string[];
    const nextWave = tier2Ids.slice(0, 10); // Take next 10
    const remaining = tier2Ids.slice(10);

    console.log(`Dispatching Wave 2 to ${nextWave.length} providers.`);

    const batch = db.batch();
    const serviceId = bookingData.serviceId;

    for (const providerId of nextWave) {
        const offerRef = bookingRef.collection('job_offers').doc(providerId);
        batch.set(offerRef, {
            providerId: providerId,
            score: 0, // Score matters less in Wave 2, effectively FIFO
            status: 'PENDING',
            expiresAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 60000)), // 60s
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Trigger Notification
        const notificationRef = db.collection('notifications').doc();
        batch.set(notificationRef, {
            userId: providerId,
            targetCollection: 'providers',
            title: 'New Job Offer',
            body: 'A job is available nearby (Wave 2).',
            data: {
                type: 'job_offer',
                bookingId: bookingId,
                orderId: bookingId, // Legacy support
                serviceId: serviceId,
            },
            isRead: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
    }

    // Update Metadata
    batch.update(bookingRef, {
        'dispatch_metadata.current_wave': metadata.current_wave + 1,
        'dispatch_metadata.tier_2_candidates': remaining, // Remove used
        'dispatch_metadata.next_wave_at': remaining.length > 0
            ? admin.firestore.Timestamp.fromMillis(Date.now() + 60000)
            : null // No more waves
    });

    await batch.commit();
    console.log(`Dispatched Wave ${metadata.current_wave + 1} for Booking ${bookingId}`);
}
