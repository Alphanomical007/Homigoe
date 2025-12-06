#!/usr/bin/env node

/**
 * Data Migration Script: Orders to Bookings + Extract Reviews
 * 
 * This script:
 * 1. Copies all orders to a bookings collection (for admin panel compatibility)
 * 2. Extracts reviews from orders into a separate reviews collection
 * 
 * Run this after importing seed data to fix collection naming issues
 */

const admin = require('firebase-admin');
const path = require('path');

// Initialize Firebase Admin for Emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
admin.initializeApp({ projectId: 'homigoe-admin' });
console.log('✓ Initialized Firebase Admin for Emulator');
console.log(`  Connecting to: localhost:8080\n`);

const db = admin.firestore();

async function migrateData() {
    try {
        console.log('📦 Starting data migration...\n');

        // Step 1: Copy orders to bookings
        console.log('1️⃣  Copying orders → bookings collection...');
        const ordersSnapshot = await db.collection('orders').get();

        const bookingsBatch = db.batch();
        let bookingsCount = 0;

        ordersSnapshot.forEach((doc) => {
            const bookingRef = db.collection('bookings').doc(doc.id);
            bookingsBatch.set(bookingRef, doc.data());
            bookingsCount++;
        });

        await bookingsBatch.commit();
        console.log(`   ✅ Copied ${bookingsCount} orders to bookings collection\n`);

        // Step 2: Extract reviews from orders
        console.log('2️⃣  Extracting reviews from orders...');
        const ordersWithReviews = ordersSnapshot.docs.filter(doc => {
            const data = doc.data();
            return data.review && data.review.rating && data.review.comment;
        });

        const reviewsBatch = db.batch();
        let reviewsCount = 0;

        ordersWithReviews.forEach((doc) => {
            const orderData = doc.data();
            const review = orderData.review;

            const reviewId = `${doc.id}_review`;
            const reviewRef = db.collection('reviews').doc(reviewId);

            reviewsBatch.set(reviewRef, {
                orderId: doc.id,
                customerId: orderData.customerId || '',
                customerName: orderData.customerName || '',
                providerId: orderData.providerId || '',
                providerName: orderData.providerName || '',
                serviceId: orderData.serviceId || '',
                serviceName: orderData.serviceName || '',
                serviceCategory: orderData.serviceCategory || '',
                rating: review.rating,
                comment: review.comment,
                createdAt: review.createdAt || orderData.completedAt || orderData.createdAt,
                updatedAt: review.createdAt || orderData.completedAt || orderData.createdAt,
            });
            reviewsCount++;
        });

        await reviewsBatch.commit();
        console.log(`   ✅ Extracted ${reviewsCount} reviews to reviews collection\n`);

        // Step 3: Verify collections
        console.log('3️⃣  Verifying collections...');
        const collections = ['users', 'providers', 'services', 'orders', 'bookings', 'disputes', 'reviews'];

        for (const collectionName of collections) {
            const snapshot = await db.collection(collectionName).get();
            console.log(`   📁 ${collectionName}: ${snapshot.size} documents`);
        }

        console.log('\n✅ Data migration completed successfully!');
        console.log('\n📊 Summary:');
        console.log(`   • Orders: ${ordersSnapshot.size} documents`);
        console.log(`   • Bookings: ${bookingsCount} documents (copied from orders)`);
        console.log(`   • Reviews: ${reviewsCount} documents (extracted from orders)`);
        console.log(`   • Disputes: Available`);
        console.log('\n✨ Admin panel should now show real data instead of demo data!');

    } catch (error) {
        console.error('❌ Error during migration:', error);
        process.exit(1);
    }

    process.exit(0);
}

migrateData();