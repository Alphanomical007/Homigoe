import * as admin from 'firebase-admin';
import * as ngeohash from 'ngeohash';
import * as path from 'path';

// CONFIGURATION
const SERVICE_ACCOUNT_PATH = process.env.SERVICE_ACCOUNT_KEY || '../service-account.json'; // Adjust if needed
const COLLECTION_NAME = 'providers';
const PRECISION = 7; // ~150 meters

async function backfillGeohashes() {
    // Initialize Firebase Admin
    try {
        // Try standard application default credentials first
        admin.initializeApp();
        console.log('Initialized with Application Default Credentials');
    } catch (e) {
        try {
            // Fallback to service account file if provided/found
            const serviceAccount = require(path.resolve(__dirname, SERVICE_ACCOUNT_PATH));
            admin.initializeApp({
                credential: admin.credential.cert(serviceAccount)
            });
            console.log(`Initialized with service account: ${SERVICE_ACCOUNT_PATH}`);
        } catch (err) {
            console.error('Failed to initialize Firebase Admin. Please set GOOGLE_APPLICATION_CREDENTIALS or provide a service-account.json in the scripts folder.');
            process.exit(1);
        }
    }

    const db = admin.firestore();
    console.log(`Fetching ${COLLECTION_NAME}...`);

    const snapshot = await db.collection(COLLECTION_NAME).get();
    if (snapshot.empty) {
        console.log('No providers found.');
        return;
    }

    console.log(`Found ${snapshot.size} providers. processing...`);

    let updatedCount = 0;
    let skippedCount = 0;
    const batchSize = 500;
    let batch = db.batch();
    let operationCounter = 0;

    for (const doc of snapshot.docs) {
        const data = doc.data();

        // Check if geohash already exists and is correct (optional, but good for idempotency)
        // For now, we overwrite or add if missing.

        // Locate GPS coordinates
        // Assuming structure: address: { gps: { latitude: number, longitude: number } } 
        // OR latitude/longitude at root?
        // Based on previous conversations, ProviderProfile has `address.gps` or `latitude`/`longitude` fields. 
        // Let's check typical structure. The Flutter model had `latitude` and `longitude` at root for the profile? 
        // Or in `address`.
        // Let's handle both or check data.

        let lat = data.latitude;
        let lng = data.longitude;

        if (!lat || !lng) {
            if (data.address && data.address.gps) {
                lat = data.address.gps.latitude;
                lng = data.address.gps.longitude;
            } else if (data.address && data.address.latitude) {
                lat = data.address.latitude;
                lng = data.address.longitude;
            }
        }

        if (lat && lng) {
            const hash = ngeohash.encode(lat, lng, PRECISION);

            if (data.geohash === hash) {
                skippedCount++;
                continue;
            }

            const docRef = db.collection(COLLECTION_NAME).doc(doc.id);
            batch.update(docRef, { geohash: hash });
            operationCounter++;
            updatedCount++;

            if (operationCounter >= batchSize) {
                await batch.commit();
                batch = db.batch();
                operationCounter = 0;
                console.log(`Committed batch of ${batchSize} updates.`);
            }
        } else {
            console.warn(`Provider ${doc.id} missing coordinates. Skipped.`);
            skippedCount++;
        }
    }

    if (operationCounter > 0) {
        await batch.commit();
        console.log(`Committed final batch of ${operationCounter} updates.`);
    }

    console.log('Backfill complete.');
    console.log(`Updated: ${updatedCount}`);
    console.log(`Skipped: ${skippedCount}`);
}

backfillGeohashes().catch(console.error);
