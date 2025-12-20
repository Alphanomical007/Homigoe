
import * as admin from 'firebase-admin';
import { getFirestore } from 'firebase-admin/firestore';

// Initialize Admin SDK
// Uses 'homigoe-2025' or default creds
if (!admin.apps.length) {
    admin.initializeApp({
        projectId: 'homigoe-2025'
    });
}
const db = getFirestore();

async function runVerification() {
    console.log("Starting Admin Control Verification...");

    // Setup
    const testId = `test_loc_${Date.now()}`;
    const testDocRef = db.collection('service_availability').doc(testId);

    try {
        // --- 1. Radius Edit Verification ---
        console.log("1. Verifying Radius Edit...");
        await testDocRef.set({
            serviceType: 'Test Service',
            location: {
                name: 'Test Location',
                lat: 12.9716, // Bangalore
                lng: 77.5946,
                radiusKm: 5
            },
            isActive: true,
            updatedAt: admin.firestore.FieldValue.serverTimestamp()
        });

        let docSnap = await testDocRef.get();
        if (docSnap.data()?.location.radiusKm !== 5) throw new Error("Initial radius mismatch");
        console.log("   - Created with Radius 5km: OK");

        // Update Radius
        await testDocRef.update({ 'location.radiusKm': 10 });
        docSnap = await testDocRef.get();
        if (docSnap.data()?.location.radiusKm !== 10) throw new Error("Updated radius mismatch");
        console.log("   - Updated to Radius 10km: OK (Real-time update reflected in DB)");

        // --- 2. Availability Logic Verification ---
        console.log("2. Verifying Availability Logic...");

        // User Location at ~8km away
        // 12.9716 + 0.07 is roughly 7-8km north
        const userLat = 12.9716 + 0.07;
        const userLng = 77.5946;

        // Helper to calc distance
        const getDistanceFromLatLonInKm = (lat1: number, lon1: number, lat2: number, lon2: number) => {
            var R = 6371; // Radius of the earth in km
            var dLat = deg2rad(lat2 - lat1);  // deg2rad below
            var dLon = deg2rad(lon2 - lon1);
            var a =
                Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                Math.cos(deg2rad(lat1)) * Math.cos(deg2rad(lat2)) *
                Math.sin(dLon / 2) * Math.sin(dLon / 2);
            var c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
            var d = R * c; // Distance in km
            return d;
        }
        const deg2rad = (deg: number) => deg * (Math.PI / 180);

        const dist = getDistanceFromLatLonInKm(userLat, userLng, 12.9716, 77.5946);
        console.log(`   - Distance calculated: ${dist.toFixed(2)}km`);

        // Scenario A: Active, Radius 10km (User is 8km) -> Should be AVAILABLE
        let data = docSnap.data();
        let isAvailable = data?.isActive && dist <= data?.location.radiusKm;
        if (!isAvailable) throw new Error("Should be available (Active + Within Radius)");
        console.log("   - Scenario A (Active, Within Radius): Verified Available");

        // Scenario B: Inactive, Radius 10km -> Should be UNAVAIABLE
        await testDocRef.update({ isActive: false });
        docSnap = await testDocRef.get();
        data = docSnap.data();
        isAvailable = data?.isActive && dist <= data?.location.radiusKm;
        if (isAvailable) throw new Error("Should be unavailable (Inactive)");
        console.log("   - Scenario B (Inactive): Verified Unavailable");

        // Scenario C: Active, Radius 5km -> Should be UNAVAIABLE (Too Far)
        await testDocRef.update({ isActive: true, 'location.radiusKm': 5 });
        docSnap = await testDocRef.get();
        data = docSnap.data();
        isAvailable = data?.isActive && dist <= data?.location.radiusKm;
        if (isAvailable) throw new Error(`Should be unavailable (Too Far: ${dist.toFixed(2)}km > 5km)`);
        console.log("   - Scenario C (Active, Too Far): Verified Unavailable");

    } catch (e) {
        console.error("VERIFICATION FAILED:", e);
        process.exit(1);
    } finally {
        await testDocRef.delete();
        console.log("Cleanup complete. Verification SUCCESS.");
    }
}

runVerification();
