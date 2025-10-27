const admin = require('firebase-admin');

// Configure emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';

// Initialize Firebase Admin
admin.initializeApp({
    projectId: 'homigo-admin',
});

const db = admin.firestore();

async function calculateServiceStats() {
    console.log('\n📊 Calculating Service Statistics from ALL Orders...\n');

    // Get ALL orders
    const ordersSnapshot = await db.collection('orders').get();

    console.log(`Total orders in database: ${ordersSnapshot.size}\n`);

    const serviceCounts = {};

    ordersSnapshot.docs.forEach(doc => {
        const data = doc.data();

        // Count by service
        if (data.serviceId) {
            if (!serviceCounts[data.serviceId]) {
                serviceCounts[data.serviceId] = {
                    total: 0,
                    completed: 0,
                    pending: 0,
                    confirmed: 0,
                    in_progress: 0,
                    cancelled: 0,
                    name: data.serviceName
                };
            }
            serviceCounts[data.serviceId].total++;

            const status = data.status;
            if (status === 'completed') {
                serviceCounts[data.serviceId].completed++;
            } else if (status === 'pending') {
                serviceCounts[data.serviceId].pending++;
            } else if (status === 'confirmed') {
                serviceCounts[data.serviceId].confirmed++;
            } else if (status === 'in_progress') {
                serviceCounts[data.serviceId].in_progress++;
            } else if (status === 'cancelled') {
                serviceCounts[data.serviceId].cancelled++;
            }
        }
    });

    console.log('🛠️  Complete Service Statistics:\n');
    Object.entries(serviceCounts).sort().forEach(([serviceId, stats]) => {
        console.log(`${serviceId} - ${stats.name}:`);
        console.log(`  ✅ Completed: ${stats.completed}`);
        console.log(`  ⏳ Pending: ${stats.pending}`);
        console.log(`  📋 Confirmed: ${stats.confirmed}`);
        console.log(`  🔄 In Progress: ${stats.in_progress}`);
        console.log(`  ❌ Cancelled: ${stats.cancelled}`);
        console.log(`  📊 TOTAL: ${stats.total}`);
        console.log('');
    });

    process.exit(0);
}

calculateServiceStats().catch(err => {
    console.error('Error:', err);
    process.exit(1);
});