const admin = require('firebase-admin');

// Configure emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';

// Initialize Firebase Admin
admin.initializeApp({
    projectId: 'homigo-admin',
});

const db = admin.firestore();

async function checkOrders() {
    console.log('\n📊 Checking Orders Database...\n');

    // Get sample orders
    const ordersSnapshot = await db.collection('orders').limit(10).get();

    console.log(`Total orders checked: ${ordersSnapshot.size}\n`);

    const statusCounts = {};
    const serviceCounts = {};

    ordersSnapshot.docs.forEach(doc => {
        const data = doc.data();
        console.log(`Order ${doc.id}:`);
        console.log(`  - Service ID: ${data.serviceId}`);
        console.log(`  - Service Name: ${data.serviceName}`);
        console.log(`  - Status: ${data.status}`);
        console.log(`  - Category: ${data.serviceCategory}`);
        console.log('');

        // Count by status
        statusCounts[data.status] = (statusCounts[data.status] || 0) + 1;

        // Count by service
        if (data.serviceId) {
            if (!serviceCounts[data.serviceId]) {
                serviceCounts[data.serviceId] = { total: 0, completed: 0, pending: 0, name: data.serviceName };
            }
            serviceCounts[data.serviceId].total++;
            if (data.status === 'completed') {
                serviceCounts[data.serviceId].completed++;
            } else if (data.status === 'pending') {
                serviceCounts[data.serviceId].pending++;
            }
        }
    });

    console.log('\n📈 Status Summary:');
    Object.entries(statusCounts).forEach(([status, count]) => {
        console.log(`  ${status}: ${count}`);
    });

    console.log('\n🛠️  Service Statistics (from sample):');
    Object.entries(serviceCounts).forEach(([serviceId, stats]) => {
        console.log(`  ${serviceId} (${stats.name}):`);
        console.log(`    Total: ${stats.total}, Completed: ${stats.completed}, Pending: ${stats.pending}`);
    });

    process.exit(0);
}

checkOrders().catch(err => {
    console.error('Error:', err);
    process.exit(1);
});