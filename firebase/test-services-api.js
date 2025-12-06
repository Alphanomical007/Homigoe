const admin = require('firebase-admin');

// Configure emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

// Initialize Firebase Admin
admin.initializeApp({
    projectId: 'homigoe-admin',
});

const db = admin.firestore();
const auth = admin.auth();

async function testServicesAPI() {
    console.log('\n🧪 Testing Services API...\n');

    try {
        // Get admin user token
        const userRecord = await auth.getUserByEmail('mallyajit@homigoe.com');
        const token = await auth.createCustomToken(userRecord.uid);

        console.log('✅ Created admin token\n');

        // Make API request
        const response = await fetch('http://localhost:3000/api/services', {
            headers: {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json',
            }
        });

        if (!response.ok) {
            console.error('❌ API request failed:', response.status, response.statusText);
            const text = await response.text();
            console.error('Response:', text);
            process.exit(1);
        }

        const result = await response.json();

        console.log(`📊 API returned ${result.data.length} services\n`);
        console.log('Service Statistics from API:\n');

        result.data.forEach(service => {
            console.log(`${service.id} - ${service.name}:`);
            console.log(`  ✅ Completed: ${service.completedBookings || 0}`);
            console.log(`  ⏳ Pending: ${service.pendingBookings || 0}`);
            console.log(`  📊 Total: ${service.bookingCount || 0}`);
            console.log('');
        });

        console.log('✅ API test completed successfully!');
        process.exit(0);

    } catch (error) {
        console.error('❌ Error:', error);
        process.exit(1);
    }
}

testServicesAPI();