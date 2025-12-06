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
const isEmulator = process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8085';
// Ensure storage emulator is wired when available
if (!process.env.FIREBASE_STORAGE_EMULATOR_HOST) {
    process.env.FIREBASE_STORAGE_EMULATOR_HOST = 'localhost:9199';
}

if (fs.existsSync('./service-account-key.json')) {
    // Production mode with service account
    const serviceAccount = require('./service-account-key.json');
    admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        storageBucket: serviceAccount.project_id + '.appspot.com'
    });
    console.log('✓ Initialized Firebase Admin with service account (Production mode)');
} else {
    // Emulator mode
    process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8085';
    const projectId = 'homigoe';
    const storageBucketName = `${projectId}.appspot.com`;
    admin.initializeApp({ projectId, storageBucket: storageBucketName });
    console.log('✓ Initialized Firebase Admin for Emulator');
    console.log(`  Connecting to: ${isEmulator}`);
    console.log(`  Storage bucket: ${storageBucketName}`);
}

const db = admin.firestore();
const storageBucket = admin.storage().bucket();

async function wipeStorageBucket() {
    const skip = process.env.SKIP_STORAGE_WIPE === '1' || process.env.SKIP_STORAGE_WIPE === 'true';
    if (skip) {
        console.log('• Skipping storage wipe (SKIP_STORAGE_WIPE is set).');
        return;
    }

    console.log('\n🧹 Clearing storage bucket before import...');
    const [files] = await storageBucket.getFiles();
    if (!files.length) {
        console.log('  • Bucket already empty');
        return;
    }

    // Delete in parallel batches to keep it quick
    const batchSize = 200;
    for (let i = 0; i < files.length; i += batchSize) {
        const slice = files.slice(i, i + batchSize);
        await Promise.all(slice.map(f => f.delete().catch(() => null)));
        console.log(`  • Deleted ${Math.min(i + batchSize, files.length)}/${files.length} objects`);
    }
    console.log('✓ Storage bucket cleared');
}

/**
 * Read JSON file
 */
function readJsonFile(filename) {
    const filePath = path.join(__dirname, 'seed-data', filename);
    const data = fs.readFileSync(filePath, 'utf8');
    return JSON.parse(data);
}

/**
 * Prefer richer consolidated seed files when present, falling back gracefully.
 */
function readSeedFile(candidateFilenames) {
    for (const name of candidateFilenames) {
        const filePath = path.join(__dirname, 'seed-data', name);
        if (fs.existsSync(filePath)) {
            console.log(`  • Using ${name}`);
            return readJsonFile(name);
        }
    }

    throw new Error(`No seed file found for candidates: ${candidateFilenames.join(', ')}`);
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

function convertProviderProfileId(id) {
    if (typeof id !== 'string') {
        return id;
    }

    return id.startsWith('provider_profile_')
        ? `provider_${id.substring('provider_profile_'.length)}`
        : id;
}

function deepReplaceProviderProfileIdentifiers(value) {
    if (value === null || value === undefined) {
        return value;
    }

    if (typeof value === 'string') {
        return value.includes('provider_profile_')
            ? value.replace(/provider_profile_/g, 'provider_')
            : value;
    }

    if (Array.isArray(value)) {
        return value.map(item => deepReplaceProviderProfileIdentifiers(item));
    }

    if (typeof value === 'object') {
        const result = {};
        for (const [key, val] of Object.entries(value)) {
            result[key] = deepReplaceProviderProfileIdentifiers(val);
        }
        return result;
    }

    return value;
}

function normalizeProviderDocuments(providers) {
    return providers.map(provider => {
        const legacyProfileId = provider.id || provider.profileId || provider.providerProfileId || '';
        const replaced = deepReplaceProviderProfileIdentifiers(provider);
        const normalizedId = replaced.userId || replaced.id || convertProviderProfileId(legacyProfileId);
        const ensuredId = normalizedId || convertProviderProfileId(legacyProfileId);

        const rawPortfolio = Array.isArray(replaced.portfolio) ? replaced.portfolio : [];
        const portfolio = rawPortfolio.map(item => item);
        const hasWorkSamples = Array.isArray(replaced.workSamples) && replaced.workSamples.length > 0;
        const workSamples = hasWorkSamples
            ? replaced.workSamples.map(item => item)
            : portfolio.map(item => item);

        return {
            ...replaced,
            id: ensuredId,
            userId: replaced.userId || ensuredId,
            profileId: legacyProfileId || ensuredId,
            legacyProfileId: legacyProfileId || ensuredId,
            portfolio,
            workSamples,
        };
    });
}

function normalizeDocumentsWithProviderId(items) {
    return items.map(item => {
        const legacyProviderId = item.providerId;
        const normalized = deepReplaceProviderProfileIdentifiers(item);

        if (typeof legacyProviderId === 'string' && legacyProviderId.startsWith('provider_profile_')) {
            normalized.providerProfileId = legacyProviderId;
        }

        return normalized;
    });
}

/**
 * Map consolidated service categories into our canonical categoryId/headingId pairs.
 */
function mapServiceCategory(service) {
    const categoryMap = {
        'home-cleaning': { categoryId: 'cleaning', headingId: 'deep-cleaning' },
        'deep-cleaning': { categoryId: 'cleaning', headingId: 'deep-cleaning' },
        'housekeeping': { categoryId: 'cleaning', headingId: 'regular-cleaning' },
        'sofa-carpet': { categoryId: 'cleaning', headingId: 'sofa-carpet' },
        'kitchen-deep': { categoryId: 'cleaning', headingId: 'kitchen-deep' },
        'bathroom-deep': { categoryId: 'cleaning', headingId: 'bathroom-deep' },
        'ac-service': { categoryId: 'appliance-repair', headingId: 'ac-repair' },
        'appliance-repair': { categoryId: 'appliance-repair', headingId: 'ac-repair' },
        'washing-machine': { categoryId: 'appliance-repair', headingId: 'washing-machine' },
        'refrigerator': { categoryId: 'appliance-repair', headingId: 'refrigerator' },
        'microwave': { categoryId: 'appliance-repair', headingId: 'microwave' },
        'plumbing': { categoryId: 'plumbing', headingId: 'repairs' },
        'drainage': { categoryId: 'plumbing', headingId: 'drainage' },
        'installation': { categoryId: 'plumbing', headingId: 'installation' },
        'electrical': { categoryId: 'electrical', headingId: 'fans-lights' },
        'smart-home': { categoryId: 'electrical', headingId: 'wiring' },
        'wiring': { categoryId: 'electrical', headingId: 'wiring' },
        'fans-lights': { categoryId: 'electrical', headingId: 'fans-lights' },
        'switches': { categoryId: 'electrical', headingId: 'switches' },
        'painting': { categoryId: 'painting', headingId: 'interior' },
        'waterproofing': { categoryId: 'painting', headingId: 'waterproofing' },
        'carpentry': { categoryId: 'carpentry', headingId: 'furniture' },
        'door-window': { categoryId: 'carpentry', headingId: 'door-window' },
        'assembly': { categoryId: 'carpentry', headingId: 'assembly' },
        'pest-control': { categoryId: 'pest-control', headingId: 'general-pest' },
        'termite': { categoryId: 'pest-control', headingId: 'termite' },
        'bed-bugs': { categoryId: 'pest-control', headingId: 'bed-bugs' }
    };

    const categoryKey = service.categoryId || service.headingId || service.category;
    return categoryMap[categoryKey] || { categoryId: 'cleaning', headingId: 'deep-cleaning' };
}

function normalizeServices(servicesRaw) {
    return normalizeDocumentsWithProviderId(servicesRaw).map(service => {
        const mapped = mapServiceCategory(service);
        const normalizedProviderId = convertProviderProfileId(
            service.providerId || service.providerProfileId || service.providerUserId || ''
        );

        const basePrice = service.basePrice ?? service.priceRange?.min ?? service.price ?? 299;
        const durationMinutes = (service.duration && service.duration.min) || service.duration || 60;
        const rating = service.averageRating || service.rating || 0;
        const bookingCount = service.reviewCount || service.bookingCount || 0;

        return {
            ...service,
            id: service.id || service.code || service.name,
            providerId: normalizedProviderId || service.providerId,
            providerProfileId: service.providerProfileId || normalizedProviderId,
            categoryId: service.categoryId || mapped.categoryId,
            headingId: service.headingId || mapped.headingId,
            serviceName: service.name,
            basePriceCents: Math.round(basePrice * 100),
            estimatedDurationMinutes: durationMinutes,
            averageRating: rating,
            totalBookings: bookingCount,
            isPopular: bookingCount > 300 || rating >= 4.8,
            order: service.order || 0
        };
    });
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
        const docData = { ...item };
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

async function deleteLegacyProviderDocuments(providers) {
    const batchSize = 400;
    let batch = db.batch();
    let writesInBatch = 0;
    let totalDeleted = 0;

    for (const provider of providers) {
        const legacyId = provider.legacyProfileId;
        if (typeof legacyId !== 'string' || !legacyId.startsWith('provider_profile_')) {
            continue;
        }

        const legacyRef = db.collection('providers').doc(legacyId);
        batch.delete(legacyRef);
        writesInBatch += 1;
        totalDeleted += 1;

        if (writesInBatch === batchSize) {
            await batch.commit();
            batch = db.batch();
            writesInBatch = 0;
        }
    }

    if (writesInBatch > 0) {
        await batch.commit();
    }

    if (totalDeleted > 0) {
        console.log(`🧹 Removed ${totalDeleted} legacy provider_profile_* documents`);
    } else {
        console.log('• No legacy provider_profile_* documents found');
    }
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

    const reviews = [
        {
            providerId: 'provider_001',
            customerId: 'customer_002',
            orderId: 'order_kol_001',
            rating: 5,
            comment: 'Shuddhi Cleaners left our Ballygunge apartment spotless. Highly recommend!',
            createdAt: '2025-10-15T15:00:00Z'
        },
        {
            providerId: 'provider_002',
            customerId: 'customer_001',
            orderId: 'order_kol_002',
            rating: 5,
            comment: 'Quick response from JalSathi Plumbing Co. Fixed our kitchen leak in no time.',
            createdAt: '2025-09-20T14:30:00Z'
        },
        {
            providerId: 'provider_003',
            customerId: 'customer_003',
            orderId: 'order_kol_003',
            rating: 4,
            comment: 'Eastern Electric Care handled our smart home setup smoothly.',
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
 * Create sample notifications plus their feed/inbox materialisations
 */
async function createNotificationFixtures() {
    console.log(`\n🔔 Creating notification fixtures...`);

    const notifications = [
        {
            id: 'notif_customer_001_confirmed',
            userId: 'customer_001',
            type: 'order_update',
            title: 'Booking confirmed',
            body: 'Your booking for Order #order_kol_001 is confirmed for 23 Oct 2025 at 10:00 AM IST.',
            metadata: { orderId: 'order_kol_001', status: 'confirmed' },
            channels: { push: true, inApp: true, email: false },
            isRead: false,
            createdAt: '2025-10-22T09:00:00Z'
        },
        {
            id: 'notif_customer_001_enroute',
            userId: 'customer_001',
            type: 'order_update',
            title: 'Provider en route',
            body: 'Shuddhi Cleaners is heading to your Salt Lake address for Order #order_kol_001.',
            metadata: { orderId: 'order_kol_001', status: 'en_route' },
            channels: { push: true, inApp: true, email: false },
            isRead: false,
            createdAt: '2025-10-22T09:30:00Z'
        },
        {
            id: 'notif_provider_001_new_booking',
            userId: 'provider_001',
            type: 'order_update',
            title: 'New booking request',
            body: 'Amit Sen booked the Premium Deep Clean package for 24 Oct 2025 at 2:00 PM.',
            metadata: { orderId: 'order_kol_004', customerId: 'customer_001' },
            channels: { push: true, inApp: true, email: true },
            isRead: false,
            createdAt: '2025-10-22T08:45:00Z'
        },
        {
            id: 'notif_provider_001_payout_ready',
            userId: 'provider_001',
            type: 'payout_update',
            title: 'Payout ready',
            body: 'Your earnings for October week 3 (₹58,400) are ready to transfer.',
            metadata: { payoutId: 'payout_kol_202510w3', amountCents: 5840000 },
            channels: { push: false, inApp: true, email: true },
            isRead: true,
            readAt: '2025-10-22T09:10:00Z',
            createdAt: '2025-10-21T18:15:00Z'
        },
        {
            id: 'notif_admin_001_incident',
            userId: 'admin_001',
            type: 'system_alert',
            title: 'Incident escalation',
            body: 'Dispute DSP-KOL-003 escalated and requires admin review.',
            metadata: { disputeId: 'dispute_kol_003', priority: 'high' },
            channels: { push: true, inApp: true, email: true },
            isRead: false,
            createdAt: '2025-10-22T07:55:00Z'
        }
    ];

    const feedAggregates = new Map();
    const inboxAggregates = new Map();

    for (const notification of notifications) {
        const createdAtDate = new Date(notification.createdAt);
        const feed = feedAggregates.get(notification.userId) || {
            latestDate: null,
            latestNotificationId: null,
            latestNotificationTitle: null,
            latestNotificationType: null
        };

        if (!feed.latestDate || createdAtDate > feed.latestDate) {
            feed.latestDate = createdAtDate;
            feed.latestNotificationId = notification.id;
            feed.latestNotificationTitle = notification.title;
            feed.latestNotificationType = notification.type;
        }

        feedAggregates.set(notification.userId, feed);

        const inbox = inboxAggregates.get(notification.userId) || {
            unreadCount: 0,
            latest: null
        };

        if (!notification.isRead) {
            inbox.unreadCount += 1;
        }

        if (!inbox.latest || createdAtDate > inbox.latest.date) {
            inbox.latest = {
                id: notification.id,
                title: notification.title,
                type: notification.type,
                createdAt: createdAtDate
            };
        }

        inboxAggregates.set(notification.userId, inbox);
    }

    const batch = db.batch();

    for (const notification of notifications) {
        const { id, ...payload } = notification;
        const notificationRef = db.collection('notifications').doc(id);
        batch.set(notificationRef, convertDates(payload), { merge: false });

        const feedItemRef = db
            .collection('notificationFeeds')
            .doc(notification.userId)
            .collection('items')
            .doc(id);

        batch.set(
            feedItemRef,
            convertDates({
                notificationId: id,
                type: notification.type,
                title: notification.title,
                body: notification.body,
                metadata: notification.metadata,
                channels: notification.channels,
                isRead: notification.isRead,
                readAt: notification.readAt || null,
                createdAt: notification.createdAt
            }),
            { merge: false }
        );
    }

    for (const [userId, feed] of feedAggregates.entries()) {
        const feedRef = db.collection('notificationFeeds').doc(userId);
        batch.set(
            feedRef,
            {
                userId,
                latestNotificationId: feed.latestNotificationId,
                latestNotificationTitle: feed.latestNotificationTitle,
                latestNotificationType: feed.latestNotificationType,
                lastSyncedAt: admin.firestore.Timestamp.fromDate(feed.latestDate || new Date()),
                updatedAt: admin.firestore.FieldValue.serverTimestamp()
            },
            { merge: true }
        );
    }

    for (const [userId, inbox] of inboxAggregates.entries()) {
        const inboxRef = db.collection('notificationInbox').doc(userId);
        batch.set(
            inboxRef,
            {
                userId,
                unreadCount: inbox.unreadCount,
                lastNotification: inbox.latest
                    ? {
                        notificationId: inbox.latest.id,
                        title: inbox.latest.title,
                        type: inbox.latest.type,
                        createdAt: admin.firestore.Timestamp.fromDate(inbox.latest.createdAt)
                    }
                    : null,
                updatedAt: admin.firestore.FieldValue.serverTimestamp()
            },
            { merge: false }
        );
    }

    await batch.commit();
    console.log(`✓ Created ${notifications.length} notifications with feed/inbox snapshots`);

    return notifications.length;
}

/**
 * Main import function
 */
async function importAllData() {
    console.log('\n🚀 Starting Firebase seed data import...\n');
    console.log('='.repeat(60));

    try {
        await wipeStorageBucket();

        // Import users first
        const users = readSeedFile(['users-consolidated.json', 'users.json']);
        await importCollection('users', users, 'uid');

        // Create admin collection
        await createAdmins(users);

        // Import providers
        const providerSeeds = readSeedFile(['providers.json']);
        const providers = normalizeProviderDocuments(providerSeeds);
        await deleteLegacyProviderDocuments(providers);
        await importCollection('providers', providers);

        // Import service categories with subcollections
        const categorySeeds = readSeedFile(['serviceCategories.json']);
        console.log(`\n📂 Importing service categories with headings...`);
        for (const category of categorySeeds) {
            const { id, headings, ...categoryData } = category;

            // Import the main category
            const categoryRef = db.collection('serviceCategories').doc(id);
            await categoryRef.set({
                ...categoryData,
                createdAt: admin.firestore.Timestamp.now(),
                updatedAt: admin.firestore.Timestamp.now()
            });
            console.log(`  ✅ Imported category: ${categoryData.name}`);

            // Import headings as subcollection
            if (headings && headings.length > 0) {
                for (const heading of headings) {
                    const { id: headingId, ...headingData } = heading;
                    await categoryRef.collection('headings').doc(headingId).set({
                        ...headingData,
                        createdAt: admin.firestore.Timestamp.now(),
                        updatedAt: admin.firestore.Timestamp.now()
                    });
                    console.log(`    ↳ Added heading: ${headingData.name}`);
                }
            }
        }

        // Import services
        const serviceSeeds = readSeedFile(['services-consolidated.json', 'services.json']);
        const services = normalizeServices(serviceSeeds);
        await importCollection('services', services);

        // Import orders
        const orderSeeds = readSeedFile(['orders.json']);
        const orders = normalizeDocumentsWithProviderId(orderSeeds);
        await importCollection('orders', orders);

        // Import bookings for provider app job streams
        const bookingSeeds = readSeedFile(['bookings-consolidated.json', 'bookings-proper.json', 'bookings.json']);
        const bookings = normalizeDocumentsWithProviderId(bookingSeeds);
        await importCollection('bookings', bookings);

        // Import disputes
        const disputeSeeds = readSeedFile(['disputes-consolidated.json', 'disputes.json']);
        const disputes = normalizeDocumentsWithProviderId(disputeSeeds);
        await importCollection('disputes', disputes);

        // Create sample reviews
        await createProviderReviews();

        // Create notification fixtures & materialised views
        const notificationsCreated = await createNotificationFixtures();

        // Import chats
        let chatsCount = 0;
        try {
            const chatSeeds = readSeedFile(['chats.json']);
            console.log(`\n📂 Importing chats with messages...`);
            for (const chat of chatSeeds) {
                const { id, messages, ...chatData } = chat;
                
                // Import chat thread
                const chatRef = db.collection('chats').doc(id);
                await chatRef.set(convertDates({
                    ...chatData,
                    createdAt: admin.firestore.Timestamp.fromDate(new Date(chatData.createdAt)),
                    updatedAt: admin.firestore.Timestamp.fromDate(new Date(chatData.updatedAt)),
                    lastMessageTime: admin.firestore.Timestamp.fromDate(new Date(chatData.lastMessageTime))
                }));
                console.log(`  ✅ Imported chat: ${id}`);
                chatsCount++;

                // Import messages
                if (messages && messages.length > 0) {
                    for (const message of messages) {
                        const { id: messageId, ...messageData } = message;
                        await chatRef.collection('messages').doc(messageId).set(convertDates({
                            ...messageData,
                            timestamp: admin.firestore.Timestamp.fromDate(new Date(messageData.timestamp))
                        }));
                    }
                    console.log(`    ↳ Added ${messages.length} messages`);
                }
            }
        } catch (e) {
            console.log('  ⚠️ No chats.json found or error importing chats, skipping...');
        }

        console.log('\n' + '='.repeat(60));
        console.log('\n✅ All seed data imported successfully!\n');
        console.log('Summary:');
        console.log(`  • ${users.length} users`);
        console.log(`  • ${providers.length} providers`);
        console.log(`  • ${services.length} services`);
        console.log(`  • ${orders.length} orders`);
        console.log(`  • ${bookings.length} bookings`);
        console.log(`  • ${disputes.length} disputes`);
        console.log(`  • ${chatsCount} chats`);
        console.log(`  • 3 sample reviews`);
        console.log(`  • ${notificationsCreated} notifications (with feeds & inbox snapshots)`);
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