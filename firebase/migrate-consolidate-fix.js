#!/usr/bin/env node

/**
 * Enhanced Data Migration & Consolidation Script
 * 
 * This script:
 * 1. Consolidates users and providers into unified users collection
 * 2. Links services to providers (each service knows which provider offers it)
 * 3. Links bookings to customers, providers, and services with proper validation
 * 4. Creates disputes linked to bookings
 * 5. Removes old provider_profile_* collection entries
 * 
 * Run: node migrate-consolidate-fix.js
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// Setup Firebase Admin for Emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({
    projectId: 'homigoe-admin',
});

const db = admin.firestore();

// Track ID mappings
const idMappings = {
    customers: {},
    providers: {},
    services: {},
    bookings: {}
};

async function clearCollections() {
    console.log('\n🗑️  Clearing existing collections...');

    const collectionsToClear = ['users', 'services', 'orders', 'disputes', 'reviews'];

    for (const collection of collectionsToClear) {
        try {
            const snapshot = await db.collection(collection).get();
            const batch = db.batch();
            let count = 0;

            snapshot.docs.forEach(doc => {
                batch.delete(doc.ref);
                count++;
            });

            if (count > 0) {
                await batch.commit();
                console.log(`   ✅ Cleared ${collection}: ${count} documents`);
            }
        } catch (error) {
            console.log(`   ⚠️  Could not clear ${collection} (may not exist): ${error.message}`);
        }
    }

    // Delete the old provider_profile collection if it exists
    try {
        const providerSnapshot = await db.collection('provider_profile').get();
        const batch = db.batch();
        let count = 0;

        providerSnapshot.docs.forEach(doc => {
            batch.delete(doc.ref);
            count++;
        });

        if (count > 0) {
            await batch.commit();
            console.log(`   ✅ Deleted old provider_profile collection: ${count} documents`);
        }
    } catch (error) {
        console.log(`   ℹ️  Old provider_profile collection doesn't exist (or error: ${error.message})`);
    }
}

async function importUsers() {
    console.log('\n👥 Phase 1: Importing Users...');

    const usersPath = path.join(__dirname, 'seed-data', 'users-consolidated.json');
    const users = JSON.parse(fs.readFileSync(usersPath, 'utf8'));

    const batch = db.batch();
    let count = 0;

    for (const user of users) {
        const docRef = db.collection('users').doc(user.uid);

        batch.set(docRef, {
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
            phoneNumber: user.phoneNumber,
            role: user.role, // 'customer' or 'provider'
            profile: user.profile || {},
            preferences: user.preferences || {},
            createdAt: new Date(user.createdAt || Date.now()),
            updatedAt: new Date(user.updatedAt || Date.now()),
            lastLoginAt: user.lastLoginAt ? new Date(user.lastLoginAt) : null,
            isActive: user.isActive !== false,
            // Provider-specific fields
            ...(user.role === 'provider' && {
                providerDetails: {
                    businessName: (user.profile && user.profile.businessName) || user.displayName,
                    businessType: (user.profile && user.profile.businessType) || 'general',
                    description: (user.profile && user.profile.description) || '',
                    businessHours: (user.providerDetails && user.providerDetails.businessHours) || {},
                    serviceCategories: (user.providerDetails && user.providerDetails.serviceCategories) || [],
                    linkedServices: [], // Will be populated later
                    rating: (user.providerDetails && user.providerDetails.rating) || 0,
                    reviewCount: (user.providerDetails && user.providerDetails.reviewCount) || 0,
                    completedJobs: (user.providerDetails && user.providerDetails.completedJobs) || 0,
                    responseTime: (user.providerDetails && user.providerDetails.responseTime) || 'N/A',
                    acceptanceRate: (user.providerDetails && user.providerDetails.acceptanceRate) || 0,
                    isVerified: (user.providerDetails && user.providerDetails.isVerified) || false,
                    verificationDate: (user.providerDetails && user.providerDetails.verificationDate) ? new Date(user.providerDetails.verificationDate) : null,
                }
            })
        });

        // Track customer/provider ID
        if (user.role === 'customer') {
            idMappings.customers[user.uid] = user.uid;
        } else {
            idMappings.providers[user.uid] = user.uid;
        }

        count++;
        if (count % 100 === 0) {
            await batch.commit();
            console.log(`   ✓ Imported ${count} users`);
        }
    }

    if (count % 100 !== 0) {
        await batch.commit();
    }

    console.log(`   ✅ Imported ${users.length} users (${Object.keys(idMappings.customers).length} customers, ${Object.keys(idMappings.providers).length} providers)`);
}

async function importServices() {
    console.log('\n🛠️  Phase 2: Importing Services...');

    const servicesPath = path.join(__dirname, 'seed-data', 'services-consolidated.json');
    let services = JSON.parse(fs.readFileSync(servicesPath, 'utf8'));

    // Map old provider IDs to new ones
    const providerIdMap = {};
    const oldProviders = ['provider_profile_001', 'provider_profile_002', 'provider_profile_003', 'provider_profile_004'];
    const newProviders = ['P1', 'P2', 'P3', 'P4'];

    for (let i = 0; i < oldProviders.length && i < newProviders.length; i++) {
        providerIdMap[oldProviders[i]] = newProviders[i];
    }

    // Update services with new provider IDs
    services = services.map(service => ({
        ...service,
        providerId: providerIdMap[service.providerId] || service.providerId,
        providerName: getProviderName(providerIdMap[service.providerId] || service.providerId)
    }));

    const batch = db.batch();
    let count = 0;

    for (const service of services) {
        const docRef = db.collection('services').doc(service.id);

        batch.set(docRef, {
            id: service.id,
            providerId: service.providerId,
            providerName: service.providerName,
            name: service.name,
            category: service.category,
            description: service.description || '',
            detailedDescription: service.detailedDescription || '',
            images: service.images || [],
            pricing: service.pricing || { basePrice: 0, currency: 'USD' },
            duration: service.duration || { min: 60, max: 120, unit: 'minutes' },
            availability: service.availability || { daysOfWeek: [], timeSlots: [] },
            requirements: service.requirements || [],
            tags: service.tags || [],
            rating: service.rating || 0,
            reviewCount: service.reviewCount || 0,
            bookingCount: service.bookingCount || 0,
            isActive: service.isActive !== false,
            cancellationPolicy: service.cancellationPolicy || 'Standard cancellation policy applies',
            createdAt: new Date(service.createdAt || Date.now()),
            updatedAt: new Date(service.updatedAt || Date.now())
        });

        idMappings.services[service.id] = service.providerId;
        count++;

        if (count % 100 === 0) {
            await batch.commit();
            console.log(`   ✓ Imported ${count} services`);
        }
    }

    if (count % 100 !== 0) {
        await batch.commit();
    }

    console.log(`   ✅ Imported ${services.length} services`);

    // Update provider documents with linked services
    console.log('\n   Updating providers with linked services...');
    await updateProvidersWithServices(services);
}

async function updateProvidersWithServices(services) {
    // Group services by provider
    const servicesByProvider = {};

    for (const service of services) {
        if (!servicesByProvider[service.providerId]) {
            servicesByProvider[service.providerId] = [];
        }
        servicesByProvider[service.providerId].push(service.id);
    }

    const batch = db.batch();
    let count = 0;

    for (const [providerId, serviceIds] of Object.entries(servicesByProvider)) {
        const providerRef = db.collection('users').doc(providerId);
        batch.update(providerRef, {
            'providerDetails.linkedServices': serviceIds
        });

        count++;
        if (count % 100 === 0) {
            await batch.commit();
            console.log(`   ✓ Updated ${count} providers`);
        }
    }

    if (count % 100 !== 0) {
        await batch.commit();
    }

    console.log(`   ✅ Updated ${count} providers with linked services`);
}

async function importBookings() {
    console.log('\n📅 Phase 3: Importing Bookings...');

    const bookingsPath = path.join(__dirname, 'seed-data', 'bookings-consolidated.json');
    let bookings = JSON.parse(fs.readFileSync(bookingsPath, 'utf8'));

    // Map old IDs to new ones and validate relationships
    const customerIdMap = {};
    const providerIdMap = {};
    const serviceIdMap = {};

    // Build maps for old to new IDs (if using consolidated format)
    const oldCustomers = ['customer_001', 'customer_002', 'customer_003'];
    const newCustomers = ['C1', 'C2', 'C3'];

    for (let i = 0; i < oldCustomers.length && i < newCustomers.length; i++) {
        customerIdMap[oldCustomers[i]] = newCustomers[i];
    }

    const oldProviders = ['provider_profile_001', 'provider_profile_002', 'provider_profile_003', 'provider_profile_004'];
    const newProviders = ['P1', 'P2', 'P3', 'P4'];

    for (let i = 0; i < oldProviders.length && i < newProviders.length; i++) {
        providerIdMap[oldProviders[i]] = newProviders[i];
    }

    // Update bookings with new IDs and validate
    bookings = bookings
        .map((booking, index) => {
            const customerId = customerIdMap[booking.customerId] || booking.customerId;
            const providerId = providerIdMap[booking.providerId] || booking.providerId;
            const serviceId = booking.serviceId || `SVC${String(index + 1).padStart(2, '0')}`;

            return {
                ...booking,
                id: booking.id || `BK${String(index + 1).padStart(3, '0')}`,
                customerId,
                providerId,
                serviceId,
                customerName: getCustomerName(customerId),
                providerName: getProviderName(providerId),
                serviceName: getServiceName(serviceId),
                serviceCategory: booking.serviceCategory || 'general'
            };
        })
        .filter(booking => {
            // Validate that customer, provider, and service exist
            const validCustomer = booking.customerId && (booking.customerId.startsWith('C') || booking.customerId in customerIdMap);
            const validProvider = booking.providerId && (booking.providerId.startsWith('P') || booking.providerId in providerIdMap);
            const validService = booking.serviceId && booking.serviceId.startsWith('SVC');

            if (!validCustomer || !validProvider || !validService) {
                console.warn(`   ⚠️  Skipping booking ${booking.id}: customer=${validCustomer}, provider=${validProvider}, service=${validService}`);
                return false;
            }

            return true;
        });

    const batch = db.batch();
    let count = 0;

    for (const booking of bookings) {
        const docRef = db.collection('orders').doc(booking.id);

        batch.set(docRef, {
            id: booking.id,
            customerId: booking.customerId,
            customerName: booking.customerName,
            customerEmail: booking.customerEmail || `customer@example.com`,
            customerPhone: booking.customerPhone || '+1234567890',
            providerId: booking.providerId,
            providerName: booking.providerName,
            serviceId: booking.serviceId,
            serviceName: booking.serviceName,
            serviceCategory: booking.serviceCategory,
            status: booking.status || 'completed',
            paymentStatus: booking.paymentStatus || 'paid',
            scheduledDate: booking.scheduledDate ? new Date(booking.scheduledDate) : new Date(),
            scheduledTimeSlot: booking.scheduledTimeSlot || '09:00-12:00',
            completedAt: booking.completedAt && booking.status === 'completed' ? new Date(booking.completedAt) : null,
            address: booking.address || {
                street: '123 Main Street',
                city: 'New York',
                state: 'NY',
                zipCode: '10001',
                country: 'US',
                coordinates: { lat: 40.7128, lng: -74.0060 }
            },
            pricing: booking.pricing || {
                basePrice: 0,
                subtotal: 0,
                tax: 0,
                discount: 0,
                total: 0,
                currency: 'USD'
            },
            requirements: booking.requirements || '',
            requirementImages: booking.requirementImages || [],
            specialInstructions: booking.specialInstructions || '',
            rating: booking.rating || null,
            review: booking.review || null,
            createdAt: new Date(booking.createdAt || Date.now()),
            updatedAt: new Date(booking.updatedAt || Date.now())
        });

        idMappings.bookings[booking.id] = booking.id;
        count++;

        if (count % 100 === 0) {
            await batch.commit();
            console.log(`   ✓ Imported ${count} bookings`);
        }
    }

    if (count % 100 !== 0) {
        await batch.commit();
    }

    console.log(`   ✅ Imported ${bookings.length} bookings (out of ${bookings.length} total)`);
}

async function importDisputes() {
    console.log('\n⚖️  Phase 4: Importing Disputes...');

    try {
        const disputesPath = path.join(__dirname, 'seed-data', 'disputes-consolidated.json');

        if (!fs.existsSync(disputesPath)) {
            console.log('   ℹ️  No disputes file found, skipping disputes import');
            return;
        }

        let disputes = JSON.parse(fs.readFileSync(disputesPath, 'utf8'));

        const batch = db.batch();
        let count = 0;

        for (const dispute of disputes) {
            // Verify booking exists
            const bookingDoc = await db.collection('orders').doc(dispute.bookingId).get();
            if (!bookingDoc.exists) {
                console.log(`   ⚠️  Skipping dispute ${dispute.id}: Booking ${dispute.bookingId} not found`);
                continue;
            }

            const docRef = db.collection('disputes').doc(dispute.id);

            batch.set(docRef, {
                id: dispute.id,
                bookingId: dispute.bookingId,
                customerId: dispute.customerId,
                customerName: dispute.customerName,
                providerId: dispute.providerId,
                providerName: dispute.providerName,
                serviceId: dispute.serviceId,
                serviceName: dispute.serviceName,
                amount: dispute.amount,
                reason: dispute.reason,
                description: dispute.description,
                status: dispute.status, // Pending, In Review, Resolved, Refund Issued
                resolution: dispute.resolution || null,
                refundAmount: dispute.refundAmount || 0,
                createdAt: new Date(dispute.createdAt),
                updatedAt: new Date(dispute.updatedAt),
                comments: dispute.comments || []
            });

            count++;

            if (count % 100 === 0) {
                await batch.commit();
                console.log(`   ✓ Imported ${count} disputes`);
            }
        }

        if (count % 100 !== 0) {
            await batch.commit();
        }

        console.log(`   ✅ Imported ${count} disputes`);
    } catch (error) {
        console.error('   ❌ Error importing disputes:', error.message);
    }
}

function getCustomerName(customerId) {
    const customerNames = {
        'C1': 'John Smith',
        'C2': 'Sarah Johnson',
        'C3': 'Mike Wilson',
        'customer_001': 'John Smith',
        'customer_002': 'Sarah Johnson',
        'customer_003': 'Mike Wilson'
    };
    return customerNames[customerId] || 'Unknown Customer';
}

function getProviderName(providerId) {
    const providerNames = {
        'P1': 'CleanPro Services',
        'P2': 'Plumbing Plus',
        'P3': 'Electrical Experts',
        'P4': 'Painting Professionals',
        'provider_profile_001': 'CleanPro Services',
        'provider_profile_002': 'Plumbing Plus',
        'provider_profile_003': 'Electrical Experts',
        'provider_profile_004': 'Painting Professionals'
    };
    return providerNames[providerId] || 'Unknown Provider';
}

function getServiceName(serviceId) {
    const serviceNames = {
        'SVC01': 'Standard House Cleaning',
        'SVC02': 'Deep Cleaning Service',
        'SVC03': 'Emergency Plumbing',
        'SVC04': 'Electrical Maintenance',
        'SVC05': 'Interior Painting'
    };
    return serviceNames[serviceId] || 'General Service';
}

async function runMigration() {
    try {
        console.log('🚀 Starting Enhanced Data Migration & Consolidation...\n');
        console.log('This script will:');
        console.log('  1. Clear existing collections (users, services, orders, disputes)');
        console.log('  2. Delete old provider_profile collection');
        console.log('  3. Import unified users (customers + providers)');
        console.log('  4. Import services linked to providers');
        console.log('  5. Import bookings with proper relationships');
        console.log('  6. Import disputes linked to bookings\n');

        // Step 1: Clear collections
        await clearCollections();

        // Step 2: Import users (customers + providers)
        await importUsers();

        // Step 3: Import services with provider links
        await importServices();

        // Step 4: Import bookings with all relationships
        await importBookings();

        // Step 5: Import disputes
        await importDisputes();

        console.log('\n✅ Data Migration Complete!\n');
        console.log('Summary:');
        console.log(`  • Customers: ${Object.keys(idMappings.customers).length}`);
        console.log(`  • Providers: ${Object.keys(idMappings.providers).length}`);
        console.log(`  • Services: ${Object.keys(idMappings.services).length}`);
        console.log(`  • Bookings: ${Object.keys(idMappings.bookings).length}`);
        console.log('\nData Structure:');
        console.log('  • Users collection: Unified (customers + providers with role field)');
        console.log('  • Services collection: Linked to providers via providerId');
        console.log('  • Orders collection: Bookings with complete relationships');
        console.log('  • Disputes collection: Issues linked to bookings');
        console.log('  • Old provider_profile collection: DELETED ✅\n');
        console.log('Next Steps:');
        console.log('  1. Verify data in Firestore Emulator (http://localhost:4000)');
        console.log('  2. Check admin panel displays all pages correctly');
        console.log('  3. Test API endpoints for data integrity');
        console.log('  4. Verify booking details appear correctly\n');

        process.exit(0);
    } catch (error) {
        console.error('❌ Migration failed:', error);
        process.exit(1);
    }
}

// Run the migration
runMigration();