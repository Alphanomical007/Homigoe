#!/usr/bin/env node

/**
 * Firebase Seed Data Import Script
 * 
 * This script imports seed data from JSON files into Firestore.
 * It can be used with either the Firebase Emulator or production Firestore.
 * 
 * Usage:
 *   For Emulator: node import-seed-data.js
 *   For Production: Ensure service-account-key.json is in place, then run: node import-seed-data.js
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// Initialize Firebase Admin
const isEmulator = process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8080';

if (fs.existsSync('./service-account-key.json')) {
    // Production mode with service account
    const serviceAccount = require('./service-account-key.json');
    admin.initializeApp({
        credential: admin.credential.cert(serviceAccount)
    });
    console.log('✓ Initialized Firebase Admin with service account (Production mode)');
} else {
    // Emulator mode
    process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
    admin.initializeApp({ projectId: 'homigo-admin' });
    console.log('✓ Initialized Firebase Admin for Emulator');
    console.log(`  Connecting to: ${isEmulator}`);
}

const db = admin.firestore();

/**
 * Read JSON file
 */
function readJsonFile(filename) {
    const filePath = path.join(__dirname, 'seed-data', filename);
    const data = fs.readFileSync(filePath, 'utf8');
    return JSON.parse(data);
}

/**
 * Convert ISO date strings to Firestore Timestamps
 */
function convertDates(obj) {
    if (obj === null || obj === undefined) return obj;

    if (Array.isArray(obj)) {
        return obj.map(item => convertDates(item));
    }

    if (typeof obj === 'object') {
        const converted = {};
        for (const [key, value] of Object.entries(obj)) {
            // Check if value is an ISO date string
            if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/.test(value)) {
                converted[key] = admin.firestore.Timestamp.fromDate(new Date(value));
            } else if (typeof value === 'object') {
                converted[key] = convertDates(value);
            } else {
                converted[key] = value;
            }
        }
        return converted;
    }

    return obj;
}

/**
 * Import a collection with batch operations
 */
async function importCollection(collectionName, data, idField = 'id') {
    console.log(`\n📦 Importing ${collectionName}...`);

    const batch = db.batch();
    let count = 0;

    for (const item of data) {
        const docId = item[idField] || item.uid;
        const docRef = db.collection(collectionName).doc(docId);

        // Remove the ID field from the document data
        const docData = {...item };
        delete docData[idField];
        delete docData.uid;

        // Convert date strings to Timestamps
        const convertedData = convertDates(docData);

        // Use merge: false to ensure clean overwrite
        batch.set(docRef, convertedData, { merge: false });
        count++;

        // Firestore batch limit is 500 operations
        if (count % 500 === 0) {
            await batch.commit();
            console.log(`  ✓ Committed batch of ${count} documents`);
        }
    }

    // Commit remaining documents
    if (count % 500 !== 0) {
        await batch.commit();
    }

    console.log(`✓ Imported ${count} documents to ${collectionName}`);
}

/**
 * Create admin users from the users collection
 */
async function createAdmins(users) {
    console.log(`\n👑 Creating admin users...`);

    const admins = users.filter(user => user.role === 'admin');
    const batch = db.batch();

    for (const adminUser of admins) {
        const adminRef = db.collection('admins').doc(adminUser.uid);
        batch.set(adminRef, {
            uid: adminUser.uid,
            email: adminUser.email,
            displayName: adminUser.displayName,
            permissions: ['all'], // Full access
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
    }

    await batch.commit();
    console.log(`✓ Created ${admins.length} admin users`);
}

/**
 * Create sample reviews for providers
 */
async function createProviderReviews() {
    console.log(`\n⭐ Creating sample reviews...`);

    const reviews = [{
            providerId: 'provider_profile_001',
            customerId: 'customer_002',
            orderId: 'order_001',
            rating: 5,
            comment: 'Excellent service! Very thorough and professional.',
            createdAt: '2025-10-15T15:00:00Z'
        },
        {
            providerId: 'provider_profile_002',
            customerId: 'customer_001',
            orderId: 'order_002',
            rating: 5,
            comment: 'Amazing eco-friendly cleaning. Will book again!',
            createdAt: '2025-09-20T14:30:00Z'
        },
        {
            providerId: 'provider_profile_003',
            customerId: 'customer_003',
            orderId: 'order_003',
            rating: 4,
            comment: 'Good plumbing work, arrived on time.',
            createdAt: '2025-09-10T16:00:00Z'
        }
    ];

    const batch = db.batch();

    for (const review of reviews) {
        const providerRef = db.collection('providers').doc(review.providerId);
        const reviewRef = providerRef.collection('reviews').doc();

        const reviewData = convertDates(review);
        batch.set(reviewRef, reviewData);
    }

    await batch.commit();
    console.log(`✓ Created ${reviews.length} sample reviews`);
}

/**
 * Main import function
 */
async function importAllData() {
    console.log('\n🚀 Starting Firebase seed data import...\n');
    console.log('='.repeat(60));

    try {
        // Import users first
        const users = readJsonFile('users.json');
        await importCollection('users', users, 'uid');

        // Create admin collection
        await createAdmins(users);

        // Import providers
        const providers = readJsonFile('providers.json');
        await importCollection('providers', providers);

        // Import services
        const services = readJsonFile('services.json');
        await importCollection('services', services);

        // Import orders
        const orders = readJsonFile('orders.json');
        await importCollection('orders', orders);

        // Import disputes
        const disputes = readJsonFile('disputes.json');
        await importCollection('disputes', disputes);

        // Create sample reviews
        await createProviderReviews();

        console.log('\n' + '='.repeat(60));
        console.log('\n✅ All seed data imported successfully!\n');
        console.log('Summary:');
        console.log(`  • ${users.length} users`);
        console.log(`  • ${providers.length} providers`);
        console.log(`  • ${services.length} services`);
        console.log(`  • ${orders.length} orders`);
        console.log(`  • ${disputes.length} disputes`);
        console.log(`  • 3 sample reviews`);
        console.log('\n🎉 Your Firestore database is now populated with test data!\n');

        if (!fs.existsSync('./service-account-key.json')) {
            console.log('💡 Tip: Visit http://localhost:4000/firestore to view the data in Emulator UI\n');
        }

    } catch (error) {
        console.error('\n❌ Error importing data:', error);
        process.exit(1);
    } finally {
        // Cleanup
        process.exit(0);
    }
}

// Run the import
importAllData();