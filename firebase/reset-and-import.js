const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');
const {
    providerLocations,
    defaultStatusDistribution,
    generateKolkataBookings,
} = require('./booking-seed-config');

// Configure emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8085';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

// Initialize Firebase Admin
admin.initializeApp({
    projectId: 'homigoe',
});

const db = admin.firestore();
const auth = admin.auth();

const providerSeedCache = loadProviderMappings();

function loadProviderMappings() {
    const providersPath = path.join(__dirname, 'seed-data', 'providers.json');

    if (!fs.existsSync(providersPath)) {
        return {
            list: [],
            byProfileId: new Map(),
            byUserId: new Map(),
        };
    }

    try {
        const providersRaw = JSON.parse(fs.readFileSync(providersPath, 'utf8'));
        const byProfileId = new Map();
        const byUserId = new Map();

        for (const provider of providersRaw) {
            if (!provider) {
                continue;
            }

            const profileId = provider.id || provider.profileId || provider.profile_id || null;
            const userId =
                provider.userId ||
                provider.userID ||
                provider.uid ||
                provider.providerId ||
                null;

            if (profileId) {
                byProfileId.set(profileId, { ...provider, profileId, userId });
            }

            if (userId) {
                byUserId.set(userId, { ...provider, profileId, userId });
            }
        }

        return {
            list: providersRaw,
            byProfileId,
            byUserId,
        };
    } catch (error) {
        console.warn(`   ⚠️  Failed to parse providers seed file: ${error.message}`);
        return {
            list: [],
            byProfileId: new Map(),
            byUserId: new Map(),
        };
    }
}

function resolveProviderAssociation(source = {}) {
    const collectCandidates = (values = []) => {
        const uniques = [];
        for (const value of values) {
            if (!value || typeof value !== 'string') {
                continue;
            }
            const trimmed = value.trim();
            if (trimmed.length === 0 || uniques.includes(trimmed)) {
                continue;
            }
            uniques.push(trimmed);
        }
        return uniques;
    };

    const profileCandidates = collectCandidates([
        source.providerProfileId,
        source.providerProfile,
        source.provider_profile_id,
        source.providerProfileID,
        source.profileId,
    ]);

    const userCandidates = collectCandidates([
        source.providerUserId,
        source.providerUser,
        source.provider_uid,
        source.providerUid,
        source.providerUserID,
        source.providerUID,
    ]);

    const rawProviderId =
        source.providerId || source.provider_id || source.providerID || source.provider || null;

    let profileId = profileCandidates.length > 0 ? profileCandidates[0] : null;

    if (!profileId && rawProviderId && providerSeedCache.byProfileId.has(rawProviderId)) {
        profileId = rawProviderId;
    }

    if (!profileId && userCandidates.length > 0) {
        for (const userCandidate of userCandidates) {
            const match = providerSeedCache.byUserId.get(userCandidate);
            if (match && match.profileId) {
                profileId = match.profileId;
                break;
            }
        }
    }

    let userId = userCandidates.length > 0 ? userCandidates[0] : null;

    if (!userId) {
        if (profileId) {
            const match = providerSeedCache.byProfileId.get(profileId);
            if (match && match.userId) {
                userId = match.userId;
            }
        } else if (rawProviderId && providerSeedCache.byUserId.has(rawProviderId)) {
            userId = rawProviderId;
            const match = providerSeedCache.byUserId.get(rawProviderId);
            if (match && match.profileId && !profileId) {
                profileId = match.profileId;
            }
        }
    }

    return {
        userId: userId || null,
        profileId: profileId || null,
    };
}

function coerceDate(value) {
    if (!value) {
        return null;
    }
    if (value instanceof Date) {
        return isNaN(value.getTime()) ? null : value;
    }
    if (typeof value === 'object' && value !== null && typeof value.toDate === 'function') {
        try {
            const dateValue = value.toDate();
            return dateValue instanceof Date && !isNaN(dateValue.getTime()) ? dateValue : null;
        } catch (error) {
            return null;
        }
    }
    const parsed = new Date(value);
    return isNaN(parsed.getTime()) ? null : parsed;
}

// ============================================================================
// STEP 1: DELETE ALL COLLECTIONS
// ============================================================================
async function deleteAllCollections() {
    console.log('\n🗑️  Step 1: Deleting All Existing Collections...\n');

    const collections = [
        'users',
        'services',
        'orders',
        'disputes',
        'bookings',
        'providers',
        'dashboard_stats',
        'notificationFeeds',
        'notificationInbox',
        'notifications',
        'serviceCategories',
    ];

    for (const collectionName of collections) {
        try {
            const collectionRef = db.collection(collectionName);
            const docs = await collectionRef.get();

            if (docs.empty) {
                console.log(`   ℹ️  Collection "${collectionName}" has no documents (skipping)`);
                continue;
            }

            let batch = db.batch();
            let operations = 0;
            let deleted = 0;

            for (const doc of docs.docs) {
                if (collectionName === 'notificationFeeds') {
                    const itemsSnapshot = await doc.ref.collection('items').get();
                    for (const item of itemsSnapshot.docs) {
                        batch.delete(item.ref);
                        operations++;
                        if (operations >= 400) {
                            await batch.commit();
                            batch = db.batch();
                            operations = 0;
                        }
                    }
                }

                batch.delete(doc.ref);
                operations++;
                deleted++;

                if (operations >= 400) {
                    await batch.commit();
                    batch = db.batch();
                    operations = 0;
                }
            }

            if (operations > 0) {
                await batch.commit();
            }

            console.log(`   ✅ Deleted ${deleted} documents from "${collectionName}"`);
        } catch (error) {
            console.log(`   ℹ️  Collection "${collectionName}" doesn't exist (skipping)`);
        }
    }
}

// ============================================================================
// STEP 1B: IMPORT SERVICE CATEGORIES
// ============================================================================
async function importServiceCategories() {
    console.log('\n📂 Step 1b: Importing Service Categories...\n');

    const categoriesPath = path.join(__dirname, 'seed-data', 'serviceCategories.json');
    if (!fs.existsSync(categoriesPath)) {
        console.log(`   ⚠️  File not found: ${categoriesPath}`);
        return 0;
    }

    const categoriesData = JSON.parse(fs.readFileSync(categoriesPath, 'utf8'));
    
    let batch = db.batch();
    let operations = 0;
    let categoryCount = 0;
    let headingCount = 0;

    for (const category of categoriesData) {
        const categoryRef = db.collection('serviceCategories').doc(category.id);
        
        // Extract headings to write separately
        const { headings, ...categoryData } = category;
        
        batch.set(categoryRef, categoryData);
        operations++;
        categoryCount++;

        // Import headings as subcollection
        if (Array.isArray(headings)) {
            for (const heading of headings) {
                const headingRef = categoryRef.collection('headings').doc(heading.id);
                batch.set(headingRef, heading);
                operations++;
                headingCount++;

                if (operations >= 400) {
                    await batch.commit();
                    batch = db.batch();
                    operations = 0;
                }
            }
        }

        if (operations >= 400) {
            await batch.commit();
            batch = db.batch();
            operations = 0;
        }
    }

    if (operations > 0) {
        await batch.commit();
    }

    console.log(`   ✅ Imported ${categoryCount} categories with ${headingCount} subcategory headings`);
    return categoryCount;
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
        const providerSeedMeta = providerSeedCache.byUserId.get(user.uid || user.id);
        const providerProfileId = providerSeedMeta
            ? providerSeedMeta.profileId
            : (user.providerDetails && user.providerDetails.profileId) || null;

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

                baseData.providerDetails.profileId = providerProfileId || null;
                baseData.providerDetails.profileDocumentId = providerProfileId || null;

                if (providerSeedMeta) {
                    if (!baseData.providerDetails.businessName && providerSeedMeta.businessName) {
                        baseData.providerDetails.businessName = providerSeedMeta.businessName;
                    }

                    if (
                        (!Array.isArray(baseData.providerDetails.serviceCategories) || baseData.providerDetails.serviceCategories.length === 0) &&
                        Array.isArray(providerSeedMeta.serviceCategories)
                    ) {
                        baseData.providerDetails.serviceCategories = providerSeedMeta.serviceCategories;
                    }

                    if (!baseData.profileImage && providerSeedMeta.profileImage) {
                        baseData.profileImage = providerSeedMeta.profileImage;
                    }
                }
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

        const { userId: resolvedUserId, profileId: resolvedProfileId } = resolveProviderAssociation(service);
        const providerSeedMeta =
            (resolvedProfileId && providerSeedCache.byProfileId.get(resolvedProfileId)) ||
            (resolvedUserId && providerSeedCache.byUserId.get(resolvedUserId)) ||
            null;

        service._resolvedProviderId = resolvedUserId || null;
        service._resolvedProviderProfileId = resolvedProfileId || null;

        const providerName =
            service.providerName ||
            (providerSeedMeta && (providerSeedMeta.businessName || providerSeedMeta.name)) ||
            '';

        const basePrice = typeof service.basePrice === 'number'
            ? service.basePrice
            : (service.pricing && typeof service.pricing.basePrice === 'number')
            ? service.pricing.basePrice
            : (service.priceRange && typeof service.priceRange.min === 'number')
            ? service.priceRange.min
            : typeof service.price === 'number'
            ? service.price
            : 0;

        const priceUnit = service.priceUnit || (service.pricing && service.pricing.model) || 'fixed';

        let durationValue = '';
        if (typeof service.duration === 'string') {
            durationValue = service.duration;
        } else if (service.duration && typeof service.duration === 'object') {
            const min = service.duration.min ?? service.duration.minimum;
            const max = service.duration.max ?? service.duration.maximum;
            const unit = service.duration.unit || service.duration.units || 'minutes';
            if (min != null && max != null) {
                durationValue = `${min}-${max} ${unit}`;
            } else if (min != null) {
                durationValue = `${min} ${unit}`;
            }
        }

        const availability = service.availability || service.schedule || {
            monday: true,
            tuesday: true,
            wednesday: true,
            thursday: true,
            friday: true,
            saturday: true,
            sunday: false,
        };

        const imageList = Array.isArray(service.images)
            ? service.images
            : Array.isArray(service.imageUrls)
            ? service.imageUrls
            : [];

        const reviews = Array.isArray(service.reviews) ? service.reviews : [];
        const averageRating = typeof service.averageRating === 'number'
            ? service.averageRating
            : typeof service.rating === 'number'
            ? service.rating
            : 0;

        const createdAt = service.createdAt ? new Date(service.createdAt) : new Date();
        const updatedAt = service.updatedAt ? new Date(service.updatedAt) : createdAt;

        // Map old category field to categoryId and headingId for app compatibility
        const categoryMapping = {
            'deep-cleaning': { categoryId: 'cleaning', headingId: 'deep-cleaning' },
            'housekeeping': { categoryId: 'cleaning', headingId: 'regular-cleaning' },
            'plumbing': { categoryId: 'plumbing', headingId: 'repairs' },
            'electrical': { categoryId: 'electrical', headingId: 'installation' },
            'carpentry': { categoryId: 'carpentry', headingId: 'furniture' },
            'painting': { categoryId: 'painting', headingId: 'interior' },
            'appliance-repair': { categoryId: 'appliance-repair', headingId: 'ac-repair' },
            'pest-control': { categoryId: 'pest-control', headingId: 'general-pest' }
        };

        const mapping = categoryMapping[service.category] || { categoryId: 'cleaning', headingId: 'deep-cleaning' };

        batch.set(docRef, {
            id: service.id,
            name: service.name,
            serviceName: service.name,
            description: service.description || '',
            detailedDescription: service.detailedDescription || service.description || '',
            category: service.category || '',
            categoryId: mapping.categoryId,
            headingId: mapping.headingId,
            providerId: resolvedUserId || resolvedProfileId || service.providerId || '',
            providerProfileId: resolvedProfileId || null,
            providerUserId: resolvedUserId || null,
            providerName,
            legacyProviderId: service.providerId || null,
            legacyProviderProfileId: service.providerProfileId || null,
            basePrice,
            basePriceCents: Math.round(basePrice * 100),
            priceUnit,
            duration: durationValue,
            estimatedDurationMinutes: service.duration?.min || service.duration?.minimum || 60,
            availability,
            images: imageList,
            imageUrl: imageList.length > 0 ? imageList[0] : '',
            completedBookings: 0,
            pendingBookings: 0,
            totalBookings: 0,
            averageRating,
            reviews,
            isActive: service.isActive !== false,
            isPopular: service.isPopular || false,
            tags: service.tags || [],
            badges: service.badges || [],
            includes: service.includes || [],
            order: service.order || 0,
            createdAt,
            updatedAt,
        });
    }

    await batch.commit();
    console.log(`   ✅ Imported ${servicesData.length} services`);

    return servicesData;
}

// ============================================================================
// STEP 2C: IMPORT PROVIDER PROFILES INTO PROVIDERS COLLECTION
// ============================================================================
async function importProviderProfiles(usersData = []) {
    console.log('\n🏢 Step 2c: Syncing Providers collection...\n');

    const providersPath = path.join(__dirname, 'seed-data', 'providers.json');
    let providersSeed = [];

    if (fs.existsSync(providersPath)) {
        try {
            providersSeed = JSON.parse(fs.readFileSync(providersPath, 'utf8'));
        } catch (error) {
            console.log(`   ⚠️  Failed to parse providers seed file: ${error.message}`);
        }
    }

    const providersByProfileId = new Map();
    const providersByUserId = new Map();

    for (const provider of providersSeed) {
        if (!provider) {
            continue;
        }
        const profileId = provider.id || provider.profileId || provider.profile_id || null;
        const userId =
            provider.userId ||
            provider.userID ||
            provider.uid ||
            provider.providerId ||
            provider.provider_id ||
            null;

        if (profileId) {
            providersByProfileId.set(profileId, provider);
        }

        if (userId) {
            providersByUserId.set(userId, provider);
        }
    }

    const normalizeAddress = (source) => {
        if (!source) {
            return null;
        }

        const address = source.address || source;
        if (typeof address === 'string') {
            return address;
        }

        const parts = [
            address.street || address.line1 || null,
            address.locality || address.line2 || null,
            address.city || null,
            address.state || null,
            address.zipCode || address.postalCode || null,
            address.country || null,
        ].filter(Boolean);

        return parts.length > 0 ? parts.join(', ') : null;
    };

    let batch = db.batch();
    let operations = 0;
    let upserted = 0;

    for (const user of usersData) {
        if (!user) {
            continue;
        }

        const role = (user.role || '').toLowerCase();
        if (role !== 'provider' && role !== 'provider_admin') {
            continue;
        }

        const providerId = user.uid || user.id;
        if (!providerId) {
            continue;
        }

        const providerDetails = user.providerDetails || {};
        const providerSeedMeta =
            providersByUserId.get(providerId) ||
            (providerDetails.profileId && providersByProfileId.get(providerDetails.profileId)) ||
            providerSeedCache.byUserId.get(providerId) ||
            null;

        const profileId =
            providerDetails.profileId ||
            providerDetails.profileDocumentId ||
            (providerSeedMeta ? providerSeedMeta.id || providerSeedMeta.profileId : null) ||
            null;

        const providerLocation = providerLocations[providerId] || null;

        const serviceCategorySource = Array.isArray(providerDetails.serviceCategories)
            ? providerDetails.serviceCategories
            : Array.isArray(providerSeedMeta && providerSeedMeta.serviceCategories)
            ? providerSeedMeta.serviceCategories
            : [];
        const serviceCategories = Array.isArray(serviceCategorySource)
            ? serviceCategorySource.filter((category) => typeof category === 'string' && category.length > 0)
            : [];

        const linkedServicesSource =
            Array.isArray(providerDetails.linkedServices) && providerDetails.linkedServices.length > 0
                ? providerDetails.linkedServices
                : Array.isArray(providerSeedMeta && providerSeedMeta.linkedServices)
                ? providerSeedMeta.linkedServices
                : [];

        const linkedServices = Array.isArray(linkedServicesSource)
            ? linkedServicesSource.filter((id) => typeof id === 'string' && id.length > 0)
            : [];

        const presenceSource =
            providerDetails.presenceStatus ?? user.presenceStatus ?? providerSeedMeta?.status ?? 'online';
        const isOnline =
            typeof presenceSource === 'string'
                ? presenceSource.toLowerCase() === 'online'
                : Boolean(presenceSource);

        const addressFromSeed = normalizeAddress(providerSeedMeta && providerSeedMeta.contactInfo);
        const addressFromUser = normalizeAddress(providerDetails.address || (user.address || {}));
        const createdAtSource =
            coerceDate(providerDetails.createdAt) ||
            coerceDate(user.createdAt) ||
            coerceDate(providerSeedMeta && providerSeedMeta.createdAt) ||
            new Date();
        const updatedAtSource =
            coerceDate(providerDetails.updatedAt) ||
            coerceDate(user.updatedAt) ||
            coerceDate(providerSeedMeta && providerSeedMeta.updatedAt) ||
            new Date();

        const docRef = db.collection('providers').doc(providerId);

        const baseData = {
            id: profileId || providerId,
            userId: providerId,
            profileId: profileId || null,
            name:
                providerDetails.businessName ||
                (providerSeedMeta && (providerSeedMeta.businessName || providerSeedMeta.name)) ||
                user.displayName ||
                user.name ||
                `Provider ${providerId}`,
            businessName:
                providerDetails.businessName ||
                (providerSeedMeta && (providerSeedMeta.businessName || providerSeedMeta.name)) ||
                user.displayName ||
                user.name ||
                `Provider ${providerId}`,
            email:
                user.email ||
                (providerSeedMeta && providerSeedMeta.contactInfo && providerSeedMeta.contactInfo.email) ||
                null,
            phone:
                user.phoneNumber ||
                user.phone ||
                (providerSeedMeta && providerSeedMeta.contactInfo && providerSeedMeta.contactInfo.phone) ||
                null,
            services: linkedServices,
            serviceCategories,
            profileImageUrl:
                providerDetails.profileImage ||
                providerDetails.photoURL ||
                (user.profile && user.profile.photoURL) ||
                (providerSeedMeta &&
                    (providerSeedMeta.profileImage ||
                        providerSeedMeta.profileImageUrl ||
                        (Array.isArray(providerSeedMeta.portfolio) &&
                            providerSeedMeta.portfolio.length > 0
                            ? providerSeedMeta.portfolio[0].imageUrl
                            : null))) ||
                null,
            rating:
                typeof providerDetails.rating === 'number'
                    ? providerDetails.rating
                    : providerSeedMeta && typeof providerSeedMeta.rating === 'number'
                    ? providerSeedMeta.rating
                    : 0,
            totalJobs:
                typeof providerDetails.completedJobs === 'number'
                    ? providerDetails.completedJobs
                    : providerSeedMeta && typeof providerSeedMeta.completedJobs === 'number'
                    ? providerSeedMeta.completedJobs
                    : 0,
            isOnline,
            address: addressFromSeed || addressFromUser || null,
            verificationStatus:
                providerDetails.verificationStatus ||
                (providerSeedMeta && providerSeedMeta.isVerified ? 'verified' : 'pending'),
            serviceArea:
                providerDetails.serviceArea || (providerSeedMeta && providerSeedMeta.serviceArea) || null,
            createdAt: admin.firestore.Timestamp.fromDate(createdAtSource),
            updatedAt: admin.firestore.Timestamp.fromDate(updatedAtSource),
        };

        if (providerLocation) {
            baseData.location = {
                latitude: providerLocation.latitude,
                longitude: providerLocation.longitude,
                formattedAddress: providerLocation.address,
            };
        }

        batch.set(docRef, baseData, { merge: true });
        operations++;
        upserted++;

        if (operations >= 400) {
            await batch.commit();
            batch = db.batch();
            operations = 0;
        }
    }

    if (operations > 0) {
        await batch.commit();
    }

    console.log(`   ✅ Upserted ${upserted} provider profiles`);
    return upserted;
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
        const { userId: resolvedUserId, profileId: resolvedProfileId } = resolveProviderAssociation(service);

        const providerDocId =
            service._resolvedProviderId ||
            resolvedUserId ||
            service.providerUserId ||
            (resolvedProfileId && providerSeedCache.byProfileId.get(resolvedProfileId)
                ? providerSeedCache.byProfileId.get(resolvedProfileId).userId
                : null) ||
            (service.providerId && providerSeedCache.byProfileId.get(service.providerId)
                ? providerSeedCache.byProfileId.get(service.providerId).userId
                : null);

        if (!providerDocId) {
            continue;
        }

        if (!providerServices[providerDocId]) {
            providerServices[providerDocId] = [];
        }
        providerServices[providerDocId].push(service.id);

        if (!providerCategories[providerDocId]) {
            providerCategories[providerDocId] = new Set();
        }
        if (service.category) {
            providerCategories[providerDocId].add(service.category);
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
// STEP 4: IMPORT BOOKINGS (AND MIRROR INTO ORDERS)
// ============================================================================
async function importBookings(providerDirectory, servicesData) {
    console.log('\n📅 Step 4: Importing bookings and syncing orders...\n');

    const serviceLookup = buildServiceLookup(servicesData);

    const consolidatedPath = path.join(__dirname, 'seed-data', 'bookings-consolidated.json');
    let consolidatedBookings = [];
    if (fs.existsSync(consolidatedPath)) {
        try {
            consolidatedBookings = JSON.parse(fs.readFileSync(consolidatedPath, 'utf8'));
            console.log(`   ℹ️  Loaded ${consolidatedBookings.length} archived bookings from seed-data/bookings-consolidated.json`);
        } catch (error) {
            console.log(`   ⚠️  Failed to parse bookings-consolidated.json: ${error.message}`);
        }
    }

    const generatedBookings = generateDiverseBookings({
        startIndex: consolidatedBookings.length + 1,
    });

    const bookings = [...consolidatedBookings, ...generatedBookings];

    if (bookings.length === 0) {
        console.log('   ℹ️  No booking records available to import.');
        return [];
    }

    const bookingsCollection = db.collection('bookings');
    const ordersCollection = db.collection('orders');

    let batch = db.batch();
    let operations = 0;

    let completed = 0;
    let pending = 0;
    let confirmed = 0;
    let inProgress = 0;
    let cancelled = 0;

    const serviceStats = {};
    for (const service of servicesData) {
        if (service && service.id) {
            serviceStats[service.id] = {
                completedBookings: 0,
                pendingBookings: 0,
                totalBookings: 0,
            };
        }
    }

    for (const booking of bookings) {
        const bookingDoc = buildBookingDocument(booking, providerDirectory, serviceLookup);
        const orderDoc = buildOrderDocument(booking);

        batch.set(bookingsCollection.doc(booking.id), bookingDoc, { merge: false });
        batch.set(ordersCollection.doc(booking.id), orderDoc, { merge: false });
        operations += 2;

        switch ((booking.status || '').toLowerCase()) {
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
            case 'inprogress':
                inProgress++;
                break;
            case 'cancelled':
            case 'canceled':
                cancelled++;
                break;
        }

        const stats = serviceStats[booking.serviceId];
        if (stats) {
            stats.totalBookings += 1;
            if ((booking.status || '').toLowerCase() === 'completed') {
                stats.completedBookings += 1;
            } else if ((booking.status || '').toLowerCase() === 'pending') {
                stats.pendingBookings += 1;
            }
        }

        if (operations >= 400) {
            await batch.commit();
            batch = db.batch();
            operations = 0;
        }
    }

    if (operations > 0) {
        await batch.commit();
    }

    console.log(`   ✅ Imported ${bookings.length} bookings:`);
    console.log(`      • Completed: ${completed}`);
    console.log(`      • In Progress: ${inProgress}`);
    console.log(`      • Confirmed: ${confirmed}`);
    console.log(`      • Pending: ${pending}`);
    console.log(`      • Cancelled: ${cancelled}`);

    console.log('\n📊 Step 4b: Calculating service statistics from bookings...\n');

    if (Object.keys(serviceStats).length === 0) {
        console.log('   ℹ️  No services available to update statistics.');
        return bookings;
    }

    let statsBatch = db.batch();
    let statsOps = 0;

    for (const [serviceId, stats] of Object.entries(serviceStats)) {
        const serviceRef = db.collection('services').doc(serviceId);
        statsBatch.update(serviceRef, {
            completedBookings: stats.completedBookings,
            pendingBookings: stats.pendingBookings,
            totalBookings: stats.totalBookings,
            updatedAt: admin.firestore.Timestamp.now(),
        });
        statsOps++;

        if (statsOps >= 400) {
            await statsBatch.commit();
            statsBatch = db.batch();
            statsOps = 0;
        }

        if (stats.completedBookings > 0 || stats.pendingBookings > 0) {
            console.log(`   📊 ${serviceId}: ${stats.completedBookings} completed, ${stats.pendingBookings} pending (Total: ${stats.totalBookings})`);
        }
    }

    if (statsOps > 0) {
        await statsBatch.commit();
    }

    console.log(`   ✅ Updated ${Object.keys(serviceStats).length} services with booking statistics`);

    return bookings;
}

// ============================================================================
// STEP 5: IMPORT DISPUTES
// ============================================================================
async function importDisputes() {
    console.log('\n⚖️  Step 5: Importing Disputes...\n');

    const disputesPath = path.join(__dirname, 'seed-data', 'disputes-consolidated.json');

    if (!fs.existsSync(disputesPath)) {
        console.log('   ℹ️  No disputes file found, skipping');
        return 0;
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
    return disputesData.length;
}

// ============================================================================
// STEP 5B: BUILD PROVIDER NOTIFICATION FEEDS FROM BOOKINGS
// ============================================================================
async function hydrateNotificationsFromBookings(bookings, providerDirectory) {
    console.log('\n🔔 Step 5b: Creating provider notifications from bookings...\n');

    if (!Array.isArray(bookings) || bookings.length === 0) {
        console.log('   ℹ️  No bookings available, skipping provider notification seeding.');
        return 0;
    }

    const notificationsCollection = db.collection('notifications');
    const feedCollection = db.collection('notificationFeeds');
    const inboxCollection = db.collection('notificationInbox');

    const feedAggregates = new Map();
    const notifications = [];

    for (const booking of bookings) {
        if (!booking.providerId) {
            continue;
        }

        const status = (booking.status || '').toLowerCase();
        if (!['pending', 'confirmed', 'in_progress', 'inprogress'].includes(status)) {
            continue;
        }

        const scheduledDate = new Date(booking.scheduledDate);
        const createdAt = new Date(booking.createdAt || booking.scheduledDate || Date.now());
        const notificationCreatedAt = new Date(createdAt.getTime() + 5 * 60 * 1000);
        const scheduleLabel = formatScheduleLabel(scheduledDate, booking.scheduledTimeSlot);

        let type = 'job_alert';
        let title = `New booking: ${booking.serviceName}`;
        let body = `${booking.customerName} scheduled ${booking.serviceName} for ${scheduleLabel}`;

        if (status === 'confirmed') {
            type = 'job_update';
            title = `Booking confirmed: ${booking.serviceName}`;
            body = `${booking.serviceName} for ${booking.customerName} is confirmed for ${scheduleLabel}`;
        } else if (status === 'in_progress' || status === 'inprogress') {
            type = 'job_update';
            title = `Job in progress: ${booking.serviceName}`;
            body = `${booking.serviceName} for ${booking.customerName} has started.`;
        }

        const notificationId = `notif_${booking.id}_${type}`;
        const isRead = status !== 'pending' && Math.random() < 0.35;
        const readAt = isRead ? new Date(notificationCreatedAt.getTime() + 10 * 60 * 1000) : null;
        const providerMeta = providerDirectory[booking.providerId] || {};

        const metadata = {
            bookingId: booking.id,
            orderId: booking.id,
            serviceName: booking.serviceName,
            serviceCategory: booking.serviceCategory,
            customerId: booking.customerId,
            customerName: booking.customerName,
            scheduledAt: admin.firestore.Timestamp.fromDate(scheduledDate),
            timeSlot: booking.scheduledTimeSlot,
            address: booking.address,
            status,
            deepLink: `homigo://provider/jobs/${booking.id}`,
            providerId: booking.providerId,
            providerName: booking.providerName || providerMeta.name || null,
        };

        notifications.push({
            id: notificationId,
            userId: booking.providerId,
            type,
            title,
            body,
            metadata,
            channels: { in_app: true },
            isRead,
            createdAt: notificationCreatedAt,
            readAt,
        });

        const aggregate = feedAggregates.get(booking.providerId) || {
            unreadCount: 0,
            latest: null,
        };

        if (!isRead) {
            aggregate.unreadCount += 1;
        }

        if (!aggregate.latest || notificationCreatedAt > aggregate.latest.createdAt) {
            aggregate.latest = {
                notificationId,
                title,
                type,
                createdAt: notificationCreatedAt,
            };
        }

        feedAggregates.set(booking.providerId, aggregate);
    }

    if (notifications.length === 0) {
        console.log('   ℹ️  No provider notifications generated from current bookings.');
        return 0;
    }

    let batch = db.batch();
    let operations = 0;

    const commitIfNeeded = async () => {
        if (operations >= 400) {
            await batch.commit();
            batch = db.batch();
            operations = 0;
        }
    };

    for (const notification of notifications) {
        const notificationRef = notificationsCollection.doc(notification.id);
        batch.set(notificationRef, {
            userId: notification.userId,
            type: notification.type,
            title: notification.title,
            body: notification.body,
            metadata: notification.metadata,
            channels: notification.channels,
            isRead: notification.isRead,
            createdAt: admin.firestore.Timestamp.fromDate(notification.createdAt),
            updatedAt: admin.firestore.Timestamp.fromDate(notification.createdAt),
            readAt: notification.readAt ? admin.firestore.Timestamp.fromDate(notification.readAt) : null,
        }, { merge: false });
        operations++;

        const feedItemRef = feedCollection.doc(notification.userId).collection('items').doc(notification.id);
        batch.set(feedItemRef, {
            notificationId: notification.id,
            type: notification.type,
            title: notification.title,
            body: notification.body,
            metadata: notification.metadata,
            channels: notification.channels,
            isRead: notification.isRead,
            readAt: notification.readAt ? admin.firestore.Timestamp.fromDate(notification.readAt) : null,
            createdAt: admin.firestore.Timestamp.fromDate(notification.createdAt),
        }, { merge: false });
        operations++;

        await commitIfNeeded();
    }

    if (operations > 0) {
        await batch.commit();
        batch = db.batch();
        operations = 0;
    }

    for (const [userId, aggregate] of feedAggregates.entries()) {
        batch.set(feedCollection.doc(userId), {
            userId,
            latestNotificationId: aggregate.latest ? aggregate.latest.notificationId : null,
            latestNotificationTitle: aggregate.latest ? aggregate.latest.title : null,
            latestNotificationType: aggregate.latest ? aggregate.latest.type : null,
            lastSyncedAt: aggregate.latest
                ? admin.firestore.Timestamp.fromDate(aggregate.latest.createdAt)
                : admin.firestore.Timestamp.now(),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        }, { merge: true });
        operations++;

        batch.set(inboxCollection.doc(userId), {
            userId,
            unreadCount: aggregate.unreadCount,
            lastNotification: aggregate.latest
                ? {
                    notificationId: aggregate.latest.notificationId,
                    title: aggregate.latest.title,
                    type: aggregate.latest.type,
                    createdAt: admin.firestore.Timestamp.fromDate(aggregate.latest.createdAt),
                }
                : null,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        }, { merge: true });
        operations++;

        await commitIfNeeded();
    }

    if (operations > 0) {
        await batch.commit();
    }

    console.log(`   ✅ Created ${notifications.length} provider notifications with feed and inbox snapshots`);
    return notifications.length;
}

// ============================================================================
// HELPER: GENERATE DIVERSE BOOKINGS
// ============================================================================
function generateDiverseBookings(options = {}) {
    const {
        startIndex = 1,
        statusDistribution = defaultStatusDistribution,
    } = options;

    return generateKolkataBookings({
        startIndex,
        statusDistribution,
    });
}

function normalizeServiceKey(raw, fallback = '') {
    const source = (raw && String(raw).trim().length > 0) ? String(raw).trim() : fallback;
    if (!source) {
        return '';
    }
    return source
        .toLowerCase()
        .replace(/\s+/g, '-')
        .replace(/_+/g, '-')
        .replace(/[^a-z0-9-]/g, '-')
        .replace(/-+/g, '-')
        .replace(/^-+|-+$/g, '');
}

function mapCategoryToIcon(category) {
    if (!category) {
        return 'home_repair_service';
    }
    switch (category.toLowerCase()) {
        case 'cleaning':
        case 'house-cleaning':
        case 'deep-cleaning':
            return 'cleaning_services';
        case 'sanitisation':
        case 'sanitization':
            return 'health_and_safety';
        case 'plumbing':
            return 'plumbing';
        case 'electrical':
        case 'electrical_services':
            return 'electrical_services';
        case 'painting':
            return 'format_paint';
        case 'hvac':
            return 'ac_unit';
        case 'ac-service':
        case 'ac_service':
            return 'ac_unit';
        case 'appliance-repair':
        case 'appliance_repair':
            return 'build';
        case 'maintenance':
        case 'handyman':
        case 'repairs':
            return 'build';
        default:
            return 'home_repair_service';
    }
}

function buildServiceLookup(servicesData = []) {
    const lookup = new Map();
    for (const service of servicesData) {
        if (service && service.id) {
            lookup.set(service.id, service);
        }
    }
    return lookup;
}

function buildProviderDirectory(usersData = [], servicesData = []) {
    const directory = {};
    const serviceKeysByProvider = new Map();

    for (const service of servicesData) {
        if (!service || !service.providerId) {
            continue;
        }
        const resolvedProviderId =
            service._resolvedProviderId ||
            service.providerUserId ||
            resolveProviderAssociation(service).userId ||
            service.providerId;

        if (!resolvedProviderId) {
            continue;
        }

        const existing = serviceKeysByProvider.get(resolvedProviderId) || new Set();
        existing.add(normalizeServiceKey(service.name, service.id));
        serviceKeysByProvider.set(resolvedProviderId, existing);
    }

    for (const user of usersData) {
        if (!user) {
            continue;
        }
        const id = user.uid || user.id;
        if (!id) {
            continue;
        }
        const role = (user.role || '').toLowerCase();
        if (role !== 'provider' && role !== 'provider_admin') {
            continue;
        }

        const profile = user.profile || {};
        const providerDetails = user.providerDetails || {};
        const location = providerLocations[id];
    const serviceKeys = serviceKeysByProvider.get(id);

        directory[id] = {
            id,
            name: providerDetails.businessName || user.displayName || user.name || `Provider ${id}`,
            phone: user.phoneNumber || user.phone || providerDetails.phone || null,
            photo: profile.photoURL || providerDetails.photoURL || null,
            rating: providerDetails.rating || null,
            services: providerDetails.linkedServices || [],
            serviceKeys: serviceKeys ? Array.from(serviceKeys) : [],
            location,
        };
    }

    return directory;
}

function buildBookingDocument(booking, providerDirectory, serviceLookup) {
    const scheduledDate = new Date(booking.scheduledDate);
    const createdAt = new Date(booking.createdAt || booking.scheduledDate);
    const updatedAt = new Date(booking.updatedAt || booking.createdAt || booking.scheduledDate);
    const completedAt = booking.completedAt ? new Date(booking.completedAt) : null;

    const providerMeta = booking.providerId ? providerDirectory[booking.providerId] || {} : {};
    const service = serviceLookup.get(booking.serviceId) || {};
    const currency = (booking.pricing && booking.pricing.currency) || 'INR';
    const address = booking.address || {};

    const providerServices = (providerMeta.services && providerMeta.services.length > 0)
        ? providerMeta.services
        : [booking.serviceName].filter(Boolean);

    const providerServiceKeys = (providerMeta.serviceKeys && providerMeta.serviceKeys.length > 0)
        ? providerMeta.serviceKeys
        : providerServices.map((serviceName) => normalizeServiceKey(serviceName, booking.serviceId));

    const providerMatchKey = providerServiceKeys.length > 0
        ? providerServiceKeys[0]
        : normalizeServiceKey(booking.serviceId, booking.serviceName);

    const description = booking.serviceDescription || service.description || booking.requirements || '';
    const instructions = booking.specialInstructions || `Auto-generated instructions for ${booking.serviceName}`;

    return {
        id: booking.id,
        customerId: booking.customerId,
        customerName: booking.customerName,
        customerEmail: booking.customerEmail,
        customerPhone: booking.customerPhone,
        serviceId: booking.serviceId,
        serviceName: booking.serviceName,
        service: booking.serviceName,
        serviceDescription: description,
        serviceIcon: mapCategoryToIcon(booking.serviceCategory || service.category),
        serviceCategory: booking.serviceCategory || service.category || null,
        serviceCategoryKey: normalizeServiceKey(booking.serviceCategory, booking.serviceName),
        status: booking.status,
        paymentStatus: booking.paymentStatus,
        scheduledAt: admin.firestore.Timestamp.fromDate(scheduledDate),
        scheduledDate: admin.firestore.Timestamp.fromDate(scheduledDate),
        timeSlot: booking.scheduledTimeSlot,
        address,
        instructions,
        currency,
    totalAmount: Number((booking.pricing && booking.pricing.total) || (booking.pricing && booking.pricing.subtotal) || booking.totalPrice || 0),
    price: Number((booking.pricing && booking.pricing.total) || (booking.pricing && booking.pricing.subtotal) || booking.totalPrice || 0),
        pricing: {
            basePrice: Number((booking.pricing && booking.pricing.basePrice) || (booking.pricing && booking.pricing.subtotal) || 0),
            subtotal: Number((booking.pricing && booking.pricing.subtotal) || (booking.pricing && booking.pricing.basePrice) || 0),
            tax: Number((booking.pricing && booking.pricing.tax) || 0),
            discount: Number((booking.pricing && booking.pricing.discount) || 0),
            total: Number((booking.pricing && booking.pricing.total) || (booking.pricing && booking.pricing.subtotal) || booking.totalPrice || 0),
            currency,
        },
        providerId: booking.providerId || null,
        providerName: booking.providerName || providerMeta.name || null,
        providerPhone: providerMeta.phone || null,
        providerPhoto: providerMeta.photo || null,
        providerRating: providerMeta.rating || null,
        providerMatchStrategy: booking.providerId ? 'seed_assignment' : null,
        providerServices,
        providerServiceKeys,
        providerMatchedServiceKey: providerMatchKey,
        providerAssignedAt: booking.providerId
            ? admin.firestore.Timestamp.fromDate(createdAt)
            : null,
        payment: {
            status: booking.paymentStatus || 'pending',
            currency,
            total: Number((booking.pricing && booking.pricing.total) || (booking.pricing && booking.pricing.subtotal) || booking.totalPrice || 0),
        },
        customerAddress: typeof address === 'string' ? null : address,
        customerMetadata: {
            email: booking.customerEmail,
            phone: booking.customerPhone,
        },
        requiresRating: booking.status === 'completed',
        createdAt: admin.firestore.Timestamp.fromDate(createdAt),
        updatedAt: admin.firestore.Timestamp.fromDate(updatedAt),
        completedAt: completedAt ? admin.firestore.Timestamp.fromDate(completedAt) : null,
    };
}

function buildOrderDocument(booking) {
    const scheduledDate = new Date(booking.scheduledDate);
    const createdAt = new Date(booking.createdAt || booking.scheduledDate);
    const updatedAt = new Date(booking.updatedAt || booking.createdAt || booking.scheduledDate);
    const completedAt = booking.completedAt ? new Date(booking.completedAt) : null;

    return {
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
        scheduledDate: admin.firestore.Timestamp.fromDate(scheduledDate),
        scheduledTimeSlot: booking.scheduledTimeSlot,
        completedAt: completedAt ? admin.firestore.Timestamp.fromDate(completedAt) : null,
        address: booking.address,
    location: booking.location || null,
        pricing: {
            basePrice: Number((booking.pricing && booking.pricing.basePrice) || (booking.pricing && booking.pricing.subtotal) || 0),
            subtotal: Number((booking.pricing && booking.pricing.subtotal) || (booking.pricing && booking.pricing.basePrice) || 0),
            tax: Number((booking.pricing && booking.pricing.tax) || 0),
            discount: Number((booking.pricing && booking.pricing.discount) || 0),
            total: Number((booking.pricing && booking.pricing.total) || (booking.pricing && booking.pricing.subtotal) || booking.totalPrice || 0),
            currency: (booking.pricing && booking.pricing.currency) || 'INR',
        },
        requirements: booking.requirements || '',
        requirementImages: booking.requirementImages || [],
        specialInstructions: booking.specialInstructions || '',
        rating: booking.rating || null,
        review: booking.review || null,
        createdAt: admin.firestore.Timestamp.fromDate(createdAt),
        updatedAt: admin.firestore.Timestamp.fromDate(updatedAt),
        totalPrice: Number((booking.pricing && booking.pricing.total) || (booking.pricing && booking.pricing.subtotal) || booking.totalPrice || 0),
    };
}

function formatScheduleLabel(scheduledDate, timeSlot) {
    const date = new Date(scheduledDate);
    const dateLabel = new Intl.DateTimeFormat('en-IN', {
        weekday: 'short',
        month: 'short',
        day: 'numeric',
        timeZone: 'Asia/Kolkata',
    }).format(date);

    if (typeof timeSlot === 'string' && timeSlot.includes('-')) {
        const [start] = timeSlot.split('-');
        const [hourStr, minuteStr] = start.split(':');
        const hours = Number(hourStr) || 0;
        const minutes = Number(minuteStr) || 0;
        const slotDate = new Date(date);
        slotDate.setHours(hours, minutes, 0, 0);
        const timeLabel = new Intl.DateTimeFormat('en-IN', {
            hour: 'numeric',
            minute: '2-digit',
            timeZone: 'Asia/Kolkata',
        }).format(slotDate);
        return `${dateLabel} • ${timeLabel}`;
    }

    const fallbackTimeLabel = new Intl.DateTimeFormat('en-IN', {
        hour: 'numeric',
        minute: '2-digit',
        timeZone: 'Asia/Kolkata',
    }).format(date);
    return `${dateLabel} • ${fallbackTimeLabel}`;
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
    console.log(`      💰 Total Revenue: ₹${totalRevenue.toLocaleString('en-IN')}`);
        console.log(`      💼 Active Jobs: ${activeJobs}`);
        console.log(`      👥 Online Providers: ${onlineProviders}`);
        console.log(`      ⏳ Pending Approvals: ${pendingApprovals}`);
    } catch (error) {
        console.error('   ⚠️  Failed to initialize dashboard stats:', error.message);
    }
}

// ============================================================================
// STEP 11: CREATE AUTH USERS
// ============================================================================
async function createAuthUsers(usersData) {
    console.log('\n🔐 Step 11: Creating Auth Users...\n');
    const DEFAULT_PASSWORD = 'password123';
    let createdCount = 0;
    let updatedCount = 0;

    for (const user of usersData) {
        const uid = user.uid || user.id;
        const email = user.email;
        const displayName = user.displayName || user.name;
        const photoURL = (user.profile && user.profile.photoURL) || user.profileImage || null;
        // const phoneNumber = user.phoneNumber || user.phone || null;

        if (!uid || !email) {
            console.log(`   ⚠️  Skipping user without UID or email: ${JSON.stringify(user)}`);
            continue;
        }

        try {
            try {
                await auth.getUser(uid);
                // Update existing user
                await auth.updateUser(uid, {
                    email,
                    displayName,
                    photoURL,
                    emailVerified: true,
                    // phoneNumber: phoneNumber // Phone number often causes issues in emulators if duplicates
                });
                updatedCount++;
            } catch (error) {
                if (error.code === 'auth/user-not-found') {
                    // Create new user
                    await auth.createUser({
                        uid,
                        email,
                        displayName,
                        photoURL,
                        password: DEFAULT_PASSWORD,
                        emailVerified: true,
                        // phoneNumber: phoneNumber
                    });
                    createdCount++;
                } else {
                    throw error;
                }
            }
            
            // Set custom claims
            const claims = {
                role: user.role || 'customer',
                admin: user.role === 'admin'
            };
            await auth.setCustomUserClaims(uid, claims);

        } catch (error) {
            console.error(`   ❌ Failed to process user ${email}: ${error.message}`);
        }
    }
    console.log(`   ✅ Auth Users: ${createdCount} created, ${updatedCount} updated`);
}

// ============================================================================
// MAIN EXECUTION
// ============================================================================
async function runFullReset() {
    console.log('🚀 HOMIGO FIRESTORE - FULL RESET & IMPORT\n');
    console.log('This will:');
    console.log('  1. Delete all existing collections');
    console.log('  2. Import service categories with subcategory headings');
    console.log('  3. Import users (customers + providers)');
    console.log('  4. Import services linked to providers');
    console.log('  5. Sync providers collection with enriched metadata');
    console.log('  6. Link provider documents to their services');
    console.log('  7. Import bookings (mirrored to orders) with rich status variety');
    console.log('  8. Import disputes linked to bookings');
    console.log('  9. Generate provider notification feeds & inbox summaries');
    console.log('  10. Initialize dashboard statistics cache');
    console.log('  11. Create Auth Users\n');

    try {
        await deleteAllCollections();
        const categoriesImported = await importServiceCategories();
        const usersData = await importUsers();
        const servicesData = await importServices();
        const providersSeeded = await importProviderProfiles(usersData);
        const providerDirectory = buildProviderDirectory(usersData, servicesData);
        await linkServicesToProviders();
        const bookings = await importBookings(providerDirectory, servicesData);
        const disputesImported = await importDisputes();
        const notificationsCreated = await hydrateNotificationsFromBookings(bookings, providerDirectory);
        await initializeDashboardStatsCache();
        await createAuthUsers(usersData);

        console.log('\n✅ RESET & IMPORT COMPLETE!\n');
        console.log('📊 Final Data Structure:');
        console.log(`  ✓ serviceCategories: ${categoriesImported} main categories with subcollection headings`);
        console.log(`  ✓ users: ${usersData.length} total (customers + providers)`);
        console.log(`  ✓ services: ${servicesData.length} linked to providers`);
    console.log(`  ✓ providers: ${providersSeeded} documents synced with profile metadata`);
        console.log(`  ✓ bookings: ${bookings.length} live documents (mirrored to orders)`);
        console.log('  ✓ orders: kept in sync with bookings for legacy dashboards');
        console.log(`  ✓ disputes: ${disputesImported} issues linked to specific bookings`);
        console.log(`  ✓ notifications: ${notificationsCreated} provider alerts with feed/inbox snapshots`);
        console.log('  ✓ dashboard_stats: Cached statistics refreshed for performance');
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