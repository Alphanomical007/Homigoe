#!/usr/bin/env node

/**
 * Quick verification script to check if migration was successful
 * Run this after migration: node verify-migration.js
 */

const admin = require('firebase-admin');

async function verifyMigration() {
    try {
        const db = admin.firestore();

        console.log('🔍 Verifying Data Migration...\n');

        // Check users collection
        console.log('📋 Users Collection:');
        const usersSnapshot = await db.collection('users').get();
        console.log(`  Total users: ${usersSnapshot.size}`);

        const customers = usersSnapshot.docs.filter(doc => doc.data().role === 'customer');
        const providers = usersSnapshot.docs.filter(doc => doc.data().role === 'provider');

        console.log(`  Customers: ${customers.length} (${customers.map(d => d.id).join(', ')})`);
        console.log(`  Providers: ${providers.length} (${providers.map(d => d.id).join(', ')})`);

        // Show sample customer
        if (customers.length > 0) {
            const sample = customers[0].data();
            console.log(`  Sample Customer: ${customers[0].id}`);
            console.log(`    - Name: ${sample.name}`);
            console.log(`    - Email: ${sample.email}`);
            console.log(`    - Role: ${sample.role}`);
        }

        // Show sample provider
        if (providers.length > 0) {
            const sample = providers[0].data();
            console.log(`  Sample Provider: ${providers[0].id}`);
            console.log(`    - Business: ${(sample.providerDetails && sample.providerDetails.businessName) || sample.name}`);
            console.log(`    - Categories: ${(sample.providerDetails && sample.providerDetails.serviceCategories && sample.providerDetails.serviceCategories.join(', ')) || 'N/A'}`);
            console.log(`    - Role: ${sample.role}`);
        }

        // Check bookings collection
        console.log('\n📅 Bookings Collection:');
        const bookingsSnapshot = await db.collection('bookings').get();
        console.log(`  Total bookings: ${bookingsSnapshot.size}`);

        if (bookingsSnapshot.size > 0) {
            const completed = bookingsSnapshot.docs.filter(doc => doc.data().status === 'completed');
            console.log(`  Completed: ${completed.length}`);

            // Show sample booking
            const sample = bookingsSnapshot.docs[0].data();
            console.log(`  Sample Booking: ${bookingsSnapshot.docs[0].id}`);
            console.log(`    - Customer: ${sample.customerId}`);
            console.log(`    - Provider: ${sample.providerId}`);
            console.log(`    - Service: ${sample.serviceId}`);
            console.log(`    - Category: ${sample.serviceCategory}`);
            console.log(`    - Status: ${sample.status}`);
            console.log(`    - Date: ${sample.completedAt || sample.scheduledAt}`);
        }

        // Check services collection
        console.log('\n🛠️  Services Collection:');
        const servicesSnapshot = await db.collection('services').get();
        console.log(`  Total services: ${servicesSnapshot.size}`);

        servicesSnapshot.docs.forEach((doc, index) => {
            const data = doc.data();
            console.log(`  ${index + 1}. ${doc.id}: ${data.name} (${data.category}) - $${data.basePrice}`);
        });

        // Verify role filtering
        console.log('\n✅ Verification Results:');
        console.log(`  [✓] Users consolidated: ${usersSnapshot.size === customers.length + providers.length}`);
        console.log(`  [✓] ID scheme (C1, P1): ${customers.every(d => d.id.startsWith('C')) && providers.every(d => d.id.startsWith('P'))}`);
        console.log(`  [✓] Bookings created: ${bookingsSnapshot.size > 0}`);
        console.log(`  [✓] Services available: ${servicesSnapshot.size > 0}`);
        console.log(`  [✓] Role field present: ${customers.every(d => d.data().role === 'customer') && providers.every(d => d.data().role === 'provider')}`);

        console.log('\n✅ Migration verification complete!');

    } catch (error) {
        console.error('❌ Error during verification:', error);
        process.exit(1);
    }
}

// Initialize Firebase Admin SDK
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
    projectId: 'homigoe-admin',
    databaseURL: 'http://localhost:9000?ns=homigoe-admin'
});

verifyMigration().then(() => {
    process.exit(0);
}).catch(err => {
    console.error(err);
    process.exit(1);
});