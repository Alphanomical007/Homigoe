const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// Configure emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';

// Initialize Firebase Admin
admin.initializeApp({
    projectId: 'homigo-admin',
});

const db = admin.firestore();

// Predefined provider geo-coordinates around NYC for demo realism
const providerLocations = {
    P1: { latitude: 40.7128, longitude: -74.0060, address: '123 Main Street, New York, NY 10001' },
    P2: { latitude: 40.7580, longitude: -73.9855, address: '200 Broadway, New York, NY 10007' },
    P3: { latitude: 40.7484, longitude: -73.9857, address: '350 5th Ave, New York, NY 10118' },
    P4: { latitude: 40.7306, longitude: -73.9352, address: '45 Queens Blvd, Queens, NY 11373' },
    P5: { latitude: 40.7060, longitude: -74.0086, address: '11 Wall Street, New York, NY 10005' },
    P6: { latitude: 40.6782, longitude: -73.9442, address: '800 Flatbush Ave, Brooklyn, NY 11226' },
};

// ============================================================================
// STEP 1: DELETE ALL COLLECTIONS
// ============================================================================
async function deleteAllCollections() {
    console.log('\n🗑️  Step 1: Deleting All Existing Collections...\n');

    const collections = ['users', 'services', 'orders', 'disputes', 'bookings', 'providers', 'dashboard_stats'];

    for (const collectionName of collections) {
        try {
            const collectionRef = db.collection(collectionName);
            const docs = await collectionRef.get();

            let deleted = 0;
            const batch = db.batch();

            for (const doc of docs.docs) {
                batch.delete(doc.ref);
                deleted++;
                if (deleted % 100 === 0) {
                    await batch.commit();
                }
            }

            if (deleted % 100 !== 0) {
                await batch.commit();
            }

            if (deleted > 0) {
                console.log(`   ✅ Deleted ${deleted} documents from "${collectionName}"`);
            }
        } catch (error) {
            // Collection might not exist, that's fine
            console.log(`   ℹ️  Collection "${collectionName}" doesn't exist (skipping)`);
        }
    }
}

// ============================================================================
// STEP 2: IMPORT USERS (CUSTOMERS + PROVIDERS)
// ============================================================================
async function importUsers() {
    console.log('\n👥 Step 2: Importing Users (Customers + Providers)...\n');

    const usersPath = path.join(__dirname, 'seed-data', 'users-consolidated.json');

    if (!fs.existsSync(usersPath)) {
        console.log(`   ❌ File not found: ${usersPath}`);
        throw new Error(`Users file not found: ${usersPath}`);
    }

    const usersData = JSON.parse(fs.readFileSync(usersPath, 'utf8'));
    const batch = db.batch();

    let customerCount = 0,
        providerCount = 0;

    for (const user of usersData) {
        const docRef = db.collection('users').doc(user.uid || user.id);

        const providerLocation = providerLocations[user.uid || user.id];

        const baseData = {
            id: user.uid || user.id,
            name: user.displayName || user.name,
            email: user.email,
            phone: user.phoneNumber || user.phone || '',
            role: user.role || 'customer',
            profileImage: (user.profile && user.profile.photoURL) || user.profileImage || null,
            address: (user.profile && user.profile.address) || user.address || {},
            isActive: user.isActive !== false,
            createdAt: new Date(user.createdAt || new Date()),
            updatedAt: new Date(user.updatedAt || new Date()),
        };

        if (user.role === 'provider') {
            baseData.presenceStatus = 'online';
            baseData.lastSeenAt = new Date();
            if (providerLocation) {
                baseData.location = {
                    latitude: providerLocation.latitude,
                    longitude: providerLocation.longitude,
                    formattedAddress: providerLocation.address,
                };
            }

            baseData.providerDetails = {
                businessName: (user.providerDetails && user.providerDetails.businessName) || user.name || user.displayName,
                businessDescription: (user.providerDetails && user.providerDetails.businessDescription) || '',
                bankDetails: (user.providerDetails && user.providerDetails.bankDetails) || {},
                verificationStatus: (user.providerDetails && user.providerDetails.verificationStatus) || 'pending',
                linkedServices: (user.providerDetails && user.providerDetails.linkedServices) || [],
                documents: (user.providerDetails && user.providerDetails.documents) || [],
                serviceCategories: [],
                serviceArea: providerLocation
                    ? {
                          center: {
                              latitude: providerLocation.latitude,
                              longitude: providerLocation.longitude,
                          },
                          radiusKm: 25,
                      }
                    : null,
            };
        } else {
            baseData.savedAddresses = user.savedAddresses || [];
            baseData.favoriteProviders = user.favoriteProviders || [];
        }

        batch.set(docRef, baseData);

        if (user.role === 'provider') {
            providerCount++;
        } else {
            customerCount++;
        }
    }

    await batch.commit();
    console.log(`   ✅ Imported ${customerCount} customers and ${providerCount} providers (Total: ${usersData.length})`);

    return usersData;
}

// ============================================================================
// STEP 2B: IMPORT SERVICES
// ============================================================================
async function importServices() {
    console.log('\n🔧 Step 2b: Importing Services...\n');

    const servicesPath = path.join(__dirname, 'seed-data', 'services-consolidated.json');

    if (!fs.existsSync(servicesPath)) {
        console.log(`   ❌ File not found: ${servicesPath}`);
        throw new Error(`Services file not found: ${servicesPath}`);
    }

    const servicesData = JSON.parse(fs.readFileSync(servicesPath, 'utf8'));
    const batch = db.batch();

    for (const service of servicesData) {
        const docRef = db.collection('services').doc(service.id);

        batch.set(docRef, {
            id: service.id,
            name: service.name,
            description: service.description || '',
            category: service.category || '',
            providerId: service.providerId || '',
            basePrice: service.basePrice || service.price || 0,
            priceUnit: service.priceUnit || 'fixed',
            duration: service.duration || '',
            availability: service.availability || { monday: true, tuesday: true, wednesday: true, thursday: true, friday: true, saturday: true, sunday: false },
            images: service.images || [],
            completedBookings: 0,
            pendingBookings: 0,
            totalBookings: 0,
            averageRating: service.averageRating || 0,
            reviews: service.reviews || [],
            createdAt: new Date(service.createdAt),
            updatedAt: new Date(service.updatedAt)
        });
    }

    await batch.commit();
    console.log(`   ✅ Imported ${servicesData.length} services`);

    return servicesData;
}

// ============================================================================
// STEP 3: LINK SERVICES TO PROVIDERS
// ============================================================================
async function linkServicesToProviders() {
    console.log('\n🔗 Step 3: Linking Services to Providers...\n');

    const servicesPath = path.join(__dirname, 'seed-data', 'services-consolidated.json');
    const servicesData = JSON.parse(fs.readFileSync(servicesPath, 'utf8'));

    const providerServices = {};
    const providerCategories = {};
    for (const service of servicesData) {
        if (!providerServices[service.providerId]) {
            providerServices[service.providerId] = [];
        }
        providerServices[service.providerId].push(service.id);

        if (!providerCategories[service.providerId]) {
            providerCategories[service.providerId] = new Set();
        }
        if (service.category) {
            providerCategories[service.providerId].add(service.category);
        }
    }

    let updatedCount = 0;
    for (const [providerId, serviceIds] of Object.entries(providerServices)) {
        try {
            const providerDoc = await db.collection('users').doc(providerId).get();
            if (providerDoc.exists) {
                await db.collection('users').doc(providerId).update({
                    'providerDetails.linkedServices': serviceIds,
                    'providerDetails.serviceCategories': Array.from(
                        providerCategories[providerId] || []
                    ),
                });
                updatedCount++;
            } else {
                console.log(`   ⚠️  Provider ${providerId} not found in users collection, skipping linkedServices update`);
            }
        } catch (error) {
            console.log(`   ⚠️  Error updating provider ${providerId}: ${error.message}`);
        }
    }

    console.log(`   ✅ Updated ${updatedCount} providers with linked services`);
}

// ============================================================================
// STEP 4: IMPORT ORDERS (BOOKINGS) WITH VARIED STATUSES
// ============================================================================
async function importOrders() {
    console.log('\n📅 Step 4: Importing Orders (Bookings)...\n');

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
            location: booking.location,
            pricing: booking.pricing,
            requirements: booking.requirements || '',
            requirementImages: booking.requirementImages || [],
            specialInstructions: booking.specialInstructions || '',
            rating: booking.rating || null,
            review: booking.review || null,
            createdAt: new Date(booking.createdAt),
            updatedAt: new Date(booking.updatedAt),
            totalPrice: booking.totalPrice,
        });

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

    console.log('\n📊 Step 4b: Calculating Service Statistics from Bookings...\n');

    const serviceStats = {};

    const servicesPath = path.join(__dirname, 'seed-data', 'services-consolidated.json');
    const servicesData = JSON.parse(fs.readFileSync(servicesPath, 'utf8'));
    for (const service of servicesData) {
        serviceStats[service.id] = {
            completedBookings: 0,
            pendingBookings: 0,
            totalBookings: 0
        };
    }

    for (const booking of bookings) {
        if (serviceStats[booking.serviceId]) {
            serviceStats[booking.serviceId].totalBookings++;

            if (booking.status === 'completed') {
                serviceStats[booking.serviceId].completedBookings++;
            } else if (booking.status === 'pending') {
                serviceStats[booking.serviceId].pendingBookings++;
            }
        }
    }

    const statsUpdateBatch = db.batch();
    for (const [serviceId, stats] of Object.entries(serviceStats)) {
        const serviceRef = db.collection('services').doc(serviceId);
        statsUpdateBatch.update(serviceRef, {
            completedBookings: stats.completedBookings,
            pendingBookings: stats.pendingBookings,
            totalBookings: stats.totalBookings,
            updatedAt: new Date()
        });

        if (stats.completedBookings > 0 || stats.pendingBookings > 0) {
            console.log(`   📊 ${serviceId}: ${stats.completedBookings} completed, ${stats.pendingBookings} pending (Total: ${stats.totalBookings})`);
        }
    }

    await statsUpdateBatch.commit();
    console.log(`   ✅ Updated ${Object.keys(serviceStats).length} services with booking statistics`);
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
    const defaultCenter = { latitude: 40.7128, longitude: -74.0060 };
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

            let provider = null;
            for (const [pid, sids] of Object.entries(providerServiceMap)) {
                if (sids.includes(service.id)) {
                    provider = providers.find(p => p.id === pid);
                    break;
                }
            }

            if (!provider) continue;

            const providerLocation = providerLocations[provider.id] || {
                latitude: defaultCenter.latitude,
                longitude: defaultCenter.longitude,
            };

            const jitterLat = (Math.random() - 0.5) * 0.02;
            const jitterLng = (Math.random() - 0.5) * 0.02;

            let scheduledDate, completedAt, createdAt;

            if (dist.status === 'completed') {
                const daysAgo = Math.floor(Math.random() * 30) + 1;
                scheduledDate = new Date(now);
                scheduledDate.setDate(scheduledDate.getDate() - daysAgo);
                completedAt = new Date(scheduledDate);
                completedAt.setHours(completedAt.getHours() + 3);
                createdAt = new Date(scheduledDate);
                createdAt.setDate(createdAt.getDate() - 2);
            } else if (dist.status === 'in_progress') {
                scheduledDate = new Date(now);
                completedAt = null;
                createdAt = new Date(scheduledDate);
                createdAt.setDate(createdAt.getDate() - 1);
            } else if (dist.status === 'confirmed') {
                const daysAhead = Math.floor(Math.random() * 7) + 1;
                scheduledDate = new Date(now);
                scheduledDate.setDate(scheduledDate.getDate() + daysAhead);
                completedAt = null;
                createdAt = new Date(now);
                createdAt.setDate(createdAt.getDate() - 1);
            } else if (dist.status === 'pending') {
                const daysAhead = Math.floor(Math.random() * 7) + 7;
                scheduledDate = new Date(now);
                scheduledDate.setDate(scheduledDate.getDate() + daysAhead);
                completedAt = null;
                createdAt = new Date(now);
            } else {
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
                location: {
                    latitude: providerLocation.latitude + jitterLat,
                    longitude: providerLocation.longitude + jitterLng,
                    formattedAddress: `${customer.address.street}, ${customer.address.city}, ${customer.address.state} ${customer.address.zipCode}`,
                },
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
                updatedAt: completedAt || now.toISOString(),
                totalPrice: Math.round(service.price * 1.08 * 100) / 100,
            });

            bookingId++;
        }
    }

    return bookings;
}

// ============================================================================
// STEP 6: INITIALIZE DASHBOARD STATISTICS CACHE
// ============================================================================
async function initializeDashboardStatsCache() {
    console.log('\n📊 Step 6: Initializing Dashboard Statistics Cache...\n');

    try {
        const [ordersSnapshot, usersSnapshot] = await Promise.all([
            db.collection('orders').get(),
            db.collection('users').get(),
        ]);

        let totalRevenue = 0;
        ordersSnapshot.docs.forEach((doc) => {
            const order = doc.data();
            if (order.status === 'completed' && order.pricing && order.pricing.total) {
                totalRevenue += Number(order.pricing.total) || 0;
            }
        });

        const activeJobs = ordersSnapshot.docs.filter((doc) => {
            const status = doc.data().status;
            return status === 'in_progress' || status === 'confirmed';
        }).length;

        const onlineProviders = usersSnapshot.docs.filter((doc) => {
            const user = doc.data();
            return user.role === 'provider' && user.isActive === true;
        }).length;

        const pendingApprovals = ordersSnapshot.docs.filter((doc) => {
            return doc.data().status === 'pending';
        }).length;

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

        await db.collection('dashboard_stats').doc('current').set({
            totalRevenue,
            activeJobs,
            onlineProviders,
            pendingApprovals,
            bookingTrends,
            servicePopularity,
            lastUpdated: new Date().toISOString(),
        });

        console.log(`   ✅ Dashboard cache initialized`);
        console.log(`      💰 Total Revenue: $${totalRevenue.toLocaleString()}`);
        console.log(`      💼 Active Jobs: ${activeJobs}`);
        console.log(`      👥 Online Providers: ${onlineProviders}`);
        console.log(`      ⏳ Pending Approvals: ${pendingApprovals}`);
    } catch (error) {
        console.error('   ⚠️  Failed to initialize dashboard stats:', error.message);
    }
}

// ============================================================================
// MAIN EXECUTION
// ============================================================================
async function runFullReset() {
    console.log('🚀 HOMIGO FIRESTORE - FULL RESET & IMPORT\n');
    console.log('This will:');
    console.log('  1. Delete all existing collections');
    console.log('  2. Import users (customers + providers)');
    console.log('  3. Import services linked to providers');
    console.log('  4. Import 60 diverse bookings (completed, pending, confirmed, in_progress, cancelled)');
    console.log('  5. Import disputes linked to bookings');
    console.log('  6. Initialize dashboard statistics cache\n');

    try {
        await deleteAllCollections(); // Clean start
        await importUsers();
        await importServices();
        await linkServicesToProviders();
        await importOrders();
        await importDisputes();
        await initializeDashboardStatsCache();

        console.log('\n✅ RESET & IMPORT COMPLETE!\n');
        console.log('📊 Final Data Structure:');
        console.log('  ✓ users: Unified (customers + providers with role field)');
        console.log('  ✓ services: Linked to providers via providerId');
        console.log('  ✓ orders: 60 bookings with varied statuses');
        console.log('  ✓ disputes: Issues linked to specific bookings');
        console.log('  ✓ dashboard_stats: Cached statistics for performance');
        console.log('\n  ❌ bookings: REMOVED (use orders instead)');
        console.log('  ❌ providers: REMOVED (use users with role=provider)');
        console.log('\n🎉 Your Firestore is now ready with clean, realistic test data!\n');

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