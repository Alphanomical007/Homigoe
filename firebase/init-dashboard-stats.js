const admin = require('firebase-admin');

// Configure emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';

// Initialize Firebase Admin
admin.initializeApp({
    projectId: 'homigoe-admin',
});

const db = admin.firestore();

/**
 * Initialize Dashboard Statistics Cache
 * 
 * This script calculates and caches dashboard statistics to improve performance.
 * Run this after importing data or resetting the database.
 */
async function initializeDashboardStats() {
    console.log('\n📊 Initializing Dashboard Statistics Cache...\n');

    try {
        // Fetch all necessary data
        const [ordersSnapshot, usersSnapshot] = await Promise.all([
            db.collection('orders').get(),
            db.collection('users').get(),
        ]);

        console.log(`Analyzing ${ordersSnapshot.size} orders and ${usersSnapshot.size} users...`);

        // Calculate Total Revenue (from completed orders)
        let totalRevenue = 0;
        ordersSnapshot.docs.forEach((doc) => {
            const order = doc.data();
            if (order.status === 'completed' && order.pricing && order.pricing.total) {
                totalRevenue += Number(order.pricing.total) || 0;
            }
        });

        // Count Active Jobs (in_progress + confirmed)
        const activeJobs = ordersSnapshot.docs.filter((doc) => {
            const status = doc.data().status;
            return status === 'in_progress' || status === 'confirmed';
        }).length;

        // Count Online Providers (active providers)
        const onlineProviders = usersSnapshot.docs.filter((doc) => {
            const user = doc.data();
            return user.role === 'provider' && user.isActive === true;
        }).length;

        // Count Pending Approvals (pending orders)
        const pendingApprovals = ordersSnapshot.docs.filter((doc) => {
            return doc.data().status === 'pending';
        }).length;

        // Calculate Booking Trends (last 30 days)
        const bookingTrends = [];
        const today = new Date();

        for (let i = 29; i >= 0; i--) {
            const date = new Date(today);
            date.setDate(date.getDate() - i);
            date.setHours(0, 0, 0, 0);

            const nextDate = new Date(date);
            nextDate.setDate(nextDate.getDate() + 1);

            const dayBookings = ordersSnapshot.docs.filter((doc) => {
                const orderData = doc.data();
                let createdAt;
                if (orderData.createdAt && orderData.createdAt.toDate) {
                    createdAt = orderData.createdAt.toDate();
                } else {
                    createdAt = new Date(orderData.createdAt);
                }
                return createdAt >= date && createdAt < nextDate;
            }).length;

            bookingTrends.push({
                date: date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
                bookings: dayBookings,
            });
        }

        // Calculate Service Popularity (top 5 services by booking count)
        const serviceCounts = new Map();

        ordersSnapshot.docs.forEach((doc) => {
            const order = doc.data();
            const serviceId = order.serviceId;
            const serviceName = order.serviceName || 'Unknown Service';

            if (serviceId) {
                const current = serviceCounts.get(serviceId);
                if (current) {
                    current.count++;
                } else {
                    serviceCounts.set(serviceId, { name: serviceName, count: 1 });
                }
            }
        });

        const servicePopularity = Array.from(serviceCounts.values())
            .sort((a, b) => b.count - a.count)
            .slice(0, 5)
            .map((item) => ({ name: item.name, value: item.count }));

        // Create stats object
        const stats = {
            totalRevenue,
            activeJobs,
            onlineProviders,
            pendingApprovals,
            bookingTrends,
            servicePopularity,
            lastUpdated: new Date().toISOString(),
        };

        // Save to Firestore
        await db.collection('dashboard_stats').doc('current').set(stats);

        console.log('\n✅ Dashboard Statistics Cache Initialized!\n');
        console.log('Statistics Summary:');
        console.log(`  💰 Total Revenue: $${totalRevenue.toLocaleString()}`);
        console.log(`  💼 Active Jobs: ${activeJobs}`);
        console.log(`  👥 Online Providers: ${onlineProviders}`);
        console.log(`  ⏳ Pending Approvals: ${pendingApprovals}`);
        console.log(`  📈 Booking Trends: ${bookingTrends.length} days`);
        console.log(`  🏆 Top Services: ${servicePopularity.length} services`);
        console.log('');

        if (servicePopularity.length > 0) {
            console.log('Top Services:');
            servicePopularity.forEach((service, index) => {
                console.log(`  ${index + 1}. ${service.name}: ${service.value} bookings`);
            });
            console.log('');
        }

        process.exit(0);
    } catch (error) {
        console.error('❌ Error:', error);
        process.exit(1);
    }
}

initializeDashboardStats();