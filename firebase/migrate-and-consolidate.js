#!/usr/bin/env node

/**
 * Homigoe Data Migration & Consolidation Script
 * 
 * This script:
 * 1. Consolidates users and providers into a unified user collection with roles
 * 2. Simplifies IDs: C1, C2... for customers; P1, P2... for providers
 * 3. Creates comprehensive booking entries with completion dates
 * 4. Links all data together for dashboard analytics
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// Setup Firebase Admin
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8085';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({
    projectId: 'homigoe-admin',
});

const db = admin.firestore();

function readJsonFile(filename) {
    const filePath = path.join(__dirname, 'seed-data', filename);
    const data = fs.readFileSync(filePath, 'utf8');
    return JSON.parse(data);
}

async function migrateData() {
    try {
        console.log('🚀 Starting Data Migration & Consolidation...\n');

        // Read existing seed data
        const users = readJsonFile('users.json');
        const providers = readJsonFile('providers.json');
        const orders = readJsonFile('orders.json');
        const services = readJsonFile('services.json');

        // ==================== PHASE 1: Consolidate Users ====================
        console.log('📋 PHASE 1: Consolidating Users Collection...');

        const userMapping = {}; // Map old IDs to new IDs
        const consolidatedUsers = [];
        let customerCounter = 1;
        let providerCounter = 1;

        // Process customers
        console.log('  Processing customers...');
        for (const user of users) {
            if (user.role === 'customer' || !user.role) {
                const newId = `C${customerCounter}`;
                userMapping[user.uid] = newId;

                consolidatedUsers.push({
                    uid: newId,
                    email: user.email,
                    displayName: user.displayName,
                    phoneNumber: user.phoneNumber,
                    role: 'customer',
                    profile: user.profile,
                    preferences: user.preferences,
                    createdAt: user.createdAt,
                    updatedAt: user.updatedAt,
                    lastLoginAt: user.lastLoginAt,
                    isActive: user.isActive,
                });
                customerCounter++;
            }
        }
        console.log(`    ✅ Created ${customerCounter - 1} customer entries`);

        // Process providers from users collection
        console.log('  Processing provider accounts...');
        for (const user of users) {
            if (user.role === 'provider') {
                const newId = `P${providerCounter}`;
                userMapping[user.uid] = newId;

                consolidatedUsers.push({
                    uid: newId,
                    email: user.email,
                    displayName: user.displayName,
                    phoneNumber: user.phoneNumber,
                    role: 'provider',
                    profile: user.profile,
                    preferences: user.preferences,
                    createdAt: user.createdAt,
                    updatedAt: user.updatedAt,
                    lastLoginAt: user.lastLoginAt,
                    isActive: user.isActive,
                });
                providerCounter++;
            }
        }

        // Merge provider profiles
        console.log('  Merging provider profiles...');
        for (let i = 0; i < providers.length; i++) {
            const newId = `P${providerCounter}`;
            const provider = providers[i];
            userMapping[provider.userId] = newId;

            consolidatedUsers.push({
                uid: newId,
                email: provider.contactInfo.email,
                displayName: provider.businessName,
                phoneNumber: provider.contactInfo.phone,
                role: 'provider',
                profile: {
                    firstName: provider.businessName.split(' ')[0],
                    lastName: provider.businessName.split(' ').slice(1).join(' ') || '',
                    photoURL: 'https://i.pravatar.cc/150?img=' + (100 + i),
                    address: provider.contactInfo.address,
                },
                providerDetails: {
                    businessName: provider.businessName,
                    description: provider.description,
                    serviceCategories: provider.serviceCategories,
                    serviceArea: provider.serviceArea,
                    businessHours: provider.businessHours,
                    isVerified: provider.isVerified,
                    verificationDate: provider.verificationDate,
                    rating: provider.rating,
                    reviewCount: provider.reviewCount,
                    completedJobs: provider.completedJobs,
                    responseTime: provider.responseTime,
                    acceptanceRate: provider.acceptanceRate,
                    portfolio: provider.portfolio,
                    certifications: provider.certifications,
                    insurance: provider.insurance,
                    pricing: provider.pricing,
                    teamSize: provider.teamSize,
                    yearsInBusiness: provider.yearsInBusiness,
                    isAvailable: provider.isAvailable,
                },
                preferences: {
                    language: 'en',
                    currency: 'USD',
                    notifications: {
                        email: true,
                        push: true,
                        sms: false
                    }
                },
                createdAt: provider.createdAt,
                updatedAt: provider.updatedAt,
                isActive: provider.isAvailable,
            });
            providerCounter++;
        }
        console.log(`    ✅ Created ${providerCounter - 1} total provider entries`);

        // Save consolidated users mapping
        const newUsersData = consolidatedUsers;
        fs.writeFileSync(
            path.join(__dirname, 'seed-data', 'users-consolidated.json'),
            JSON.stringify(newUsersData, null, 2)
        );

        // ==================== PHASE 2: Create Bookings ====================
        console.log('\n📅 PHASE 2: Creating & Consolidating Bookings...');

        const consolidatedBookings = [];
        const bookingDateRanges = {
            completed: {
                start: new Date('2025-09-01'),
                end: new Date('2025-10-27')
            }
        };

        // Map old order data to new structure
        for (let i = 0; i < orders.length; i++) {
            const order = orders[i];
            const newCustomerId = userMapping[order.customerId] || 'C1';
            const newProviderId = userMapping[order.providerId] || 'P1';

            // Distribute completion dates across the range
            const daysSinceStart = Math.floor((i / orders.length) * 57); // 57 days range
            const completedDate = new Date(bookingDateRanges.completed.start);
            completedDate.setDate(completedDate.getDate() + daysSinceStart);

            consolidatedBookings.push({
                id: `BK${String(i + 1).padStart(3, '0')}`,
                customerId: newCustomerId,
                customerName: order.customerName,
                customerEmail: order.customerEmail,
                providerId: newProviderId,
                providerName: order.providerName,
                serviceId: order.serviceId,
                serviceName: order.serviceName,
                serviceCategory: order.serviceCategory,
                status: 'completed',
                paymentStatus: 'paid',
                scheduledDate: order.scheduledDate,
                scheduledTimeSlot: order.scheduledTimeSlot,
                completedAt: completedDate.toISOString(),
                address: order.address,
                pricing: order.pricing,
                requirements: order.requirements,
                requirementImages: order.requirementImages,
                evidenceImages: order.evidenceImages,
                specialInstructions: order.specialInstructions,
                rating: order.rating,
                review: order.review,
                createdAt: order.createdAt,
            });
        }

        // Create additional bookings for analytics
        console.log('  Creating additional booking entries for analytics...');
        const serviceCategories = ['cleaning', 'plumbing', 'electrical', 'gardening', 'painting'];
        const bookingCount = 50; // Additional bookings to create

        for (let i = 0; i < bookingCount; i++) {
            const customerId = `C${(i % 5) + 1}`;
            const providerId = `P${(i % 4) + 1}`;
            const category = serviceCategories[i % serviceCategories.length];

            const daysAgo = Math.floor(Math.random() * 57); // Random day in last 57 days
            const completedDate = new Date();
            completedDate.setDate(completedDate.getDate() - daysAgo);

            consolidatedBookings.push({
                id: `BK${String(orders.length + i + 1).padStart(3, '0')}`,
                customerId,
                customerName: `Customer ${i + 1}`,
                customerEmail: `customer${i + 1}@example.com`,
                providerId,
                providerName: `Provider ${i + 1}`,
                serviceId: `service_${i + 1}`,
                serviceName: `${category.charAt(0).toUpperCase() + category.slice(1)} Service`,
                serviceCategory: category,
                status: 'completed',
                paymentStatus: 'paid',
                scheduledDate: completedDate.toISOString(),
                scheduledTimeSlot: `${String(Math.floor(Math.random() * 17) + 8).padStart(2, '0')}:00-${String(Math.floor(Math.random() * 17) + 9).padStart(2, '0')}:00`,
                completedAt: completedDate.toISOString(),
                address: {
                    city: ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix'][i % 5],
                    state: ['NY', 'CA', 'IL', 'TX', 'AZ'][i % 5],
                },
                pricing: {
                    basePrice: Math.floor(Math.random() * 200) + 50,
                    subtotal: Math.floor(Math.random() * 200) + 50,
                    tax: Math.floor(Math.random() * 50) + 5,
                    total: Math.floor(Math.random() * 250) + 60,
                    currency: 'USD',
                },
                rating: Math.floor(Math.random() * 2) + 4, // 4 or 5
                createdAt: completedDate.toISOString(),
            });
        }

        console.log(`    ✅ Created ${consolidatedBookings.length} total booking entries`);

        // Save bookings
        fs.writeFileSync(
            path.join(__dirname, 'seed-data', 'bookings-consolidated.json'),
            JSON.stringify(consolidatedBookings, null, 2)
        );

        // ==================== PHASE 3: Update Services ====================
        console.log('\n🛠️  PHASE 3: Consolidating Services...');

        const consolidatedServices = services.map((service, idx) => ({
            ...service,
            id: `SVC${String(idx + 1).padStart(2, '0')}`,
        }));

        fs.writeFileSync(
            path.join(__dirname, 'seed-data', 'services-consolidated.json'),
            JSON.stringify(consolidatedServices, null, 2)
        );
        console.log(`    ✅ Consolidated ${consolidatedServices.length} services`);

        // ==================== PHASE 4: Import to Firestore ====================
        console.log('\n🔥 PHASE 4: Importing to Firestore...');

        // Clear existing collections
        console.log('  Clearing existing collections...');
        await clearCollection('users');
        await clearCollection('bookings');
        await clearCollection('services');

        // Import users
        console.log('  Importing consolidated users...');
        const userBatch = db.batch();
        for (let i = 0; i < consolidatedUsers.length; i++) {
            const user = consolidatedUsers[i];
            const userRef = db.collection('users').doc(user.uid);
            userBatch.set(userRef, user);

            if ((i + 1) % 100 === 0) {
                await userBatch.commit();
                console.log(`    ✓ Imported ${i + 1} users`);
            }
        }
        if (consolidatedUsers.length % 100 !== 0) {
            await userBatch.commit();
        }
        console.log(`    ✅ Imported all users`);

        // Import bookings
        console.log('  Importing bookings...');
        const bookingBatch = db.batch();
        for (let i = 0; i < consolidatedBookings.length; i++) {
            const booking = consolidatedBookings[i];
            const bookingRef = db.collection('bookings').doc(booking.id);
            bookingBatch.set(bookingRef, booking);

            if ((i + 1) % 100 === 0) {
                await bookingBatch.commit();
                console.log(`    ✓ Imported ${i + 1} bookings`);
            }
        }
        if (consolidatedBookings.length % 100 !== 0) {
            await bookingBatch.commit();
        }
        console.log(`    ✅ Imported all bookings`);

        // Import services
        console.log('  Importing services...');
        const serviceBatch = db.batch();
        for (const service of consolidatedServices) {
            const serviceRef = db.collection('services').doc(service.id);
            serviceBatch.set(serviceRef, service);
        }
        await serviceBatch.commit();
        console.log(`    ✅ Imported all services`);

        console.log('\n✅ Data Migration Complete!\n');
        console.log('Summary:');
        console.log(`  • Users: ${consolidatedUsers.length} (customers + providers)`);
        console.log(`  • Bookings: ${consolidatedBookings.length} completed`);
        console.log(`  • Services: ${consolidatedServices.length}`);
        console.log('\nNew ID Scheme:');
        console.log(`  • Customers: C1, C2, C3, ...`);
        console.log(`  • Providers: P1, P2, P3, ...`);
        console.log(`  • Bookings: BK001, BK002, ...`);
        console.log(`  • Services: SVC01, SVC02, ...`);

        process.exit(0);
    } catch (error) {
        console.error('❌ Migration failed:', error);
        process.exit(1);
    }
}

async function clearCollection(collectionName) {
    const collection = db.collection(collectionName);
    const snapshot = await collection.get();

    if (snapshot.empty) return;

    const batch = db.batch();
    snapshot.docs.forEach(doc => {
        batch.delete(doc.ref);
    });

    await batch.commit();
}

migrateData();