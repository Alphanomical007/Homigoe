const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// ⚠️  MUST SET EMULATOR BEFORE INITIALIZING ADMIN SDK
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';

// Initialize Firebase Admin
// ⚠️  CRITICAL: Must match the project ID in .firebaserc (homigoe-admin)
admin.initializeApp({
    projectId: 'homigoe-admin',
    databaseURL: 'http://localhost:9000?ns=homigoe-admin'
});

// Get Firestore reference
const db = admin.firestore();

// ============================================================================
// STEP 1: DELETE ALL COLLECTIONS
// ============================================================================
async function deleteAllCollections() {
    console.log('\n🗑️  Step 1: Clearing all collections...\n');

    const collectionsToDelete = [
        'users', 'services', 'orders', 'bookings',
        'disputes', 'providers', 'reviews', 'admins'
    ];

    for (const colName of collectionsToDelete) {
        try {
            const snapshot = await db.collection(colName).get();

            if (snapshot.size === 0) {
                console.log(`   ℹ️  ${colName}: already empty`);
                continue;
            }

            const batch = db.batch();
            snapshot.docs.forEach(doc => batch.delete(doc.ref));
            await batch.commit();

            console.log(`   ✅ Deleted ${colName}: ${snapshot.size} documents`);
        } catch (error) {
            console.log(`   ⚠️  ${colName}: ${error.message}`);
        }
    }
}

// ============================================================================
// STEP 2: IMPORT USERS (CUSTOMERS + PROVIDERS)
// ============================================================================
async function importUsers() {
    console.log('\n👥 Step 2: Importing Users (Customers + Providers)...\n');

    const usersPath = path.join(__dirname, 'seed-data', 'users-consolidated.json');
    const usersData = JSON.parse(fs.readFileSync(usersPath, 'utf8'));

    const batch = db.batch();
    let customerCount = 0;
    let providerCount = 0;

    for (const user of usersData) {
        const docRef = db.collection('users').doc(user.uid);

        batch.set(docRef, {
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
            phoneNumber: user.phoneNumber || null,
            photoURL: user.photoURL || null,
            role: user.role,
            profile: user.profile || {},
            preferences: user.preferences || {},
            createdAt: new Date(user.createdAt || Date.now()),
            updatedAt: new Date(user.updatedAt || Date.now()),
            lastLoginAt: user.lastLoginAt ? new Date(user.lastLoginAt) : null,
            isActive: user.isActive !== false,
            ...(user.role === 'provider' && {
                providerDetails: {
                    businessName: (user.profile && user.profile.businessName) || user.displayName,
                    businessType: (user.profile && user.profile.businessType) || 'general',
                    description: (user.profile && user.profile.description) || '',
                    businessHours: (user.providerDetails && user.providerDetails.businessHours) || {},
                    serviceCategories: (user.providerDetails && user.providerDetails.serviceCategories) || [],
                    linkedServices: [],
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

        if (user.role === 'customer') customerCount++;
        else if (user.role === 'provider') providerCount++;
    }

    await batch.commit();
    console.log(`   ✅ Imported ${customerCount} customers and ${providerCount} providers`);
}

// ============================================================================
// STEP 3: IMPORT SERVICES
// ============================================================================
async function importServices() {
    console.log('\n🛠️  Step 3: Importing Services...\n');

    const servicesPath = path.join(__dirname, 'seed-data', 'services-consolidated.json');
    const servicesData = JSON.parse(fs.readFileSync(servicesPath, 'utf8'));

    const batch = db.batch();

    for (const service of servicesData) {
        const docRef = db.collection('services').doc(service.id);

        batch.set(docRef, {
            id: service.id,
            name: service.name,
            category: service.category,
            description: service.description || '',
            providerId: service.providerId,
            pricing: service.pricing || {},
            availability: service.availability || {},
            rating: service.rating || 0,
            reviewCount: service.reviewCount || 0,
            isActive: service.isActive !== false,
            createdAt: new Date(service.createdAt || Date.now()),
            updatedAt: new Date(service.updatedAt || Date.now())
        });
    }

    await batch.commit();
    console.log(`   ✅ Imported ${servicesData.length} services`);

    // Update providers with linkedServices
    // Map old provider IDs to new ones
    const providerIdMap = {
        'provider_profile_001': 'P1',
        'provider_profile_002': 'P2',
        'provider_profile_003': 'P3',
        'provider_profile_004': 'P4',
        'provider_profile_005': 'P5',
        'provider_profile_006': 'P6'
    };

    const providerServices = {};
    for (const service of servicesData) {
        const newProviderId = providerIdMap[service.providerId] || service.providerId;
        if (!providerServices[newProviderId]) {
            providerServices[newProviderId] = [];
        }
        providerServices[newProviderId].push(service.id);
    }

    const updateBatch = db.batch();
    for (const [providerId, serviceIds] of Object.entries(providerServices)) {
        // Check if provider exists first
        const providerDoc = await db.collection('users').doc(providerId).get();
        if (providerDoc.exists) {
            const providerRef = db.collection('users').doc(providerId);
            updateBatch.update(providerRef, {
                'providerDetails.linkedServices': serviceIds
            });
        } else {
            console.log(`   ⚠️  Provider ${providerId} not found, skipping linkedServices update`);
        }
    }

    await updateBatch.commit();
    console.log(`   ✅ Updated ${Object.keys(providerServices).length} providers with linked services`);
}

// ============================================================================
// STEP 4: IMPORT ORDERS (BOOKINGS) WITH VARIED STATUSES
// ============================================================================
async function importOrders() {
    console.log('\n📅 Step 4: Importing Orders (Bookings)...\n');

    // Generate diverse bookings
    const bookings = generateDiverseBookings();

    const batch = db.batch();
    let completed = 0,
        pending = 0,
        confirmed = 0,
        inProgress = 0,
        cancelled = 0;

    for (const booking of bookings) {
        const docRef = db.collection('orders').doc(booking.id);

        batch.set(docRef, {
            id: booking.id,
            customerId: booking.customerId,
            customerName: booking.customerName,
            customerEmail: booking.customerEmail,
            customerPhone: booking.customerPhone,
            providerId: booking.providerId,
            providerName: booking.providerName,
            serviceId: booking.serviceId,
            serviceName: booking.serviceName,
            serviceCategory: booking.serviceCategory,
            status: booking.status,
            paymentStatus: booking.paymentStatus,
            scheduledDate: new Date(booking.scheduledDate),
            scheduledTimeSlot: booking.scheduledTimeSlot,
            completedAt: booking.completedAt ? new Date(booking.completedAt) : null,
            address: booking.address,
            pricing: booking.pricing,
            requirements: booking.requirements || '',
            requirementImages: booking.requirementImages || [],
            specialInstructions: booking.specialInstructions || '',
            rating: booking.rating || null,
            review: booking.review || null,
            createdAt: new Date(booking.createdAt),
            updatedAt: new Date(booking.updatedAt)
        });

        // Count by status
        switch (booking.status) {
            case 'completed':
                completed++;
                break;
            case 'pending':
                pending++;
                break;
            case 'confirmed':
                confirmed++;
                break;
            case 'in_progress':
                inProgress++;
                break;
            case 'cancelled':
                cancelled++;
                break;
        }
    }

    await batch.commit();
    console.log(`   ✅ Imported ${bookings.length} bookings:`);
    console.log(`      • Completed: ${completed}`);
    console.log(`      • In Progress: ${inProgress}`);
    console.log(`      • Confirmed: ${confirmed}`);
    console.log(`      • Pending: ${pending}`);
    console.log(`      • Cancelled: ${cancelled}`);
}

// ============================================================================
// STEP 5: IMPORT DISPUTES
// ============================================================================
async function importDisputes() {
    console.log('\n⚖️  Step 5: Importing Disputes...\n');

    const disputesPath = path.join(__dirname, 'seed-data', 'disputes-consolidated.json');

    if (!fs.existsSync(disputesPath)) {
        console.log('   ℹ️  No disputes file found, skipping');
        return;
    }

    const disputesData = JSON.parse(fs.readFileSync(disputesPath, 'utf8'));
    const batch = db.batch();

    for (const dispute of disputesData) {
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
            status: dispute.status,
            resolution: dispute.resolution || null,
            refundAmount: dispute.refundAmount || 0,
            createdAt: new Date(dispute.createdAt),
            updatedAt: new Date(dispute.updatedAt),
            comments: dispute.comments || []
        });
    }

    await batch.commit();
    console.log(`   ✅ Imported ${disputesData.length} disputes`);
}

// ============================================================================
// HELPER: GENERATE DIVERSE BOOKINGS
// ============================================================================
function generateDiverseBookings() {
    const customers = [{
            id: 'C1',
            name: 'John Smith',
            email: 'john.smith@example.com',
            phone: '+1234567890',
            address: { street: '123 Main Street', city: 'New York', state: 'NY', zipCode: '10001', country: 'US' }
        },
        {
            id: 'C2',
            name: 'Sarah Johnson',
            email: 'sarah.johnson@example.com',
            phone: '+1234567891',
            address: { street: '456 Oak Avenue', city: 'Los Angeles', state: 'CA', zipCode: '90001', country: 'US' }
        },
        {
            id: 'C3',
            name: 'Mike Wilson',
            email: 'mike.wilson@example.com',
            phone: '+1234567892',
            address: { street: '789 Pine Road', city: 'Chicago', state: 'IL', zipCode: '60601', country: 'US' }
        }
    ];

    const providers = [
        { id: 'P1', name: 'CleanPro Services' },
        { id: 'P2', name: 'Plumbing Plus' },
        { id: 'P3', name: 'Electrical Experts' },
        { id: 'P4', name: 'Painting Professionals' },
        { id: 'P5', name: 'HVAC Specialists' },
        { id: 'P6', name: 'General Maintenance' }
    ];

    const services = [
        { id: 'SVC01', name: 'Standard House Cleaning', category: 'cleaning', price: 120 },
        { id: 'SVC02', name: 'Emergency Plumbing Repair', category: 'plumbing', price: 200 },
        { id: 'SVC03', name: 'Electrical Maintenance', category: 'electrical', price: 180 },
        { id: 'SVC04', name: 'Interior Painting', category: 'painting', price: 250 },
        { id: 'SVC05', name: 'General Maintenance', category: 'maintenance', price: 150 }
    ];

    const providerServiceMap = {
        'P1': ['SVC01'],
        'P2': ['SVC02'],
        'P3': ['SVC03'],
        'P4': ['SVC04'],
        'P5': ['SVC05'],
        'P6': ['SVC01', 'SVC02', 'SVC03']
    };

    const bookings = [];
    let bookingId = 1;

    // Distribution: 20 completed, 15 in_progress (active), 20 pending, 3 confirmed, 2 cancelled
    const statusDistribution = [
        { status: 'completed', count: 20, paymentStatus: 'paid', needsRating: true, needsCompletedAt: true },
        { status: 'in_progress', count: 15, paymentStatus: 'paid', needsRating: false, needsCompletedAt: false },
        { status: 'pending', count: 20, paymentStatus: 'pending', needsRating: false, needsCompletedAt: false },
        { status: 'confirmed', count: 3, paymentStatus: 'paid', needsRating: false, needsCompletedAt: false },
        { status: 'cancelled', count: 2, paymentStatus: 'refunded', needsRating: false, needsCompletedAt: false }
    ];

    const now = new Date();

    for (const dist of statusDistribution) {
        for (let i = 0; i < dist.count; i++) {
            const customerIndex = bookingId % 3;
            const customer = customers[customerIndex];

            const serviceIndex = Math.floor((bookingId - 1) / 3) % 5;
            const service = services[serviceIndex];

            // Find provider for this service
            let provider = null;
            for (const [pid, sids] of Object.entries(providerServiceMap)) {
                if (sids.includes(service.id)) {
                    provider = providers.find(p => p.id === pid);
                    break;
                }
            }

            if (!provider) continue;

            // Calculate dates based on status
            let scheduledDate, completedAt, createdAt;

            if (dist.status === 'completed') {
                // Past bookings
                const daysAgo = Math.floor(Math.random() * 30) + 1;
                scheduledDate = new Date(now);
                scheduledDate.setDate(scheduledDate.getDate() - daysAgo);
                completedAt = new Date(scheduledDate);
                completedAt.setHours(completedAt.getHours() + 3);
                createdAt = new Date(scheduledDate);
                createdAt.setDate(createdAt.getDate() - 2);
            } else if (dist.status === 'in_progress') {
                // Today
                scheduledDate = new Date(now);
                completedAt = null;
                createdAt = new Date(scheduledDate);
                createdAt.setDate(createdAt.getDate() - 1);
            } else if (dist.status === 'confirmed') {
                // Future (1-7 days)
                const daysAhead = Math.floor(Math.random() * 7) + 1;
                scheduledDate = new Date(now);
                scheduledDate.setDate(scheduledDate.getDate() + daysAhead);
                completedAt = null;
                createdAt = new Date(now);
                createdAt.setDate(createdAt.getDate() - 1);
            } else if (dist.status === 'pending') {
                // Future (7-14 days)
                const daysAhead = Math.floor(Math.random() * 7) + 7;
                scheduledDate = new Date(now);
                scheduledDate.setDate(scheduledDate.getDate() + daysAhead);
                completedAt = null;
                createdAt = new Date(now);
            } else { // cancelled
                // Past
                const daysAgo = Math.floor(Math.random() * 15) + 1;
                scheduledDate = new Date(now);
                scheduledDate.setDate(scheduledDate.getDate() - daysAgo);
                completedAt = null;
                createdAt = new Date(scheduledDate);
                createdAt.setDate(createdAt.getDate() - 3);
            }

            const timeSlots = ['08:00-11:00', '09:00-12:00', '10:00-13:00', '14:00-17:00', '15:00-18:00'];
            const timeSlot = timeSlots[Math.floor(Math.random() * timeSlots.length)];

            const rating = dist.needsRating ? (Math.floor(Math.random() * 2) + 4) : null;
            const comments = [
                'Excellent service!', 'Very professional', 'Great work!',
                'Highly recommended', 'Perfect service', 'Good work',
                'Saved my day!', 'Very satisfied', 'Professional and quick', 'Will book again'
            ];

            bookings.push({
                id: `BK${String(bookingId).padStart(3, '0')}`,
                customerId: customer.id,
                customerName: customer.name,
                customerEmail: customer.email,
                customerPhone: customer.phone,
                providerId: provider.id,
                providerName: provider.name,
                serviceId: service.id,
                serviceName: service.name,
                serviceCategory: service.category,
                status: dist.status,
                paymentStatus: dist.paymentStatus,
                scheduledDate: scheduledDate.toISOString(),
                scheduledTimeSlot: timeSlot,
                completedAt: completedAt ? completedAt.toISOString() : null,
                address: customer.address,
                pricing: {
                    basePrice: service.price,
                    subtotal: service.price,
                    tax: Math.round(service.price * 0.08 * 100) / 100,
                    discount: 0,
                    total: Math.round(service.price * 1.08 * 100) / 100,
                    currency: 'USD'
                },
                requirements: `Service requirement for ${service.name}`,
                requirementImages: [],
                specialInstructions: `Special instructions for ${service.category}`,
                rating: rating,
                review: rating ? {
                    rating: rating,
                    comment: comments[Math.floor(Math.random() * comments.length)],
                    createdAt: completedAt ? new Date(new Date(completedAt).getTime() + 3600000).toISOString() : null
                } : null,
                createdAt: createdAt.toISOString(),
                updatedAt: completedAt || now.toISOString()
            });

            bookingId++;
        }
    }

    return bookings;
}

// ============================================================================
// MAIN EXECUTION
// ============================================================================
async function runFullReset() {
    console.log('🚀 HOMIGO FIRESTORE - FULL RESET & IMPORT\n');
    console.log('This will:');
    console.log('  1. Delete ALL existing collections');
    console.log('  2. Import users (customers + providers)');
    console.log('  3. Import services linked to providers');
    console.log('  4. Import 60 diverse bookings (completed, pending, confirmed, in_progress, cancelled)');
    console.log('  5. Import disputes linked to bookings');
    console.log('  6. Remove redundant collections (bookings, providers)\n');

    try {
        await deleteAllCollections();
        await importUsers();
        await importServices();
        await importOrders();
        await importDisputes();

        console.log('\n✅ RESET & IMPORT COMPLETE!\n');
        console.log('📊 Final Data Structure:');
        console.log('  ✓ users: Unified (customers + providers with role field)');
        console.log('  ✓ services: Linked to providers via providerId');
        console.log('  ✓ orders: 60 bookings with varied statuses');
        console.log('  ✓ disputes: Issues linked to specific bookings');
        console.log('\n  ❌ bookings: REMOVED (use orders instead)');
        console.log('  ❌ providers: REMOVED (use users with role=provider)');
        console.log('\n🎉 Your Firestore is now ready with clean, realistic test data!\n');

        // ⚠️  CRITICAL: Wait for Firestore to flush all writes to emulator
        console.log('⏳ Waiting 3 seconds for Firestore to persist data...\n');
        await new Promise(resolve => setTimeout(resolve, 3000));
        console.log('✅ Data should now be visible in Firestore UI!\n');

        process.exit(0);
    } catch (error) {
        console.error('\n❌ Reset failed:', error);
        console.error(error.stack);
        process.exit(1);
    }
}

runFullReset();